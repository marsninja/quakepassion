impl ConsoleLog.add(text: str) {
    for line in text.split("\n") {
        self.lines.append(line);
        self.printed += 1;
    }
    while len(self.lines) > self.limit {
        self.lines.pop(0);
    }
}

impl ConsoleLog.clear {
    self.lines = [];
}

impl FindName.start with Shell entry {
    visit [here ->:Declares:->];
}

impl FindName.check with ConsoleName entry {
    if here.answers(self.word) {
        self.found = here;
        disengage;
    }
}

impl Roster.start with Shell entry {
    visit [here ->:Declares:->];
}

impl Roster.cvar with Cvar entry {
    if name_matches(self.pattern, here.name) {
        self.cvars.append(here);
    }
}

impl Roster.command with Command entry {
    if name_matches(self.pattern, here.name) {
        self.commands.append(here);
    }
}

impl Roster.alias with Alias entry {
    if name_matches(self.pattern, here.name) {
        self.aliases.append(here);
    }
}

impl Execute.start with Shell entry {
    visit [name for name in [here ->:Declares:->][?:ConsoleName] if name.answers(self.args[0])];
}

impl Execute.variable with Cvar entry {
    self.handled = True;
    self.shell.cvar_command(here, self.args);
    disengage;
}

impl Execute.expand with Alias entry {
    self.handled = True;
    self.shell.run_alias(here);
    disengage;
}

impl Execute.command with Command entry {
    self.handled = True;
    if here.owner == "shell" {
        self.shell.builtin(self.args);
    } else {
        self.forwarded = here;
    }
    disengage;
}

impl ResetCvars.start with Shell entry {
    visit [here ->:Declares:->];
}

impl ResetCvars.restore with Cvar entry {
    if here.flags & CVAR_ROM or (self.archived_only and not here.flags & CVAR_ARCHIVE) {
        return;
    }
    if here.flags & CVAR_USER_CREATED {
        return;
    }
    here.assign(here.reset_text);
    self.reset += 1;
}

impl Shell.boot {
    if self.booted {
        return;
    }
    self.booted = True;
    for (name, usage, description) in [
        ("set", "set <variable> <value>", "set a cvar, creating it if needed"),
        ("seta", "seta <variable> <value>", "set a cvar and archive it"),
        ("toggle", "toggle <variable>", "flip a cvar between 0 and 1"),
        ("reset", "reset <variable>", "restore a cvar's default"),
        ("cvar_restart", "cvar_restart", "restore every cvar's default"),
        ("cvarlist", "cvarlist [match]", "list cvars"),
        ("cmdlist", "cmdlist [match]", "list commands"),
        ("alias", "alias <name> <commands>", "name a line of commands"),
        ("echo", "echo <text>", "print text"),
        ("wait", "wait", "run the rest next frame"),
        ("vstr", "vstr <variable>", "run a cvar's text as commands"),
        ("clear", "clear", "clear the console text"),
    ] {
        self.command(name, "shell", usage, description);
    }
}

impl Shell.print(text: str) {
    self.log.add(text);
}

impl Shell.register(cvar: Cvar) -> Cvar {
    adopted = "";
    adopting = False;
    for word in [cvar.name] + cvar.aliases {
        found = self.find(word);
        if found is cvar {
            return cvar;
        }
        if found is not None and isinstance(found, Cvar) and found.flags & CVAR_USER_CREATED {
            adopted = found.text;
            adopting = True;
            self del --> found;
        } elif found is not None {
            raise ValueError("Console name already declared: " + word);
        }
    }
    self +>:Declares:+> cvar;
    cvar.assign(adopted if adopting else cvar.reset_text);
    cvar.modified = True;
    return cvar;
}

impl Shell.command(name: str, owner: str, usage: str = "", description: str = "") -> Command {
    found = self.find(name);
    if found is not None {
        if isinstance(found, Command) and found.owner == owner {
            return found;
        }
        raise ValueError("Console name already declared: " + name);
    }
    declared = Command(name=name, owner=owner, usage=usage, description=description);
    self +>:Declares:+> declared;
    return declared;
}

impl Shell.find(word: str) -> ConsoleName | None {
    search = self spawn FindName(word=word);
    return search.found;
}

impl Shell.cvar(word: str) -> Cvar | None {
    found = self.find(word);
    if found is not None and isinstance(found, Cvar) {
        return found;
    }
    return None;
}

impl Shell.set_cvar(word: str, value: str, archive: bool = False) -> Cvar | None {
    found = self.find(word);
    if found is None {
        made = Cvar(
            name=word, reset_text=value, flags=CVAR_USER_CREATED | (CVAR_ARCHIVE if archive else 0)
        );
        self +>:Declares:+> made;
        made.assign(value);
        return made;
    }
    if not isinstance(found, Cvar) {
        self.print(found.name + " is a command");
        return None;
    }
    if found.flags & CVAR_ROM {
        self.print(found.name + " is read only.");
        return found;
    }
    if archive {
        found.flags = found.flags | CVAR_ARCHIVE;
    }
    found.assign(value);
    return found;
}

impl Shell.cvar_command(cvar: Cvar, args: list[str]) {
    if len(args) == 1 {
        self.print(
            "\"" + cvar.name + "\" is:\"" + cvar.text + "\" default:\"" + cvar.reset_text + "\""
        );
        return;
    }
    if cvar.flags & CVAR_ROM {
        self.print(cvar.name + " is read only.");
        return;
    }
    cvar.assign(args[1]);
}

impl Shell.run_alias(alias: Alias) {
    self.alias_runs += 1;
    if self.alias_runs > 16 {
        self.print("ALIAS_LOOP_COUNT");
        self.pending = "";
        return;
    }
    self.insert_text(alias.text);
}

impl Shell.add_text(text: str) {
    if self.pending and not self.pending.endswith("\n") {
        self.pending += "\n";
    }
    self.pending += text;
}

impl Shell.insert_text(text: str) {
    self.pending = text + "\n" + self.pending;
}

impl Shell.next_command -> list[str] {
    while self.pending {
        if self.waiting {
            self.waiting = False;
            return [];
        }
        cut = command_line_end(self.pending);
        line = self.pending[:cut];
        self.pending = self.pending[cut + 1:] if cut < len(self.pending) else "";
        args = command_tokens(line);
        if args {
            return args;
        }
    }
    self.alias_runs = 0;
    return [];
}

impl Shell.run(args: list[str]) -> Command | None {
    if not args {
        return None;
    }
    run = self spawn Execute(shell=self, args=args);
    if not run.handled {
        self.print("Unknown command \"" + args[0] + "\"");
    }
    return run.forwarded;
}

impl Shell.execute_text(text: str) -> list[list[str]] {
    self.insert_text(text);
    forwarded: list[list[str]] = [];
    while True {
        args = self.next_command();
        if not args {
            break;
        }
        if self.run(args) is not None {
            forwarded.append(args);
        }
    }
    return forwarded;
}

impl Shell.completions(prefix: str) -> list[str] {
    roster = self spawn Roster();
    lowered = prefix.lower();
    names: list[str] = [];
    for cvar in roster.cvars {
        for word in [cvar.name] + cvar.aliases {
            if word.lower().startswith(lowered) and word not in names {
                names.append(word);
            }
        }
    }
    for command in roster.commands {
        if command.name.lower().startswith(lowered) and command.name not in names {
            names.append(command.name);
        }
    }
    for alias in roster.aliases {
        if alias.name.lower().startswith(lowered) and alias.name not in names {
            names.append(alias.name);
        }
    }
    return sorted(names);
}

impl Shell.archive_lines -> list[str] {
    lines: list[str] = [];
    for cvar in self.sorted_cvars("") {
        if cvar.flags & CVAR_ARCHIVE and not cvar.flags & CVAR_ROM {
            lines.append("seta " + cvar.name + " " + quote_command_word(cvar.text));
        }
    }
    return lines;
}

impl Shell.sorted_cvars(pattern: str) -> list[Cvar] {
    roster = self spawn Roster(pattern=pattern);
    by_name: dict[str, Cvar] = {};
    for cvar in roster.cvars {
        by_name[cvar.name.lower()] = cvar;
    }
    return [by_name[key] for key in sorted(by_name.keys())];
}

impl Shell.builtin(args: list[str]) {
    name = args[0].lower();
    if name == "set" or name == "seta" {
        if len(args) < 3 {
            self.print("usage: " + name + " <variable> <value>");
            return;
        }
        self.set_cvar(args[1], " ".join(args[2:]), archive=name == "seta");
    } elif name == "toggle" {
        target = self.cvar(args[1]) if len(args) == 2 else None;
        if target is None {
            self.print("usage: toggle <variable>");
            return;
        }
        target.assign("0" if target.on() else "1");
    } elif name == "reset" {
        target = self.cvar(args[1]) if len(args) == 2 else None;
        if target is None {
            self.print("usage: reset <variable>");
            return;
        }
        target.assign(target.reset_text);
    } elif name == "cvar_restart" {
        self spawn ResetCvars();
    } elif name == "cvarlist" {
        listed = self.sorted_cvars(args[1] if len(args) > 1 else "");
        for cvar in listed {
            self.print(cvar.flag_letters() + " " + cvar.name + " \"" + cvar.text + "\"");
        }
        self.print(str(len(listed)) + " total cvars");
    } elif name == "cmdlist" {
        roster = self spawn Roster(pattern=args[1] if len(args) > 1 else "");
        names = sorted([command.name for command in roster.commands]);
        for word in names {
            self.print(word);
        }
        self.print(str(len(names)) + " commands");
    } elif name == "alias" {
        self.alias_command(args);
    } elif name == "echo" {
        self.print(" ".join(args[1:]));
    } elif name == "wait" {
        self.waiting = True;
    } elif name == "vstr" {
        target = self.cvar(args[1]) if len(args) == 2 else None;
        if target is None {
            self.print("vstr <variablename> : execute a variable command");
            return;
        }
        self.insert_text(target.text);
    } elif name == "clear" {
        self.log.clear();
    }
}

impl Shell.alias_command(args: list[str]) {
    if len(args) == 1 {
        roster = self spawn Roster();
        self.print("Current alias commands:");
        for alias in roster.aliases {
            self.print(alias.name + " : " + alias.text);
        }
        return;
    }
    found = self.find(args[1]);
    if found is not None and not isinstance(found, Alias) {
        self.print(args[1] + " is already a command or cvar");
        return;
    }
    text = " ".join(args[2:]);
    if found is not None and isinstance(found, Alias) {
        if len(args) == 2 {
            self.print(found.name + " : " + found.text);
        } else {
            found.text = text;
        }
        return;
    }
    if len(args) == 2 {
        self.print("alias " + args[1] + " is not defined");
        return;
    }
    self +>:Declares:+> Alias(name=args[1], text=text);
}

impl command_line_end(text: str) -> int {
    quoted = False;
    comment = False;
    i = 0;
    while i < len(text) {
        c = text[i];
        if c == "\n" {
            return i;
        }
        if not comment {
            if c == "\"" {
                quoted = not quoted;
            } elif not quoted and c == "/" and i + 1 < len(text) and text[i + 1] == "/" {
                comment = True;
            } elif not quoted and c == ";" {
                return i;
            }
        }
        i += 1;
    }
    return len(text);
}

impl command_tokens(line: str) -> list[str] {
    words: list[str] = [];
    i = 0;
    n = len(line);
    while i < n {
        while i < n and ord(line[i]) <= 32 {
            i += 1;
        }
        if i >= n {
            break;
        }
        if line[i] == "/" and i + 1 < n and line[i + 1] == "/" {
            break;
        }
        if line[i] == "/" and i + 1 < n and line[i + 1] == "*" {
            close = line.find("*/", i + 2);
            if close < 0 {
                break;
            }
            i = close + 2;
            continue;
        }
        if line[i] == "\"" {
            close = line.find("\"", i + 1);
            if close < 0 {
                words.append(line[i + 1:]);
                break;
            }
            words.append(line[i + 1:close]);
            i = close + 1;
            continue;
        }
        start = i;
        while i < n and ord(line[i]) > 32 {
            if line[i] == "\"" {
                break;
            }
            if line[i] == "/"
                and i + 1 < n
                and (line[i + 1] == "/" or line[i + 1] == "*")
                and i > start
            {
                break;
            }
            i += 1;
        }
        words.append(line[start:i]);
    }
    return words;
}

impl command_line_text(words: list[str]) -> str {
    lines: list[str] = [];
    current: list[str] = [];
    for word in words {
        if word.startswith("+") and len(word) > 1 {
            if current {
                lines.append(" ".join(current));
            }
            current = [word[1:]];
        } elif current {
            current.append(quote_command_word(word) if " " in word or ";" in word else word);
        }
    }
    if current {
        lines.append(" ".join(current));
    }
    return "\n".join(lines);
}

impl quote_command_word(text: str) -> str {
    return "\"" + text.replace("\"", "") + "\"";
}

impl name_matches(pattern: str, name: str) -> bool {
    if not pattern {
        return True;
    }
    lowered = pattern.lower();
    word = name.lower();
    if "*" not in lowered and "?" not in lowered {
        return lowered in word;
    }
    return wildcard_match(lowered, word, 0, 0);
}

impl wildcard_match(pattern: str, word: str, p: int, w: int) -> bool {
    while p < len(pattern) {
        c = pattern[p];
        if c == "*" {
            if p + 1 == len(pattern) {
                return True;
            }
            for start in range(w, len(word) + 1) {
                if wildcard_match(pattern, word, p + 1, start) {
                    return True;
                }
            }
            return False;
        }
        if w >= len(word) or (c != "?" and c != word[w]) {
            return False;
        }
        p += 1;
        w += 1;
    }
    return w == len(word);
}
