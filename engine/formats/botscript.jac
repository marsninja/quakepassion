glob TT_STRING: int = 1,
     TT_LITERAL: int = 2,
     TT_NUMBER: int = 3,
     TT_NAME: int = 4,
     TT_PUNCTUATION: int = 5;

glob SCRIPT_PUNCTUATIONS: list[str] = [
    ">>=",
    "<<=",
    "...",
    "##",
    "&&",
    "||",
    ">=",
    "<=",
    "==",
    "!=",
    "*=",
    "/=",
    "%=",
    "+=",
    "-=",
    "++",
    "--",
    "&=",
    "|=",
    "^=",
    ">>",
    "<<",
    "->",
    "::",
    ".*",
    "*",
    "/",
    "%",
    "+",
    "-",
    "=",
    "&",
    "|",
    "^",
    "~",
    "!",
    ">",
    "<",
    ".",
    ",",
    ";",
    ":",
    "?",
    "(",
    ")",
    "{",
    "}",
    "[",
    "]",
    "\\",
    "#",
    "$",
];

obj ScriptToken {
    has kind: int,
        text: str,
        number: float = 0.0,
        whole: int = 0,
        integer: bool = False,
        line: int = 0,
        first: bool = False,
        spaced: bool = False,
        fresh: bool = True;
}

def script_digit(c: str) -> bool;

def script_name_char(c: str) -> bool;
def script_escape(c: str) -> str;
def lex_script(text: str) -> list[ScriptToken];
def script_includes(text: str) -> list[str];

obj ScriptDefine {
    has name: str,
        params: list[str] = [],
        function: bool = False,
        body: list[ScriptToken] = [];
}

obj EvalValue {
    has whole: int = 0,
        number: float = 0.0,
        depth: int = 0;
}

obj EvalOperator {
    has mark: str,
        priority: int,
        depth: int;
}

def operator_priority(mark: str) -> int;

def truth(value: bool) -> int;
def c_divide(a: int, b: int) -> int;
def evaluate_tokens(
    tokens: list[ScriptToken], integer: bool, defines: dict[str, ScriptDefine]
) -> EvalValue;

obj BotScript {
    has files: dict[str, str] = {},
        defines: dict[str, ScriptDefine] = {},
        scripts: list[list[ScriptToken]] = [],
        places: list[int] = [],
        pending: list[ScriptToken] = [],
        skipping: list[bool] = [],
        decided: list[bool] = [],
        expansions: int = 0;
    def tokens(path: str) -> list[ScriptToken];

    def push_file(path: str);
    def next_raw -> ScriptToken | None;

    def unread(tokens: list[ScriptToken]);
    def directive_line(line: int) -> list[ScriptToken];

    def active -> bool;
    def directive(hash_mark: ScriptToken);
    def define(words: list[ScriptToken]);
    def expand_all(tokens: list[ScriptToken]) -> list[ScriptToken];
    def read_arguments -> list[list[ScriptToken]];
    def expand(name: ScriptToken, made: ScriptDefine) -> bool;
    def dollar(word: ScriptToken);
    def read(directives: bool = True) -> ScriptToken | None;
}

def precompile(path: str, files: dict[str, str]) -> list[ScriptToken];
