impl Keyboard.boot {
    if self.booted {
        return;
    }
    self.booted = True;
    for (name, codes) in KEY_NAME_CODES {
        self +>:HasKey:+> Key(name=name, inputs=codes);
    }
    for digit in range(10) {
        self +>:HasKey:+> Key(name=str(digit), inputs=[48 + digit]);
    }
    for letter in range(26) {
        self +>:HasKey:+> Key(name=chr(97 + letter), inputs=[65 + letter]);
    }
    for button in range(5) {
        self +>:HasKey:+> Key(name="MOUSE" + str(button + 1), device="mouse", inputs=[button]);
    }
    self +>:HasKey:+> Key(name="MWHEELUP", device="wheel", inputs=[1]);
    self +>:HasKey:+> Key(name="MWHEELDOWN", device="wheel", inputs=[-1]);
}

impl Keyboard.key(word: str, make: bool = False) -> Key | None {
    if not word {
        return None;
    }
    name = key_canonical_name(word);
    search = self spawn FindKey(name=name);
    found = search.found;
    if found is None and make and len(name) == 1 {
        made = Key(name=name, device="none");
        self +>:HasKey:+> made;
        return made;
    }
    return found;
}

impl Keyboard.any_down -> bool {
    search = self spawn HeldKeys();
    return search.held > 0;
}

impl Keyboard.is_down(name: str) -> bool {
    found = self.key(name);
    return found is not None and found.down;
}

impl Keyboard.poll -> tuple[list[KeyEvent], list[str]] {
    self.wheel = float(GetMouseWheelMove());
    poll = self spawn PollKeys(wheel=self.wheel);
    typed: list[str] = [];
    code = int(GetCharPressed());
    while code > 0 {
        if code >= 32 and code < 127 {
            typed.append(chr(code));
        }
        code = int(GetCharPressed());
    }
    return (poll.events, typed);
}

impl Keyboard.release_all -> list[KeyEvent] {
    clear = self spawn ReleaseKeys();
    return clear.events;
}

impl Keyboard.keys_for(command: str) -> list[str] {
    search = self spawn BoundKeys(command=command);
    return search.names;
}

impl Keyboard.set_binding(word: str, command: str) -> bool {
    found = self.key(word, make=True);
    if found is None {
        return False;
    }
    if found.binding != command {
        found.binding = command;
        self.dirty = True;
    }
    return True;
}

impl Keyboard.binding_lines -> list[str] {
    search = self spawn BoundKeys();
    lines = ["unbindall"];
    for i in range(len(search.names)) {
        lines.append(
            "bind "
                + key_config_word(search.names[i])
                + " "
                + quote_command_word(search.bindings[i]),
        );
    }
    return lines;
}

impl Keyboard.command(shell: Shell, args: list[str]) {
    name = args[0].lower();
    if name == "bind" {
        if len(args) < 2 {
            shell.print("bind <key> [command] : attach a command to a key");
            return;
        }
        found = self.key(args[1], make=len(args) > 2);
        if found is None {
            shell.print("\"" + args[1] + "\" isn't a valid key");
            return;
        }
        if len(args) == 2 {
            if found.binding {
                shell.print("\"" + args[1] + "\" = \"" + found.binding + "\"");
            } else {
                shell.print("\"" + args[1] + "\" is not bound");
            }
            return;
        }
        self.set_binding(found.name, " ".join(args[2:]));
    } elif name == "unbind" {
        if len(args) != 2 {
            shell.print("unbind <key> : remove commands from a key");
            return;
        }
        found = self.key(args[1]);
        if found is None {
            shell.print("\"" + args[1] + "\" isn't a valid key");
            return;
        }
        self.set_binding(found.name, "");
    } elif name == "unbindall" {
        self spawn Unbind();
        self.dirty = True;
    } elif name == "bindlist" {
        search = self spawn BoundKeys();
        for i in range(len(search.names)) {
            shell.print(search.names[i] + " \"" + search.bindings[i] + "\"");
        }
    }
}

impl Keyboard.declare(shell: Shell) {
    self.boot();
    shell.command("bind", "keys", "bind <key> [command]", "attach a command to a key");
    shell.command("unbind", "keys", "unbind <key>", "remove the command from a key");
    shell.command("unbindall", "keys", "unbindall", "remove every key's command");
    shell.command("bindlist", "keys", "bindlist", "list the bound keys");
}

impl key_canonical_name(word: str) -> str {
    if len(word) == 1 {
        return KEY_SPELLINGS.get(word, word.lower());
    }
    return word.upper();
}

impl key_config_word(name: str) -> str {
    if name in ["\"", "/"] or ord(name[0]) <= 32 {
        return quote_command_word(name);
    }
    return name;
}

impl FindKey.start with Keyboard entry {
    visit [here ->:HasKey:->];
}

impl FindKey.check with Key entry {
    if here.name == self.name {
        self.found = here;
        disengage;
    }
}

impl PollKeys.start with Keyboard entry {
    visit [here ->:HasKey:->];
}

impl PollKeys.sample with Key entry {
    if here.device == "none" {
        return;
    }
    if here.device == "wheel" {
        if (here.inputs[0] > 0 and self.wheel > 0.0) or (here.inputs[0] < 0 and self.wheel < 0.0) {
            self.events.append(KeyEvent(key=here, down=True));
            self.events.append(KeyEvent(key=here, down=False));
        }
        return;
    }
    now = False;
    repeating = False;
    for code in here.inputs {
        if here.device == "mouse" {
            now = now or IsMouseButtonDown(i32(code));
        } else {
            now = now or IsKeyDown(i32(code));
            repeating = repeating or IsKeyPressedRepeat(i32(code));
        }
    }
    if now != here.down {
        here.down = now;
        self.events.append(KeyEvent(key=here, down=now));
    } elif now and repeating {
        self.events.append(KeyEvent(key=here, down=True, repeat=True));
    }
}

impl ReleaseKeys.start with Keyboard entry {
    visit [here ->:HasKey:->];
}

impl ReleaseKeys.clear with Key entry {
    if here.down {
        here.down = False;
        self.events.append(KeyEvent(key=here, down=False));
    }
}

impl BoundKeys.start with Keyboard entry {
    visit [here ->:HasKey:->];
}

impl BoundKeys.gather with Key entry {
    if not here.binding {
        return;
    }
    if self.command and here.binding.lower() != self.command.lower() {
        return;
    }
    self.names.append(here.name);
    self.bindings.append(here.binding);
}

impl HeldKeys.start with Keyboard entry {
    visit [here ->:HasKey:->];
}

impl HeldKeys.count with Key entry {
    if here.down {
        self.held += 1;
    }
}

impl Unbind.start with Keyboard entry {
    visit [here ->:HasKey:->];
}

impl Unbind.clear with Key entry {
    here.binding = "";
}

impl key_event_commands(binding: str, key_name: str, down: bool) -> list[str] {
    if not binding {
        return [];
    }
    if not binding.startswith("+") {
        return [binding] if down else [];
    }
    commands: list[str] = [];
    for part in binding.split(";") {
        word = part.strip();
        if not word {
            continue;
        }
        if word.startswith("+") {
            commands.append((word if down else "-" + word[1:]) + " " + key_config_word(key_name));
        } elif down {
            commands.append(word);
        }
    }
    return commands;
}
