obj Obituary {
    has victim: Actor,
        killer: Actor | None,
        means: str,
        serial: int;
}

obj ChatLine {
    has speaker: Actor | None,
        name: str,
        text: str,
        serial: int;
}

edge HasMatch: World --> ArenaMatch {}

node ArenaMatch {
    has fraglimit: int = 20,
        timelimit: int = 0,
        time_called: int = 0,
        title: str = "",
        elapsed: float = 0.0,
        warmup: float = 0.0,
        finished: bool = False,
        winner: str = "",
        lead: int = 2,
        frags_called: int = 0,
        prepared: bool = False,
        obituaries: list[Obituary] = [],
        obituary_serial: int = 0,
        chats: list[ChatLine] = [],
        chat_serial: int = 0;
    def say(speaker: Actor | None, name: str, text: str);
    def announce_death(victim: Actor, killer: Actor | None, means: str);
}

edge Competes: ArenaMatch --> Actor {
    has name: str = "",
        frags: int = 0,
        deaths: int = 0,
        down: bool = False,
        human: bool = False,
        excellent: int = 0,
        impressive: int = 0,
        humiliation: int = 0,
        last_frag: float = -100.0,
        award: str = "",
        award_until: float = -1.0;
}

glob REWARD_SPRITE_TIME: float = 2.0;
def show_award(score: Competes, kind: str, now: float);

edge HasSpawn: World --> SpawnPoint {}

node SpawnPoint {
    has pos: Vec3 = Vec3(),
        yaw: float = 0.0;
}

obj Standing {
    has name: str,
        frags: int,
        deaths: int,
        human: bool;
}

obj ScoreRow {
    has actor: Actor,
        name: str,
        frags: int,
        deaths: int,
        human: bool,
        excellent: int = 0,
        impressive: int = 0,
        humiliation: int = 0,
        rank: int = 0,
        tied: bool = False;
}

walker RankScores {
    has rows: list[ScoreRow] = [];

    can rank with ArenaMatch entry;
}

def score_rows(contest: ArenaMatch) -> list[ScoreRow];
def place_string(rank: int, tied: bool) -> str;

def match_of(world: World) -> ArenaMatch | None;

def standings(contest: ArenaMatch) -> list[Standing];
def credit_impressive(contest: ArenaMatch, actor: Actor);

def competitor_name(contest: ArenaMatch, actor: Actor) -> str;

def ordinal(place: int) -> str;
def obituary(victim: str, killer: str, means: str) -> str;

walker MatchTick {
    has dt: float,
        cues: list[str] = [],
        messages: list[str] = [],
        obituaries: list[str] = [],
        prints: list[str] = [],
        ended: bool = False;

    can tally with ArenaMatch entry;
    def score_tied(entries: list[Competes]) -> bool;
    def exit_rules(contest: ArenaMatch, entries: list[Competes]);
    def end_match(contest: ArenaMatch, entries: list[Competes]);
    def time_warnings(contest: ArenaMatch);
    def announce(contest: ArenaMatch, entries: list[Competes]);
}

walker ChooseSpawn {
    has avoid: list[Vec3] = [],
        occupied: list[Vec3] = [],
        seed: int = 1,
        chosen: SpawnPoint | None = None,
        spots: list[SpawnPoint] = [],
        ranks: list[float] = [];

    can begin with World entry;

    can rank with SpawnPoint entry;

    def pick -> SpawnPoint | None;
}

def join_match(world: World, player: Actor, name: str = "You") -> ArenaMatch | None;
