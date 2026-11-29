def q1_gibs(
    threshold: int, head: str, pieces: list[str], sound: str = "sound/player/udeath.wav"
) -> GibRule;

def q2_gibs(threshold: int, head: str, bones: int, meat: int, extra: list[str] = []) -> GibRule;

def gib_rule(game: str, kind: str) -> GibRule | None;
def link_gibs(
    world: World,
    victim: Entity,
    rule: GibRule,
    library: AssetLibrary,
    source: str,
    resources: dict[str, ModelResource],
) -> bool;
