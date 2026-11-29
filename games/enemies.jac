glob Q1_FLASH: Vec3 = Vec3(x=1.0, y=0.65, z=0.25),
     Q2_GUN_FLASH: Vec3 = Vec3(x=1.0, y=1.0, z=0.0),
     Q2_ROCKET_FLASH: Vec3 = Vec3(x=1.0, y=0.5, z=0.2),
     Q2_GRENADE_FLASH: Vec3 = Vec3(x=1.0, y=0.5, z=0.0),
     Q2_RAIL_FLASH: Vec3 = Vec3(x=0.5, y=0.5, z=1.0),
     Q2_BFG_FLASH: Vec3 = Vec3(x=0.5, y=1.0, z=0.5);
def two(number: int) -> str;
def span(family: str, first: int, last: int) -> list[str];
def on_frame(frame: int, sound: str) -> FrameEvent;
def span2(family: str, first: int, last: int) -> list[str];
def soldier_shot(
    kind: str, name: str, frames: list[str], fire: float, muzzle: Vec3
) -> AttackProfile;
def soldier_attacks(kind: str) -> list[AttackProfile];
def infantry_dying_shots -> list[FrameEvent];
def insane_pains(name: str, frames: list[str], events: list[FrameEvent]) -> list[Reaction];
def insane_deaths(name: str, frames: list[str]) -> list[Reaction];

def enemy_rule(game: str, kind: str, flags: int = 0) -> OpponentRule | None;
