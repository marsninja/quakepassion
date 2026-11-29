import math;

node LightRig {}

node Lamp {
    has origin: Vec3,
        color: Vec3,
        radius: float = 760.0,
        strength: float = 1.8,
        linear: bool = False;
}

edge Emits: LightRig --> Lamp {}

obj Illumination {
    has enabled: bool = False,
        ambient: Vec3 = Vec3(x=1.0, y=1.0, z=1.0),
        directed: Vec3 = Vec3(),
        direction: Vec3 = Vec3(z=1.0),
        rear: float = 0.0,
        model_space: bool = False,
        glow: bool = False;
    def at(seconds: float) -> Illumination;
    def shade(normal: Vec3) -> Vec3;
}

def glow_pulse(light: Vec3, seconds: float) -> Vec3;

glob MODEL_LIGHT_VIEW: int = 1,
     MODEL_LIGHT_MINLIGHT: int = 2,
     MODEL_LIGHT_FULLBRIGHT: int = 4,
     MODEL_LIGHT_GLOW: int = 8;

glob QUAKE_LIGHT_MIN: float = 5.0;

glob QUAKE2_SHADE_REAR: float = 13.0 / 44.0;

obj LightSpot {
    has face: int = -1,
        sample: int = 0;
}

obj LightPointSource {
    has faces: list[Face] = [],
        lightmaps: bytes = b"",
        channels: int = 1;
    def trace(point: Vec3) -> LightSpot abst;
    def light(point: Vec3, styles: dict[int, float]) -> Vec3 | None;
    def light_at(found: LightSpot, styles: dict[int, float]) -> Vec3 | None;
}

def shift_light(overbright: bool, red: int, green: int, blue: int) -> tuple[int, int, int];

obj LightGrid {
    has origin: Vec3 = Vec3(),
        size: Vec3 = Vec3(x=64.0, y=64.0, z=128.0),
        bounds: list[int] = [0, 0, 0],
        ambient: list[Vec3] = [],
        directed: list[Vec3] = [],
        directions: list[Vec3] = [];
    def sample(point: Vec3) -> Illumination;
}

def load_light_grid(
    data: bytes, mins: Vec3, maxs: Vec3, size: Vec3 = Vec3(x=64.0, y=64.0, z=128.0)
) -> LightGrid | None;

obj FlashLight {
    has origin: Vec3,
        color: Vec3,
        radius: float = 220.0,
        minlight: float = 0.0;
}

walker GatherLamps {
    has lamps: list[Lamp] = [];

    can start with LightRig entry;

    can gather with Lamp entry;
}

obj ProbeRegion {
    has origin: Vec3,
        spacing: Vec3 = Vec3(x=160.0, y=160.0, z=80.0),
        counts: list[int] = [4, 4, 4],
        samples: list[Illumination] = [],
        valid: list[bool] = [];

    def sample(point: Vec3) -> Illumination;
}

obj ModelLight {
    has origin: Vec3 = Vec3(),
        spot_origin: Vec3 = Vec3(),
        spot: LightSpot | None = None,
        row: int = -1,
        flags: int = -1,
        serial: int = -1,
        dynamic: int = -1,
        styles: dict[int, float] | None = None,
        result: Illumination = Illumination();
}

obj Lighting {
    has rig: LightRig = LightRig(),
        regions: list[ProbeRegion] = [],
        lookup: list[int] = [],
        lookup_columns: int = 0,
        lookup_rows: int = 0,
        lookup_cell: float = 160.0,
        dynamic: list[FlashLight] = [],
        cache_hit: bool = False,
        grid: LightGrid | None = None,
        game: str = "",
        point: LightPointSource | None = None,
        styles: dict[int, float] = {},
        style_source: LightStyles | None = None,
        dynamic_version: int = 0;
    def set_dynamic(lights: list[FlashLight]);

    def region_at(point: Vec3) -> int;
    def sample(point: Vec3, include_dynamic: bool = True) -> Illumination;
    def light_model(
        origin: Vec3, yaw: float = 0.0, flags: int = 0, held: ModelLight | None = None
    ) -> Illumination;

    def build_model_light(
        origin: Vec3, row: int, flags: int, held: ModelLight | None
    ) -> Illumination;
    def point_light(source: LightPointSource, origin: Vec3, held: ModelLight | None) -> Vec3 | None;
    def quake_model_light(
        source: LightPointSource, origin: Vec3, flags: int, held: ModelLight | None = None
    ) -> Illumination;
    def quake2_model_light(
        source: LightPointSource, origin: Vec3, row: int, flags: int, held: ModelLight | None = None
    ) -> Illumination;
}

obj Occluder {
    def visibility(point: Vec3, target: Vec3) -> float;
}

obj TraceOccluder(Occluder) {
    has collision: CollisionMap,
        excluded: list[int] = [];
    def visibility(point: Vec3, target: Vec3) -> float;
}

def irradiance(
    point: Vec3,
    normal: Vec3,
    lamps: list[Lamp],
    collision: CollisionMap,
    excluded: list[int],
    probe: bool = False,
) -> Illumination;

def shade(
    point: Vec3, normal: Vec3, lamps: list[Lamp], occluder: Occluder, probe: bool = False
) -> Illumination;
