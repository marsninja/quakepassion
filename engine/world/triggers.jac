import math;

edge HasTrigger: World --> TouchTrigger {}

edge Activates: TouchTrigger --> Door | Signal {}

node TouchTrigger {
    has model: int,
        volume: CollisionMap,
        interval: float,
        once: bool = False,
        enabled: bool = True,
        cooldown: float = 0.0,
        activations: int = 0,
        signal: Signal | None = None,
        facing: Vec3 = Vec3(),
        touchable: bool = True,
        health: int = 0,
        max_health: int = 0,
        hulls: list[int] = [],
        skill: int = -1,
        monsters: bool = False,
        players: bool = True;
}

walker Activate {
    has player: Player | None = None,
        message: str = "",
        cues: list[str] = [];

    can targets with TouchTrigger entry;

    can signal with Signal entry;

    can request with Door entry;
}

def trigger_ready(trigger: TouchTrigger) -> bool;

walker TriggerTick {
    has start: Vec3,
        finish: Vec3,
        dt: float,
        touching: bool = True,
        top_drop: float = 0.0,
        player: Player | None = None,
        message: str = "",
        cues: list[str] = [],
        skill: int = -1,
        world: World | None = None,
        bots: list[Opponent] = [];

    can start_world with World entry;

    can contact with TouchTrigger entry;
}

def fire_trigger(trigger: TouchTrigger, player: Player | None, tally: TriggerTick | None = None);

walker ShootTrigger {
    has model: int = -1,
        amount: int = 0,
        origin: Vec3 = Vec3(),
        radius: float = 0.0,
        collision: CollisionMap | None = None,
        player: Player | None = None,
        message: str = "",
        cues: list[str] = [];

    can begin with World entry;

    can hit with TouchTrigger entry;
}

def load_triggers(world: World, bsp: Bsp, collision: CollisionMap | None = None);

def trigger_volume(volumes: CollisionMap, model: int) -> CollisionMap;

edge HasMonsterJump: World --> MonsterJump {}

node MonsterJump {
    has volume: CollisionMap,
        push: Vec3 = Vec3(),
        height: float = 200.0,
        reach: AABB = AABB(
            mins=Vec3(x=-1.0e30, y=-1.0e30, z=-1.0e30), maxs=Vec3(x=1.0e30, y=1.0e30, z=1.0e30)
        );
}

walker MonsterJumpTick {
    has launched: int = 0,
        movers: list[Opponent] = [],
        origins: list[Vec3] = [];

    can begin with World entry;

    can launch with MonsterJump entry;
}

def load_monster_jumps(world: World, bsp: Bsp);
