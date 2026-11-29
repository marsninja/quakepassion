glob MAX_INVENTORYVALUE: int = 999999;

obj TokenCursor {
    has tokens: list[ScriptToken],
        at: int = 0;

    def more -> bool;

    def peek -> ScriptToken | None;

    def next -> ScriptToken;

    def expect(text: str) -> ScriptToken;
    def check(text: str) -> bool;

    def expect_kind(kind: int) -> ScriptToken;
    def signed_number -> float;
}

obj WeightDice {
    has state: int = 1;

    def random -> float;
}

obj FuzzySeparator {
    has index: int,
        value: int,
        weight: float = 0.0,
        low: float = 0.0,
        high: float = 0.0,
        child: list[FuzzySeparator] = [];

    def ranged(dice: WeightDice) -> float;
}

def fuzzy_weight(inventory: list[int], cases: list[FuzzySeparator], k: int = 0) -> float;
def undecided_weight(
    inventory: list[int], cases: list[FuzzySeparator], dice: WeightDice, k: int = 0
) -> float;

obj WeightConfig {
    has names: list[str] = [],
        switches: list[list[FuzzySeparator]] = [];
    def find(name: str) -> int;
    def weight(inventory: list[int], number: int) -> float;
    def undecided(inventory: list[int], number: int, dice: WeightDice) -> float;
}

def read_weight_value(cursor: TokenCursor) -> float;
def read_fuzzy_weight(cursor: TokenCursor, fork: FuzzySeparator);
def read_separators(cursor: TokenCursor) -> list[FuzzySeparator];
def read_weight_config(tokens: list[ScriptToken]) -> WeightConfig;
def read_structure(cursor: TokenCursor) -> dict[str, list[ScriptToken]];

def structure_value(cursor: TokenCursor) -> ScriptToken;

def field_text(fields: dict[str, list[ScriptToken]], name: str) -> str;

def field_number(fields: dict[str, list[ScriptToken]], name: str) -> float;

def field_vector(fields: dict[str, list[ScriptToken]], name: str) -> Vec3;

obj ItemInfo {
    has classname: str,
        name: str = "",
        model: str = "",
        kind: int = 0,
        index: int = 0,
        respawntime: float = 0.0,
        mins: Vec3 = Vec3(),
        maxs: Vec3 = Vec3();
}

def read_item_config(tokens: list[ScriptToken]) -> list[ItemInfo];
def read_weapon_names(tokens: list[ScriptToken]) -> dict[int, str];

obj ChatPart {
    has kind: str = "text",
        text: str = "",
        number: int = 0;
}

obj ChatMessage {
    has parts: list[ChatPart] = [],
        used: float = -40.0;
}

def read_chat_message(cursor: TokenCursor) -> ChatMessage;
def chat_in_file(tokens: list[ScriptToken], name: str) -> bool;
def read_initial_chat(tokens: list[ScriptToken], name: str) -> dict[str, list[ChatMessage]];
def read_random_strings(tokens: list[ScriptToken]) -> dict[str, list[ChatMessage]];

obj SynonymList {
    has context: int = 0,
        words: list[str] = [],
        weights: list[float] = [],
        total: float = 0.0;
}

def read_synonyms(tokens: list[ScriptToken]) -> list[SynonymList];

obj MatchPiece {
    has variable: int = -1,
        strings: list[str] = [];
}

def read_joined_string(cursor: TokenCursor) -> str;
def read_match_pieces(cursor: TokenCursor, end: str) -> list[MatchPiece];

obj MatchTemplate {
    has context: int = 0,
        kind: int = 0,
        subtype: int = 0,
        pieces: list[MatchPiece] = [];
}

def read_match_templates(tokens: list[ScriptToken]) -> list[MatchTemplate];

glob RCKFL_AND: int = 1,
     RCKFL_NOT: int = 2,
     RCKFL_NAME: int = 4,
     RCKFL_STRING: int = 8,
     RCKFL_VARIABLES: int = 16,
     RCKFL_BOTNAMES: int = 32,
     RCKFL_GENDERFEMALE: int = 64,
     RCKFL_GENDERMALE: int = 128,
     RCKFL_GENDERLESS: int = 256;

obj ReplyKey {
    has flags: int = 0,
        text: str = "",
        pieces: list[MatchPiece] = [];
}

obj ReplyChat {
    has keys: list[ReplyKey] = [],
        priority: float = 0.0,
        messages: list[ChatMessage] = [];
}

def check_word(cursor: TokenCursor, name: str) -> bool;
def read_reply_chats(tokens: list[ScriptToken]) -> list[ReplyChat];
