glob BOT_WEAPON_NAMES: dict[str, str] = {
    "GAUNTLET": "gauntlet",
    "MACHINEGUN": "machinegun",
    "SHOTGUN": "shotgun",
    "GRENADELAUNCHER": "grenadelauncher",
    "ROCKETLAUNCHER": "rocketlauncher",
    "LIGHTNING": "lightning",
    "RAILGUN": "railgun",
    "PLASMAGUN": "plasmagun",
    "BFG10K": "bfg",
};

obj BotFiles {
    has library: AssetLibrary | None = None,
        texts: dict[str, str] = {},
        weights: dict[str, WeightConfig] = {},
        items: list[ItemInfo] = [],
        items_read: bool = False,
        weapons: dict[int, str] = {},
        weapons_read: bool = False,
        randoms: dict[str, list[ChatMessage]] = {},
        randoms_read: bool = False,
        replies: list[ReplyChat] = [],
        synonyms: list[SynonymList] = [],
        templates: list[MatchTemplate] = [],
        replies_read: bool = False,
        chats: dict[str, dict[str, list[ChatMessage]]] = {};
    def text(path: str) -> str;
    def sources(path: str) -> dict[str, str];

    def tokens(path: str) -> list[ScriptToken];
    def weight_config(path: str) -> WeightConfig;
    def item_config -> list[ItemInfo];
    def weapon_names -> dict[int, str];
    def random_strings -> dict[str, list[ChatMessage]];
    def read_replies;
    def initial_chat(path: str, name: str) -> dict[str, list[ChatMessage]];
}

def strip_comment(line: str) -> str;
def skill_blocks(text: str) -> dict[int, dict[str, str]];

def numeric(value: str) -> bool;
def values_at(blocks: dict[int, dict[str, str]], skill: float) -> dict[str, str];
def bounded(values: dict[str, str], key: str, fallback: float, low: float, high: float) -> float;

def unit(values: dict[str, str], key: str, fallback: float) -> float;
def character_from(
    text: str, fallback_text: str, skill: float, files: BotFiles | None = None
) -> BotCharacter;
def attach_bot_files(character: BotCharacter, values: dict[str, str], files: BotFiles);

def load_bot_character(files: BotFiles, aifile: str, skill: float) -> BotCharacter;
