import math;

glob PARTICLE_STATIC: int = 0,
     PARTICLE_GRAV: int = 1,
     PARTICLE_SLOWGRAV: int = 2,
     PARTICLE_FIRE: int = 3,
     PARTICLE_EXPLODE: int = 4,
     PARTICLE_EXPLODE2: int = 5,
     PARTICLE_BLOB: int = 6,
     PARTICLE_BLOB2: int = 7,
     PARTICLE_QUAKE2: int = 8,
     PARTICLE_SPARK: int = 9,
     PARTICLE_GLOW: int = 10;

glob QUAKE_RAMP1: list[int] = [111, 109, 107, 105, 103, 101, 99, 97],
     QUAKE_RAMP2: list[int] = [111, 110, 109, 108, 107, 106, 104, 102],
     QUAKE_RAMP3: list[int] = [109, 107, 6, 5, 4, 3, 0, 0];

glob QUAKE_PARTICLE_GRAVITY: float = 40.0,
     QUAKE2_PARTICLE_GRAVITY: float = 40.0;

glob PARTICLE_LIMIT: int = 4096,
     PUFF_LIMIT: int = 512;

obj Particle {
    has origin: Vec3,
        velocity: Vec3 = Vec3(),
        accel: Vec3 = Vec3(),
        born: float = 0.0,
        life: float = 1.0,
        kind: int = PARTICLE_STATIC,
        color: int = 0,
        ramp: float = 0.0,
        alpha: float = 1.0,
        fade: float = 0.0;
}

obj ParticleState {
    has position: Vec3 = Vec3(),
        color: int = 0,
        alpha: float = 1.0,
        alive: bool = False;
}

obj Puff {
    has origin: Vec3,
        velocity: Vec3 = Vec3(),
        radius: float = 8.0,
        color: Vec3 = Vec3(x=1.0, y=1.0, z=1.0),
        alpha: float = 1.0,
        born: float = 0.0,
        life: float = 1.0,
        shader: str = "",
        rotation: float = 0.0,
        fall: float = 0.0;
}

obj PuffState {
    has position: Vec3 = Vec3(),
        radius: float = 0.0,
        alpha: float = 0.0,
        alive: bool = False;
}

node ParticleField {
    has game: str = "",
        clock: float = 0.0,
        seed: int = 1,
        tracers: int = 0,
        fresh: list[Particle] = [],
        puffs: list[Puff] = [],
        avelocities: list[float] = [];
    def rand -> int;
    def frand -> float;
    def crand -> float;
    def roll(n: int) -> int;
    def add(particle: Particle);

    def add_puff(puff: Puff);
}

edge HasParticles: World --> ParticleField {}

def particle_field(world: World, game: str = "") -> ParticleField;
def quake_ramp(particle: Particle, t: float) -> tuple[int, bool];
def particle_state(particle: Particle, now: float) -> ParticleState;
def puff_state(puff: Puff, now: float, eye: Vec3) -> PuffState;
def quake_rocket_trail(field: ParticleField, start: Vec3, end: Vec3, kind: int);
def quake_jitter(field: ParticleField, point: Vec3, span: int, offset: int) -> Vec3;
def quake_particle_explosion(field: ParticleField, origin: Vec3);
def quake_blob_explosion(field: ParticleField, origin: Vec3);
def quake_particle_effect(
    field: ParticleField, origin: Vec3, direction: Vec3, color: int, count: int
);
def quake_lava_splash(field: ParticleField, origin: Vec3);
def quake_teleport_splash(field: ParticleField, origin: Vec3);
def quake2_particle(
    field: ParticleField, origin: Vec3, velocity: Vec3, accel: Vec3, color: int, fade: float
) -> Particle;
def quake2_particle_effect(
    field: ParticleField, origin: Vec3, direction: Vec3, color: int, count: int
);
def quake2_explosion_particles(field: ParticleField, origin: Vec3);
def quake2_blaster_particles(field: ParticleField, origin: Vec3, direction: Vec3);
def quake2_teleport_particles(field: ParticleField, origin: Vec3);
def quake2_teleporter_particles(field: ParticleField, origin: Vec3);

glob QUAKE2_VERTEX_NORMALS: int = 162,
     QUAKE2_BFG_BEAM_LENGTH: float = 16.0;
def quake2_bfg_particles(field: ParticleField, origin: Vec3);
def quake2_rail_trail(field: ParticleField, start: Vec3, end: Vec3);
def quake2_blaster_trail(field: ParticleField, start: Vec3, end: Vec3);
def quake2_diminishing_trail(
    field: ParticleField, start: Vec3, end: Vec3, count: int, gib: bool
) -> int;
def quake2_rocket_trail(field: ParticleField, start: Vec3, end: Vec3, count: int) -> int;
def quake3_smoke_trail(
    field: ParticleField,
    start: Vec3,
    end: Vec3,
    since: float,
    until: float,
    radius: float,
    life: float,
) -> float;
def quake3_blood_trail(
    field: ParticleField, start: Vec3, end: Vec3, since: float, until: float
) -> float;
def spark_spray(field: ParticleField, origin: Vec3, direction: Vec3, color: int, count: int);
def quake_trail_kind(flags: int) -> int;
