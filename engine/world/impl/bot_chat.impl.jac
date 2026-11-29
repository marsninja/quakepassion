impl ChatMatch.variable(number: int) -> str {
    if number < 0 or number >= MAX_MATCHVARIABLES or self.offsets[number] < 0 {
        return "";
    }
    return self.text[self.offsets[number]:self.offsets[number] + self.lengths[number]];
}

impl unify_white_spaces(text: str) -> str {
    result = "";
    gap = False;
    for c in text {
        lower = c.lower();
        if (lower >= "a" and lower <= "z")
            or (c >= "0" and c <= "9")
            or "()?:'/,.[]-_+=".find(c) >= 0
        {
            if gap and result {
                result += " ";
            }
            gap = False;
            result += c;
        } else {
            gap = True;
        }
    }
    return result;
}

impl string_contains(text: str, part: str) -> int {
    return text.lower().find(part.lower());
}

impl string_contains_word(text: str, word: str) -> int {
    limit = len(text) - len(word);
    at = 0;
    i = 0;
    while i <= limit {
        if i > 0 {
            while at < len(text) and " .,!".find(text[at]) < 0 {
                at += 1;
            }
            if at >= len(text) {
                break;
            }
            at += 1;
        }
        if text[at:at + len(word)].lower() == word.lower() {
            after = at + len(word);
            if after >= len(text) or " .,!".find(text[after]) >= 0 {
                return at;
            }
        }
        i += 1;
        at += 1;
    }
    return -1;
}

impl string_replace_words(text: str, synonym: str, replacement: str) -> str {
    at = string_contains_word(text, synonym);
    while at >= 0 {
        inside = string_contains_word(text, replacement);
        while inside >= 0 {
            if inside <= at and at < inside + len(replacement) {
                break;
            }
            following = string_contains_word(text[inside + 1:], replacement);
            inside = inside + 1 + following if following >= 0 else -1;
        }
        if inside < 0 {
            text = text[:at] + replacement + text[at + len(synonym):];
        }
        following = string_contains_word(text[at + len(replacement):], synonym);
        at = at + len(replacement) + following if following >= 0 else -1;
    }
    return text;
}

impl replace_synonyms(text: str, synonyms: list[SynonymList], context: int) -> str {
    for group in synonyms {
        if group.context & context == 0 {
            continue;
        }
        for word in group.words[1:] {
            text = string_replace_words(text, word, group.words[0]);
        }
    }
    return text;
}

impl replace_weighted_synonyms(
    text: str, synonyms: list[SynonymList], context: int, dice: WeightDice
) -> str {
    for group in synonyms {
        if group.context & context == 0 {
            continue;
        }
        weight = dice.random() * group.total;
        if weight == 0.0 {
            continue;
        }
        chosen = -1;
        running = 0.0;
        for i in range(len(group.words)) {
            running += group.weights[i];
            if weight < running {
                chosen = i;
                break;
            }
        }
        if chosen < 0 {
            continue;
        }
        for i in range(len(group.words)) {
            if i != chosen {
                text = string_replace_words(text, group.words[i], group.words[chosen]);
            }
        }
    }
    return text;
}

impl replace_reply_synonyms(text: str, synonyms: list[SynonymList], context: int) -> str {
    at = 0;
    while at < len(text) {
        while at < len(text) and text[at] <= " " {
            at += 1;
        }
        if at >= len(text) {
            break;
        }
        replaced = False;
        for group in synonyms {
            if group.context & context == 0 {
                continue;
            }
            for word in group.words[1:] {
                if string_contains_word(text[at:], word) != 0
                    or string_contains_word(text[at:], group.words[0]) == 0
                {
                    continue;
                }
                text = text[:at] + group.words[0] + text[at + len(word):];
                replaced = True;
                break;
            }
            if replaced {
                break;
            }
        }
        while at < len(text) and text[at] > " " {
            at += 1;
        }
    }
    return text;
}

impl strings_match(pieces: list[MatchPiece], found: ChatMatch) -> bool {
    last = -1;
    at = 0;
    for piece in pieces {
        if piece.variable >= 0 {
            found.offsets[piece.variable] = at;
            last = piece.variable;
            continue;
        }
        landed = -1;
        width = 0;
        for choice in piece.strings {
            if not choice {
                landed = at;
                width = 0;
                break;
            }
            index = string_contains(found.text[at:], choice);
            if index < 0 {
                continue;
            }
            if last >= 0 {
                landed = at + index;
                width = len(choice);
                found.lengths[last] = landed - found.offsets[last];
                last = -1;
                break;
            }
            if index == 0 {
                landed = at;
                width = len(choice);
                break;
            }
        }
        if landed < 0 {
            return False;
        }
        at = landed + width;
    }
    if last >= 0 {
        found.lengths[last] = len(found.text) - found.offsets[last];
        return True;
    }
    return at == len(found.text);
}

impl find_match(templates: list[MatchTemplate], text: str, context: int) -> ChatMatch | None {
    line = text.rstrip("\n");
    for template in templates {
        if template.context & context == 0 {
            continue;
        }
        found = ChatMatch(text=line, offsets=[-1, -1, -1, -1, -1, -1, -1, -1]);
        if strings_match(template.pieces, found) {
            found.kind = template.kind;
            found.subtype = template.subtype;
            return found;
        }
    }
    return None;
}

impl reply_chat(
    replies: list[ReplyChat],
    randoms: dict[str, list[ChatMessage]],
    synonyms: list[SynonymList],
    state: BotChatState,
    message: str,
    name: str,
    gender: str,
    speaker: str,
    mcontext: int,
    vcontext: int,
    now: float,
    dice: WeightDice,
) -> bool {
    found = ChatMatch(text=message);
    best: ChatMessage | None = None;
    best_match = found;
    best_priority = -1;
    for reply in replies {
        fits = False;
        for key in reply.keys {
            holds = False;
            if key.flags & RCKFL_NAME {
                holds = string_contains(message, name) >= 0;
            } elif key.flags & RCKFL_BOTNAMES {
                holds = string_contains(key.text, name) >= 0;
            } elif key.flags & RCKFL_GENDERFEMALE {
                holds = gender == "female";
            } elif key.flags & RCKFL_GENDERMALE {
                holds = gender == "male";
            } elif key.flags & RCKFL_GENDERLESS {
                holds = gender not in ["female", "male"];
            } elif key.flags & RCKFL_VARIABLES {
                holds = strings_match(key.pieces, found);
            } elif key.flags & RCKFL_STRING {
                holds = string_contains_word(message, key.text) >= 0;
            }
            if key.flags & RCKFL_AND {
                if not holds {
                    fits = False;
                    break;
                }
            } elif key.flags & RCKFL_NOT {
                if holds {
                    fits = False;
                    break;
                }
            } elif holds {
                fits = True;
            }
        }
        if not fits or reply.priority <= float(best_priority) or not reply.messages {
            continue;
        }
        fresh = len([line for line in reply.messages if line.used <= now]);
        pick = min(len(reply.messages) - 1, int(dice.random() * float(fresh)));
        best = reply.messages[pick];
        best_match = ChatMatch(
            text=found.text, offsets=list(found.offsets), lengths=list(found.lengths)
        );
        best_priority = int(reply.priority);
    }
    if best is None {
        return False;
    }
    variables = [best_match.variable(i) for i in range(MAX_MATCHVARIABLES)];
    variables[6] = name;
    variables[7] = speaker;
    best.used = now + CHATMESSAGE_RECENTTIME;
    state.message = construct_chat(
        best, variables, randoms, dice, 0, synonyms, mcontext, vcontext, True
    );
    return True;
}

impl chat_time -> float {
    return BOT_CHAT_TIME;
}

impl random_string(
    randoms: dict[str, list[ChatMessage]], name: str, dice: WeightDice
) -> ChatMessage | None {
    choices = randoms.get(name, []);
    if not choices {
        return None;
    }
    return choices[min(len(choices) - 1, int(dice.random() * float(len(choices))))];
}

impl construct_chat(
    message: ChatMessage,
    variables: list[str],
    randoms: dict[str, list[ChatMessage]],
    dice: WeightDice,
    depth: int = 0,
    synonyms: list[SynonymList] = [],
    mcontext: int = 0,
    vcontext: int = 0,
    reply: bool = False,
) -> str {
    text = "";
    for part in message.parts {
        if part.kind == "variable" {
            if part.number < len(variables) {
                worded = variables[part.number];
                if reply {
                    worded = replace_reply_synonyms(worded, synonyms, vcontext);
                } elif vcontext != 0 {
                    worded = replace_synonyms(worded, synonyms, vcontext);
                }
                text += worded;
            }
        } elif part.kind == "random" {
            chosen = random_string(randoms, part.text, dice) if depth < 10 else None;
            if chosen is not None {
                text += construct_chat(
                    chosen, variables, randoms, dice, depth + 1, synonyms, mcontext, vcontext, reply
                );
            }
        } else {
            text += part.text;
        }
    }
    if depth == 0 and mcontext != 0 {
        text = replace_weighted_synonyms(text, synonyms, mcontext, dice);
    }
    return text[0:MAX_MESSAGE_SIZE];
}

impl choose_chat(
    chats: dict[str, list[ChatMessage]], kind: str, now: float, dice: WeightDice
) -> ChatMessage | None {
    messages = chats.get(kind.lower(), []);
    if not messages {
        return None;
    }
    fresh = [message for message in messages if message.used <= now];
    if not fresh {
        oldest = messages[0];
        for message in messages {
            if message.used < oldest.used {
                oldest = message;
            }
        }
        return oldest;
    }
    chosen = fresh[min(len(fresh) - 1, int(dice.random() * float(len(fresh))))];
    chosen.used = now + CHATMESSAGE_RECENTTIME;
    return chosen;
}

impl initial_chat(
    chats: dict[str, list[ChatMessage]],
    randoms: dict[str, list[ChatMessage]],
    state: BotChatState,
    kind: str,
    variables: list[str],
    now: float,
    dice: WeightDice,
    synonyms: list[SynonymList] = [],
) -> bool {
    chosen = choose_chat(chats, kind, now, dice);
    if chosen is None {
        return False;
    }
    state.message = construct_chat(
        chosen,
        variables,
        randoms,
        dice,
        0,
        synonyms,
        CONTEXT_NORMAL | CONTEXT_NEARBYITEM | CONTEXT_NAMES,
    );
    return True;
}

impl enter_chat(state: BotChatState, name: str) -> str {
    typed = state.message.replace("~", "");
    state.message = "";
    if not typed {
        return "";
    }
    return name + "^7: ^2" + typed;
}

impl easy_client_name(name: str) -> str {
    plain = "";
    i = 0;
    while i < len(name) {
        if name[i] == "^" and i + 1 < len(name) and name[i + 1] != "^" {
            i += 2;
            continue;
        }
        plain += name[i];
        i += 1;
    }
    plain = plain.replace(" ", "");
    opening = plain.find("[");
    closing = plain.find("]");
    if opening >= 0 and closing >= 0 {
        if closing > opening {
            plain = plain[:opening] + plain[closing + 1:];
        } else {
            plain = plain[:closing] + plain[opening + 1:];
        }
    }
    if len(plain) >= 2 and plain[0:2].lower() == "mr" {
        plain = plain[2:];
    }
    result = "";
    for c in plain {
        lower = c.lower();
        if (lower >= "a" and lower <= "z") or (c >= "0" and c <= "9") or c == "_" {
            result += lower;
        }
    }
    return result;
}

impl weapon_name_for_means(means: str) -> str {
    names: dict[str, str] = {
        "shotgun": "Shotgun",
        "gauntlet": "Gauntlet",
        "machinegun": "Machinegun",
        "grenadelauncher": "Grenade Launcher",
        "rocketlauncher": "Rocket Launcher",
        "splash": "Rocket Launcher",
        "plasmagun": "Plasmagun",
        "railgun": "Railgun",
        "lightning": "Lightning Gun",
        "bfg": "BFG10K",
    };
    return names.get(means, "[unknown weapon]");
}

impl random_weapon_name(dice: WeightDice) -> str {
    names = [
        "Gauntlet",
        "Shotgun",
        "Machinegun",
        "Grenade Launcher",
        "Rocket Launcher",
        "Plasmagun",
        "Railgun",
        "Lightning Gun",
    ];
    pick = int(dice.random() * 8.9);
    return names[pick] if pick < len(names) else "BFG10K";
}
