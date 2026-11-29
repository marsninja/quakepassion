import math;

glob TRAIL_LENGTH: int = 8;

node PlayerTrail {
    has clock: float = 0.0,
        frame_wait: float = 0.0;
}

node TrailMark {
    has pos: Vec3,
        stamp: float,
        yaw: float = 0.0;
}

edge HasTrail: World --> PlayerTrail {}

edge Crumb: PlayerTrail --> TrailMark {}

def trail_of(world: World) -> PlayerTrail;

walker TrailTick {
    has player: Player,
        dt: float,
        collision: CollisionMap;

    can begin with World entry;
    can follow with PlayerTrail entry;

    def lay(trail: PlayerTrail);
}

def next_crumb(world: World, since: float) -> TrailMark | None;
def first_crumb(world: World, since: float, eye: Vec3, collision: CollisionMap) -> TrailMark | None;

def trail_clock(world: World) -> float;
