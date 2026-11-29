node TrailEmitter {
    has last: Vec3 = Vec3(),
        count: int = 1024,
        since: float = 0.0,
        framed: float = -1.0;
    def new_frame(clock: float) -> bool;
}

edge LeavesTrail: Projectile | Gib | Fixture --> TrailEmitter {}

glob QUAKE_MISSILE_TRAILS: dict[str, int] = {
    "q1_rocket": 0,
    "q1_lavaball": 0,
    "q1_grenade": 1,
    "q1_wizspike": 3,
    "q1_knightspike": 5,
    "q1_zombiegib": 4,
    "q1_vorepod": 6,
};

walker EmitTrails {
    has field: ParticleField | None = None,
        blend: TickBlend = TickBlend();

    can begin with World entry;
    def emitter_of(owner: Projectile | Gib | Fixture, at: Vec3) -> TrailEmitter;

    can missile with Projectile entry;

    can gib with Gib entry;
    can sparkle with Fixture entry;
}
