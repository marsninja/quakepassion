node PlayerBody(Entity) {
    has body: PlayerRig = PlayerRig(),
        seconds: float = -1.0,
        shots: int = 0,
        cues: list[str] = [];
}

edge HasBody: World --> PlayerBody {}

edge Carries: PlayerBody --> WeaponKit {
    has key: str = "";
}

def player_body(rig: PlayerRig) -> PlayerBody;
def pose_player_body(
    body: PlayerBody,
    player: Player,
    eye_height: float,
    weapon: str,
    seconds: float,
    hurt: bool = False,
    shots: int = -1,
);
def follow_body(
    world: World,
    player: Player,
    eye_height: float,
    weapon: str,
    seconds: float,
    hurt: bool = False,
    shots: int = -1,
) -> list[str];
def show_body(
    world: World,
    player: Player,
    eye_height: float,
    weapon: str,
    seconds: float,
    shown: bool,
    area: Area | None = None,
    shots: int = -1,
) -> PlayerBody | None;
