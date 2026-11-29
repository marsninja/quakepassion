impl TokenCursor.more -> bool {
    return self.at < len(self.tokens);
}

impl TokenCursor.peek -> ScriptToken | None {
    return self.tokens[self.at] if self.at < len(self.tokens) else None;
}

impl TokenCursor.next -> ScriptToken {
    if self.at >= len(self.tokens) {
        raise ValueError("Unexpected end of a bot script");
    }
    token = self.tokens[self.at];
    self.at += 1;
    return token;
}

impl TokenCursor.expect(text: str) -> ScriptToken {
    token = self.next();
    if token.text != text or token.kind == TT_STRING {
        raise ValueError(
            "Expected "
                + text
                + " in a bot script on line "
                + str(token.line)
                + ", found "
                + token.text,
        );
    }
    return token;
}

impl TokenCursor.check(text: str) -> bool {
    token = self.peek();
    if token is not None and token.text == text and token.kind != TT_STRING {
        self.at += 1;
        return True;
    }
    return False;
}

impl TokenCursor.expect_kind(kind: int) -> ScriptToken {
    token = self.next();
    if token.kind != kind {
        raise ValueError(
            "Unexpected " + token.text + " in a bot script on line " + str(token.line)
        );
    }
    return token;
}

impl TokenCursor.signed_number -> float {
    negative = self.check("-");
    token = self.expect_kind(TT_NUMBER);
    return -token.number if negative else token.number;
}

impl WeightDice.random -> float {
    self.state = (self.state * 48271) % 2147483647;
    return float(self.state) / 2147483647.0;
}

impl FuzzySeparator.ranged(dice: WeightDice) -> float {
    return self.low + dice.random() * (self.high - self.low);
}

impl fuzzy_weight(inventory: list[int], cases: list[FuzzySeparator], k: int = 0) -> float {
    current = cases[k];
    have = inventory[current.index] if current.index < len(inventory) else 0;
    if have < current.value {
        return fuzzy_weight(inventory, current.child) if current.child else current.weight;
    }
    if k + 1 < len(cases) {
        after = cases[k + 1];
        if have < after.value {
            w1 = fuzzy_weight(inventory, current.child) if current.child else current.weight;
            w2 = fuzzy_weight(inventory, after.child) if after.child else after.weight;
            scale = float((have - current.value) // (after.value - current.value));
            return scale * w1 + (1.0 - scale) * w2;
        }
        return fuzzy_weight(inventory, cases, k + 1);
    }
    return current.weight;
}

impl undecided_weight(
    inventory: list[int], cases: list[FuzzySeparator], dice: WeightDice, k: int = 0
) -> float {
    current = cases[k];
    have = inventory[current.index] if current.index < len(inventory) else 0;
    if have < current.value {
        return undecided_weight(inventory, current.child, dice)
            if current.child
            else current.ranged(dice);
    }
    if k + 1 < len(cases) {
        after = cases[k + 1];
        if have < after.value {
            w1 = undecided_weight(inventory, current.child, dice)
                if current.child
                else current.ranged(dice);
            w2 = fuzzy_weight(inventory, after.child) if after.child else after.ranged(dice);
            scale = float((have - current.value) // (after.value - current.value));
            return scale * w1 + (1.0 - scale) * w2;
        }
        return undecided_weight(inventory, cases, dice, k + 1);
    }
    return current.weight;
}

impl WeightConfig.find(name: str) -> int {
    return self.names.index(name) if name in self.names else -1;
}

impl WeightConfig.weight(inventory: list[int], number: int) -> float {
    if number < 0 or number >= len(self.switches) or not self.switches[number] {
        return 0.0;
    }
    return fuzzy_weight(inventory, self.switches[number]);
}

impl WeightConfig.undecided(inventory: list[int], number: int, dice: WeightDice) -> float {
    if number < 0 or number >= len(self.switches) or not self.switches[number] {
        return 0.0;
    }
    return undecided_weight(inventory, self.switches[number], dice);
}

impl read_weight_value(cursor: TokenCursor) -> float {
    cursor.check("-");
    return cursor.expect_kind(TT_NUMBER).number;
}

impl read_fuzzy_weight(cursor: TokenCursor, fork: FuzzySeparator) {
    if cursor.check("balance") {
        cursor.expect("(");
        fork.weight = read_weight_value(cursor);
        cursor.expect(",");
        fork.low = read_weight_value(cursor);
        cursor.expect(",");
        fork.high = read_weight_value(cursor);
        cursor.expect(")");
    } else {
        fork.weight = read_weight_value(cursor);
        fork.low = fork.weight;
        fork.high = fork.weight;
    }
    cursor.expect(";");
}

impl read_separators(cursor: TokenCursor) -> list[FuzzySeparator] {
    cursor.expect("(");
    index = cursor.expect_kind(TT_NUMBER).whole;
    cursor.expect(")");
    cursor.expect("{");
    cases: list[FuzzySeparator] = [];
    defaulted = False;
    token = cursor.next();
    while True {
        if token.text != "case" and token.text != "default" {
            raise ValueError(
                "Invalid name " + token.text + " in a weight switch on line " + str(token.line)
            );
        }
        fork = FuzzySeparator(index=index, value=MAX_INVENTORYVALUE);
        if token.text == "default" {
            if defaulted {
                raise ValueError("Switch already has a default on line " + str(token.line));
            }
            defaulted = True;
        } else {
            fork.value = cursor.expect_kind(TT_NUMBER).whole;
        }
        cursor.expect(":");
        token = cursor.next();
        braced = token.text == "{";
        if braced {
            token = cursor.next();
        }
        if token.text == "return" {
            read_fuzzy_weight(cursor, fork);
        } elif token.text == "switch" {
            fork.child = read_separators(cursor);
        } else {
            raise ValueError(
                "Invalid name " + token.text + " in a weight case on line " + str(token.line)
            );
        }
        if braced {
            cursor.expect("}");
        }
        cases.append(fork);
        token = cursor.next();
        if token.text == "}" {
            break;
        }
    }
    if not defaulted {
        cases.append(FuzzySeparator(index=index, value=MAX_INVENTORYVALUE));
    }
    return cases;
}

impl read_weight_config(tokens: list[ScriptToken]) -> WeightConfig {
    config = WeightConfig();
    cursor = TokenCursor(tokens=tokens);
    while cursor.more() {
        head = cursor.next();
        if head.text != "weight" {
            raise ValueError(
                "Invalid name " + head.text + " in a weight config on line " + str(head.line)
            );
        }
        name = cursor.expect_kind(TT_STRING).text;
        token = cursor.next();
        braced = token.text == "{";
        if braced {
            token = cursor.next();
        }
        cases: list[FuzzySeparator] = [];
        if token.text == "switch" {
            cases = read_separators(cursor);
        } elif token.text == "return" {
            fork = FuzzySeparator(index=0, value=MAX_INVENTORYVALUE);
            read_fuzzy_weight(cursor, fork);
            cases = [fork];
        } else {
            raise ValueError(
                "Invalid name " + token.text + " in a weight config on line " + str(token.line)
            );
        }
        if braced {
            cursor.expect("}");
        }
        config.names.append(name);
        config.switches.append(cases);
    }
    return config;
}

impl read_structure(cursor: TokenCursor) -> dict[str, list[ScriptToken]] {
    fields: dict[str, list[ScriptToken]] = {};
    cursor.expect("{");
    while not cursor.check("}") {
        name = cursor.expect_kind(TT_NAME).text;
        values: list[ScriptToken] = [];
        if cursor.check("{") {
            while not cursor.check("}") {
                if cursor.check(",") {
                    continue;
                }
                values.append(structure_value(cursor));
            }
        } else {
            values.append(structure_value(cursor));
        }
        fields[name] = values;
    }
    return fields;
}

impl structure_value(cursor: TokenCursor) -> ScriptToken {
    if cursor.check("-") {
        token = cursor.expect_kind(TT_NUMBER);
        return ScriptToken(
            kind=TT_NUMBER,
            text="-" + token.text,
            number=-token.number,
            whole=-token.whole,
            integer=token.integer,
        );
    }
    return cursor.next();
}

impl field_text(fields: dict[str, list[ScriptToken]], name: str) -> str {
    return fields[name][0].text if name in fields and fields[name] else "";
}

impl field_number(fields: dict[str, list[ScriptToken]], name: str) -> float {
    return fields[name][0].number if name in fields and fields[name] else 0.0;
}

impl field_vector(fields: dict[str, list[ScriptToken]], name: str) -> Vec3 {
    parts = fields.get(name, []);
    if len(parts) < 3 {
        return Vec3();
    }
    return Vec3(x=parts[0].number, y=parts[1].number, z=parts[2].number);
}

impl read_item_config(tokens: list[ScriptToken]) -> list[ItemInfo] {
    items: list[ItemInfo] = [];
    cursor = TokenCursor(tokens=tokens);
    while cursor.more() {
        head = cursor.next();
        if head.text != "iteminfo" {
            raise ValueError(
                "Unknown definition " + head.text + " in an item config on line " + str(head.line)
            );
        }
        classname = cursor.expect_kind(TT_STRING).text;
        fields = read_structure(cursor);
        items.append(
            ItemInfo(
                classname=classname,
                name=field_text(fields, "name"),
                model=field_text(fields, "model"),
                kind=int(field_number(fields, "type")),
                index=int(field_number(fields, "index")),
                respawntime=field_number(fields, "respawntime"),
                mins=field_vector(fields, "mins"),
                maxs=field_vector(fields, "maxs"),
            ),
        );
    }
    return items;
}

impl read_weapon_names(tokens: list[ScriptToken]) -> dict[int, str] {
    names: dict[int, str] = {};
    cursor = TokenCursor(tokens=tokens);
    while cursor.more() {
        head = cursor.next();
        if head.text not in ["weaponinfo", "projectileinfo"] {
            raise ValueError(
                "Unknown definition " + head.text + " in a weapon config on line " + str(head.line)
            );
        }
        fields = read_structure(cursor);
        if head.text == "weaponinfo" {
            names[int(field_number(fields, "number"))] = field_text(fields, "name");
        }
    }
    return names;
}

impl read_chat_message(cursor: TokenCursor) -> ChatMessage {
    message = ChatMessage();
    while True {
        token = cursor.next();
        if token.kind == TT_STRING {
            message.parts.append(ChatPart(text=token.text));
        } elif token.kind == TT_NUMBER and token.integer {
            message.parts.append(ChatPart(kind="variable", number=token.whole));
        } elif token.kind == TT_NAME {
            message.parts.append(ChatPart(kind="random", text=token.text));
        } else {
            raise ValueError(
                "Unknown chat message component " + token.text + " on line " + str(token.line)
            );
        }
        if cursor.check(";") {
            break;
        }
        cursor.expect(",");
    }
    return message;
}

impl chat_in_file(tokens: list[ScriptToken], name: str) -> bool {
    cursor = TokenCursor(tokens=tokens);
    depth = 0;
    while cursor.more() {
        token = cursor.next();
        if token.kind == TT_PUNCTUATION and token.text == "{" {
            depth += 1;
        } elif token.kind == TT_PUNCTUATION and token.text == "}" {
            depth -= 1;
        } elif depth == 0 and token.text == "chat" and cursor.more() {
            called = cursor.next();
            if called.kind == TT_STRING and called.text.lower() == name.lower() {
                return True;
            }
        }
    }
    return False;
}

impl read_initial_chat(tokens: list[ScriptToken], name: str) -> dict[str, list[ChatMessage]] {
    types: dict[str, list[ChatMessage]] = {};
    found = False;
    cursor = TokenCursor(tokens=tokens);
    while cursor.more() {
        head = cursor.next();
        if head.text != "chat" {
            raise ValueError(
                "Unknown definition " + head.text + " in a chat file on line " + str(head.line)
            );
        }
        chat_name = cursor.expect_kind(TT_STRING).text;
        cursor.expect("{");
        if chat_name.lower() != name.lower() {
            depth = 1;
            while depth > 0 {
                token = cursor.next();
                if token.kind == TT_PUNCTUATION and token.text == "{" {
                    depth += 1;
                } elif token.kind == TT_PUNCTUATION and token.text == "}" {
                    depth -= 1;
                }
            }
            continue;
        }
        found = True;
        while True {
            token = cursor.next();
            if token.text == "}" {
                break;
            }
            if token.text != "type" {
                raise ValueError(
                    "Expected type in a chat file on line "
                        + str(token.line)
                        + ", found "
                        + token.text,
                );
            }
            kind = cursor.expect_kind(TT_STRING).text;
            cursor.expect("{");
            messages = types.get(kind.lower(), []);
            while not cursor.check("}") {
                messages.append(read_chat_message(cursor));
            }
            types[kind.lower()] = messages;
        }
    }
    if not found {
        raise ValueError("No chat " + name + " in the chat file");
    }
    return types;
}

impl read_random_strings(tokens: list[ScriptToken]) -> dict[str, list[ChatMessage]] {
    strings: dict[str, list[ChatMessage]] = {};
    cursor = TokenCursor(tokens=tokens);
    while cursor.more() {
        name = cursor.expect_kind(TT_NAME).text;
        cursor.expect("=");
        cursor.expect("{");
        messages = strings.get(name, []);
        while not cursor.check("}") {
            messages.append(read_chat_message(cursor));
        }
        strings[name] = messages;
    }
    return strings;
}

impl read_synonyms(tokens: list[ScriptToken]) -> list[SynonymList] {
    lists: list[SynonymList] = [];
    context = 0;
    stack: list[int] = [];
    cursor = TokenCursor(tokens=tokens);
    while cursor.more() {
        token = cursor.next();
        if token.kind == TT_NUMBER {
            context |= token.whole;
            stack.append(token.whole);
            cursor.expect("{");
        } elif token.kind == TT_PUNCTUATION and token.text == "}" and stack {
            context &= ~stack.pop();
        } elif token.kind == TT_PUNCTUATION and token.text == "[" {
            made = SynonymList(context=context);
            while True {
                cursor.expect("(");
                made.words.append(cursor.expect_kind(TT_STRING).text);
                cursor.expect(",");
                weight = cursor.expect_kind(TT_NUMBER).number;
                cursor.expect(")");
                made.weights.append(weight);
                made.total += weight;
                if cursor.check("]") {
                    break;
                }
                cursor.expect(",");
            }
            if len(made.words) < 2 {
                raise ValueError(
                    "A synonym must have at least two entries, line " + str(token.line)
                );
            }
            lists.append(made);
        } else {
            raise ValueError(
                "Unexpected " + token.text + " in the synonyms on line " + str(token.line)
            );
        }
    }
    return lists;
}

impl read_joined_string(cursor: TokenCursor) -> str {
    text = cursor.expect_kind(TT_STRING).text;
    while True {
        following = cursor.peek();
        if following is None or following.kind != TT_STRING {
            break;
        }
        text += cursor.next().text;
    }
    return text;
}

impl read_match_pieces(cursor: TokenCursor, end: str) -> list[MatchPiece] {
    pieces: list[MatchPiece] = [];
    while True {
        token = cursor.peek();
        if token is None {
            raise ValueError("Unexpected end of a match template");
        }
        if token.kind == TT_NUMBER and token.integer {
            cursor.next();
            pieces.append(MatchPiece(variable=token.whole));
        } elif token.kind == TT_STRING {
            piece = MatchPiece();
            while True {
                piece.strings.append(read_joined_string(cursor));
                if not cursor.check("|") {
                    break;
                }
            }
            pieces.append(piece);
        } else {
            raise ValueError(
                "Invalid token " + token.text + " in a match template on line " + str(token.line)
            );
        }
        if cursor.check(end) {
            break;
        }
        cursor.expect(",");
    }
    return pieces;
}

impl read_match_templates(tokens: list[ScriptToken]) -> list[MatchTemplate] {
    templates: list[MatchTemplate] = [];
    cursor = TokenCursor(tokens=tokens);
    while cursor.more() {
        context = cursor.expect_kind(TT_NUMBER).whole;
        cursor.expect("{");
        while not cursor.check("}") {
            pieces = read_match_pieces(cursor, "=");
            cursor.expect("(");
            kind = cursor.expect_kind(TT_NUMBER).whole;
            cursor.expect(",");
            subtype = cursor.expect_kind(TT_NUMBER).whole;
            cursor.expect(")");
            cursor.expect(";");
            templates.append(
                MatchTemplate(context=context, kind=kind, subtype=subtype, pieces=pieces)
            );
        }
    }
    return templates;
}

impl check_word(cursor: TokenCursor, name: str) -> bool {
    token = cursor.peek();
    if token is not None and token.kind == TT_NAME and token.text == name {
        cursor.next();
        return True;
    }
    return False;
}

impl read_reply_chats(tokens: list[ScriptToken]) -> list[ReplyChat] {
    chats: list[ReplyChat] = [];
    cursor = TokenCursor(tokens=tokens);
    while cursor.more() {
        cursor.expect("[");
        made = ReplyChat();
        while True {
            key = ReplyKey();
            if cursor.check("&") {
                key.flags |= RCKFL_AND;
            } elif cursor.check("!") {
                key.flags |= RCKFL_NOT;
            }
            if check_word(cursor, "name") {
                key.flags |= RCKFL_NAME;
            } elif check_word(cursor, "female") {
                key.flags |= RCKFL_GENDERFEMALE;
            } elif check_word(cursor, "male") {
                key.flags |= RCKFL_GENDERMALE;
            } elif check_word(cursor, "it") {
                key.flags |= RCKFL_GENDERLESS;
            } elif cursor.check("(") {
                key.flags |= RCKFL_VARIABLES;
                key.pieces = read_match_pieces(cursor, ")");
            } elif cursor.check("<") {
                key.flags |= RCKFL_BOTNAMES;
                names: list[str] = [];
                while True {
                    names.append(cursor.expect_kind(TT_STRING).text);
                    if not cursor.check(",") {
                        break;
                    }
                }
                cursor.expect(">");
                key.text = "\\".join(names);
            } else {
                key.flags |= RCKFL_STRING;
                key.text = cursor.expect_kind(TT_STRING).text;
            }
            made.keys.insert(0, key);
            cursor.check(",");
            if cursor.check("]") {
                break;
            }
        }
        cursor.expect("=");
        made.priority = cursor.signed_number();
        cursor.expect("{");
        while not cursor.check("}") {
            made.messages.insert(0, read_chat_message(cursor));
        }
        chats.insert(0, made);
    }
    return chats;
}
