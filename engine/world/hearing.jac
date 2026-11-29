obj HearingRule {
    has started: str = "",
        loops: str = "",
        blasts: str = "",
        impacts: str = "",
        fat: float = 0.0;
}

glob HEARING_RULES: dict[str, HearingRule] = {
    "q2": HearingRule(started="phs", loops="frame", blasts="phs", impacts="pvs", fat=8.0),
    "q3": HearingRule(started="frame", loops="frame", blasts="frame", impacts="frame"),
};
def hearing_rule(game: str) -> HearingRule | None;

walker SoundReach {
    has level: Level,
        rule: HearingRule,
        origin: Vec3,
        eye: Vec3,
        silenced: list[Projectile] = [],
        origin_cluster: int = -1,
        origin_area: int = 0,
        eye_area: int = 0,
        eye_clusters: list[int] = [];

    can begin with World entry;
    def hears(leaf: int, how: str) -> bool;
    def sent(leaf: int, how: str) -> bool;
    def framed(leaf: int) -> bool;

    can speaker with Speaker entry;

    can blast with Explosion entry;

    can impact with ImpactSound entry;

    can missile with Projectile entry;
}
