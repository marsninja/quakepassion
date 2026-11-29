import math;

edge HasTrail: World --> ShotTrail {}

node ShotTrail {
    has start: Vec3,
        finish: Vec3,
        remaining: float = 0.2,
        kind: str = "rail",
        lifetime: float = 0.2,
        age: float = 0.0,
        width: float = 4.0;
}

def rail_trail(world: World, start: Vec3, finish: Vec3, kind: str = "rail");
def beam_trail(world: World, start: Vec3, finish: Vec3, kind: str, width: float = 4.0);
def impact_spray(world: World, origin: Vec3, normal: Vec3, blood: bool = False, weapon: str = "");
def missile_impact_particles(world: World, game: str, effect: str, origin: Vec3, normal: Vec3);
def teleport_splash(world: World, origin: Vec3);

edge HasMark: World --> ImpactMark {}

node ImpactMark {
    has pos: Vec3,
        normal: Vec3,
        shader: str,
        radius: float,
        angle: float = 0.0,
        color: Vec3 = Vec3(x=1.0, y=1.0, z=1.0),
        alpha_fade: bool = False,
        age: float = 0.0,
        fragments: list[list[Vec3]] = [];
}

glob MARK_TOTAL_TIME: float = 10.0,
     MARK_FADE_TIME: float = 1.0,
     MAX_MARK_POLYS: int = 256;

node MarkSurfaces {
    def fragments(points: list[Vec3], projection: Vec3) -> list[list[Vec3]];
}

edge HasMarkSurfaces: World --> MarkSurfaces {}

edge HasImpactSound: World --> ImpactSound {}

node ImpactSound {
    has pos: Vec3,
        sound: str,
        heard: bool = False,
        remaining: float = 0.1;
}

def impact_roll(origin: Vec3, salt: float = 0.0) -> float;
def impact_mark(
    world: World,
    shader: str,
    origin: Vec3,
    normal: Vec3,
    radius: float,
    color: Vec3 = Vec3(x=1.0, y=1.0, z=1.0),
    alpha_fade: bool = False,
);
def mark_fragments(
    world: World, origin: Vec3, facing: Vec3, angle: float, radius: float
) -> list[list[Vec3]];
def mark_axes(normal: Vec3, angle: float) -> list[Vec3];

def impact_sound(world: World, origin: Vec3, sound: str);
def ricochet_sound(game: str, weapon: str, roll: float) -> str;

obj MarkLook {
    has shader: str = "",
        radius: float = 0.0,
        alpha_fade: bool = False;
}

def mark_look(game: str, weapon: str) -> MarkLook;

glob RAIL_MARK_COLOR: Vec3 = Vec3(x=1.0, y=0.0, z=1.0);
def wall_impact(
    world: World,
    game: str,
    weapon: str,
    origin: Vec3,
    normal: Vec3,
    surface: int = 0,
    model: int = 0,
);

obj Quake3Blast {
    has kind: str = "",
        sprite: bool = False,
        duration: float = 0.6,
        light: float = 0.0,
        light_color: Vec3 = Vec3(x=1.0, y=1.0);
}

def quake3_blast(weapon: str) -> Quake3Blast;

glob QUAKE3_LOCAL_ENTITIES: int = 512;
def quake3_local_explosion(
    world: World,
    kind: str,
    origin: Vec3,
    direction: Vec3,
    duration: float,
    skew: bool = True,
    light: float = 0.0,
    light_color: Vec3 = Vec3(),
);
def quake3_missile_hit_wall(
    world: World, weapon: str, origin: Vec3, direction: Vec3, marked: bool = True
);
def quake3_missile_hit_player(
    world: World, weapon: str, origin: Vec3, direction: Vec3, viewer: bool = False
);
def quake3_bleed(world: World, origin: Vec3);
def missile_hit_flesh(
    world: World, game: str, weapon: str, origin: Vec3, direction: Vec3, viewer: bool = False
);

obj BlastLook {
    has lifetime: float = 0.6,
        light: Vec3 = Vec3(),
        light_radius: float = 0.0,
        sound: str = "",
        sparks: int = 0;
}

def blast_look(kind: str) -> BlastLook;
def blast_kind(game: str, effect: str) -> str;

edge HasExplosion: World --> Explosion {}

node Explosion {
    has pos: Vec3,
        kind: str,
        lifetime: float = 0.6,
        age: float = 0.0,
        light: Vec3 = Vec3(),
        light_radius: float = 0.0,
        sound: str = "",
        heard: bool = False,
        variant: int = 0,
        direction: Vec3 = Vec3(z=1.0),
        rotation: float = 0.0;
}

glob SPAWN_EFFECT_KIND: str = "q3_teleport",
     SPAWN_EFFECT_TIME: float = 0.5;
def spawn_effect(world: World, origin: Vec3);
def explode(world: World, origin: Vec3, kind: str);

walker ParticleTick {
    has dt: float,
        world: World | None = None;

    can begin with World entry;

    can wear with ImpactMark entry;

    can fade_sound with ImpactSound entry;

    can burn with Explosion entry;

    can fade with ShotTrail entry;
    can advance with ParticleField entry;
}
