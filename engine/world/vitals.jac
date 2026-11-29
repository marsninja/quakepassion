walker CrashLand {
    has game: str,
        speed: float,
        water_depth: int = 0,
        cue: str = "",
        dealt: int = 0,
        kick: float = 0.0,
        drop: float = 0.0;

    can land with Player entry;
}

edge HasVoice: Player --> Voice {}

node Voice {
    has water_depth: int = 0,
        health: int = 100,
        air_used: float = 0.0,
        pain_wait: float = 0.0,
        burn_wait: float = 0.0,
        dead: bool = False,
        burst: bool = False,
        roll: int = 1;

    def pick(count: int) -> int;
}

def voice_of(player: Player) -> Voice;
def q3_gibbed(body: Player) -> bool;

walker VoiceTick {
    has game: str,
        dt: float,
        jumped: bool = False,
        cues: list[str] = [];

    can listen with Player entry;

    def q1(body: Player, voice: Voice, before: int, now: int, hurt: bool, held: float);

    def q2(body: Player, voice: Voice, before: int, now: int, hurt: bool, held: float);
}
