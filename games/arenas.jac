import os;

obj ArenaInfo {
    has map: str,
        longname: str = "",
        bots: list[str] = [],
        fraglimit: int = 20,
        timelimit: int = 0,
        types: list[str] = [],
        special: str = "";
}

obj BotInfo {
    has name: str,
        model: str = "sarge",
        skin: str = "default",
        aifile: str = "",
        arena_lord: bool = False;
}

def info_blocks(text: str) -> list[dict[str, str]];
def arena_limits(block: dict[str, str]) -> tuple[int, int];

def parse_arenas(text: str) -> list[ArenaInfo];

def parse_bots(text: str) -> list[BotInfo];
def ladder(arenas: list[ArenaInfo]) -> list[ArenaInfo];
def arena_loading_lines(arena: ArenaInfo | None) -> list[str];

def find_arena(arenas: list[ArenaInfo], name: str) -> ArenaInfo | None;

def find_bot(bots: list[BotInfo], name: str) -> BotInfo;

def load_arenas(library: AssetLibrary) -> list[ArenaInfo];

def load_bots(library: AssetLibrary) -> list[BotInfo];

obj ArenaProgress {
    has best: dict[str, int] = {};

    def path -> str;

    def load;

    def record(name: str, place: int);
}

def next_arena(arenas: list[ArenaInfo], name: str) -> str;

glob ARENAS_PER_TIER: int = 4;
def tier_arenas(arenas: list[ArenaInfo]) -> list[ArenaInfo];
def tier_completed(arenas: list[ArenaInfo], best: dict[str, int], name: str) -> int;
def last_tier(arenas: list[ArenaInfo]) -> int;
def info_value(info: str, key: str) -> str;
def info_with(info: str, key: str, value: str) -> str;
def postgame_film(won: int, last: int) -> tuple[str, str];
def tier_video_due(videos: str, tier: int) -> bool;

obj AwardLog {
    has totals: dict[str, int] = {};

    def path -> str;

    def load;
    def log(kind: str, amount: int);
}

glob AWARD_KINDS: list[str] = [
    "accuracy",
    "impressive",
    "excellent",
    "gauntlet",
    "frags",
    "perfect",
];

obj Medal {
    has kind: str,
        amount: int;
}

def postgame_medals(
    accuracy: int,
    impressive: int,
    excellent: int,
    gauntlet: int,
    frags: int,
    perfect: bool,
    career: int,
) -> list[Medal];
