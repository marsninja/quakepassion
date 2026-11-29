glob CVAR_ARCHIVE: int = 1,
     CVAR_ROM: int = 64,
     CVAR_USER_CREATED: int = 128;

node ConsoleName {
    has name: str,
        description: str = "";
    def answers(word: str) -> bool;
}

node Cvar(ConsoleName) {
    has reset_text: str = "",
        flags: int = 0,
        kind: str = "string",
        low: float = 0.0,
        high: float = 0.0,
        aliases: list[str] = [],
        text: str = "",
        number: float = 0.0,
        integer: int = 0,
        modified: bool = False;
    def postinit;

    def answers(word: str) -> bool;
    def assign(value: str) -> bool;
    def on -> bool;
    def flag_letters -> str;
}

def cvar_number(text: str) -> float;
def cvar_number_text(value: float) -> str;
