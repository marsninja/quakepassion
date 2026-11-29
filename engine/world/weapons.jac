obj WeaponRule {
    has slot: int,
        key: str,
        name: str,
        ammo: str = "",
        capacity: int = 0,
        pickup_ammo: int = 0,
        cost: int = 1,
        damage: int = 10,
        kick: int = -1,
        interval: float = 0.1,
        pellets: int = 1,
        spread: float = 0.0,
        vertical_spread: float = 0.0,
        reach: float = 8192.0,
        speed: float = 0.0,
        splash: int = 0,
        radius: float = 0.0,
        beam_damage: int = 0,
        beam_radius: float = 0.0,
        burst_damage: int = 0,
        burst_radius: float = 0.0,
        gravity: bool = False,
        fuse: float = 5.0,
        piercing: bool = False,
        model: str = "",
        effect: str = "",
        hand_thrown: bool = False,
        avoid_underwater: bool = False,
        circular: bool = False,
        punch: float = 0.0,
        punch_time: float = 0.0,
        raise_time: float = 0.0,
        lower_time: float = 0.0,
        game: str = "",
        role: int = 0,
        item: str = "",
        game_slot: int = 0,
        muzzle: Vec3 = Vec3(),
        muzzle_level: bool = False,
        muzzle_alternates: bool = False,
        muzzle_jitter: float = 0.0,
        muzzle_orbit: float = 0.0;
}

obj ViewWeaponRule {
    has slot: int,
        model: str,
        hand: str = "",
        fire_first: int = 0,
        fire_last: int = -1,
        idle_first: int = 0,
        idle_last: int = 0,
        loop_first: int = -1,
        loop_last: int = -1,
        release_idle: bool = False,
        release_skip: int = -1,
        swings: list[int] = [],
        pause_frames: list[int] = [],
        blend_frames: bool = False,
        kick_back: float = 0.0,
        kick_shake: float = 0.0,
        kick_twist: list[float] = [],
        lower_first: int = -1,
        lower_last: int = -1,
        raise_first: int = -1,
        raise_last: int = -1,
        switch_rate: float = 10.0,
        game: str = "",
        game_slot: int = 0;
}

glob PASSION_SLOT_BASE: dict[str, int] = {"q1": 10, "q2": 20, "q3": 40};

def passion_slot(game: str, slot: int) -> int;
def owned_kind(rule: WeaponRule) -> str;
def switch_frame(rule: ViewWeaponRule, count: int, lowering: bool, elapsed: float) -> int;
def grenade_frame(phase: int, clock: float, thrown: float) -> int;

glob GUN_FRAME_TIME: float = 0.1;

obj GunAnimation {
    has frame: int = 0,
        previous: int = 0,
        stepped_at: float = 0.0,
        firing: bool = False,
        swing: int = 0,
        last_shot: float = -100.0,
        dice: int = 1;
    def ready(rule: ViewWeaponRule, seconds: float);
    def shot(rule: ViewWeaponRule, seconds: float);
    def advance(rule: ViewWeaponRule, seconds: float, held: bool);

    def next_frame(rule: ViewWeaponRule, cycling: bool) -> int;
    def share(rule: ViewWeaponRule, seconds: float) -> float;
}
