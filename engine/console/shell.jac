edge Declares: Shell --> ConsoleName {}

node Command(ConsoleName) {
    has usage: str = "",
        owner: str = "shell";
}

node Alias(ConsoleName) {
    has text: str = "";
}

obj ConsoleLog {
    has lines: list[str] = [],
        limit: int = 1024,
        printed: int = 0;

    def add(text: str);

    def clear;
}

walker FindName {
    has word: str,
        found: ConsoleName | None = None;

    can start with Shell entry;

    can check with ConsoleName entry;
}

walker Roster {
    has pattern: str = "",
        cvars: list[Cvar] = [],
        commands: list[Command] = [],
        aliases: list[Alias] = [];

    can start with Shell entry;

    can cvar with Cvar entry;

    can command with Command entry;

    can alias with Alias entry;
}

walker Execute {
    has shell: Shell,
        args: list[str],
        handled: bool = False,
        forwarded: Command | None = None;

    can start with Shell entry;

    can variable with Cvar entry;

    can expand with Alias entry;

    can command with Command entry;
}

walker ResetCvars {
    has archived_only: bool = False,
        reset: int = 0;

    can start with Shell entry;

    can restore with Cvar entry;
}

node Shell {
    has log: ConsoleLog = ConsoleLog(),
        pending: str = "",
        waiting: bool = False,
        alias_runs: int = 0,
        booted: bool = False;
    def boot;

    def print(text: str);
    def register(cvar: Cvar) -> Cvar;
    def command(name: str, owner: str, usage: str = "", description: str = "") -> Command;

    def find(word: str) -> ConsoleName | None;

    def cvar(word: str) -> Cvar | None;
    def set_cvar(word: str, value: str, archive: bool = False) -> Cvar | None;
    def cvar_command(cvar: Cvar, args: list[str]);

    def run_alias(alias: Alias);
    def add_text(text: str);
    def insert_text(text: str);
    def next_command -> list[str];
    def run(args: list[str]) -> Command | None;
    def execute_text(text: str) -> list[list[str]];
    def completions(prefix: str) -> list[str];
    def archive_lines -> list[str];
    def sorted_cvars(pattern: str) -> list[Cvar];
    def builtin(args: list[str]);
    def alias_command(args: list[str]);
}

def command_line_end(text: str) -> int;
def command_tokens(line: str) -> list[str];
def command_line_text(words: list[str]) -> str;
def quote_command_word(text: str) -> str;
def name_matches(pattern: str, name: str) -> bool;

def:priv wildcard_match(pattern: str, word: str, p: int, w: int) -> bool;
