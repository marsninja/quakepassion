import math;

edge HasLightning: World --> LightningEvent {}

edge Electrode: LightningEvent --> Door {}

node LightningEvent {
    has activation: Signal,
        remaining: float = 0.0,
        beat: float = 0.0,
        speaker: Speaker | None = None;
}

glob BOSS_DORMANT: int = 0,
     BOSS_RISE: int = 1,
     BOSS_MISSILE: int = 2,
     BOSS_SHOCKA: int = 3,
     BOSS_SHOCKB: int = 4,
     BOSS_SHOCKC: int = 5,
     BOSS_DEATH: int = 6,
     BOSS_GONE: int = 7,
     BOSS_IDLE: int = 8;
def boss_frames(phase: int) -> int;
def boss_next(phase: int) -> int;

def load_lightning(world: World, bsp: Bsp);

def connect_electrodes(world: World, bsp: Bsp);
def electrode_point(door: Door) -> Vec3;

def boss_pose(enemy: Opponent);

walker ChthonTick {
    has player: Player,
        state: CombatState,
        dt: float,
        eye_height: float = 22.0,
        world: World | None = None;

    can begin with World entry;
    can lightning with LightningEvent entry;
    def bolt(event: LightningEvent, doors: list[Door]);

    can boss with Opponent entry;
    def enter(boss: Opponent, phase: int);
    def frame(boss: Opponent, index: int);
    def face(boss: Opponent);
    def missile(boss: Opponent, offset: Vec3);
}
