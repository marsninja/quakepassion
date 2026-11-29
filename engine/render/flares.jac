import math;

obj FlareCvars {
    has flares: Cvar = Cvar(
            name="r_flares",
            reset_text="0",
            kind="bool",
            flags=CVAR_ARCHIVE,
            description="draw light flares",
        ),
        size: Cvar = Cvar(
            name="r_flareSize",
            reset_text="40",
            kind="float",
            low=0.0,
            high=640.0,
            description="a flare's size on screen, in 640ths of the view's width",
        ),
        fade: Cvar = Cvar(
            name="r_flareFade",
            reset_text="7",
            kind="float",
            low=0.1,
            high=1000.0,
            description="how fast a flare fades in and out, per second",
        );
}

def flare_fog(level: Level, fog: int, origin: Vec3, eye: Vec3, forward: Vec3) -> float;
def flare_reach(depth: float, size: float, tan_x: float) -> float;

obj ViewLens(FlareLens) {
    has combined: Matrix,
        modelview: Matrix,
        projection: Matrix;
    def place(point: Vec3) -> FlarePlace;
    def depth_from(spot: FlarePlace, value: float) -> float;

    def scene_depth(spot: FlarePlace) -> float;
}

obj FlareRenderer {
    has cvars: FlareCvars = FlareCvars(),
        texture: int = 0,
        frame: int = 0,
        portal_frame: int = 0,
        adds: int = 0,
        tests: int = 0,
        renders: int = 0;
    def declare(shell: Shell);
    def upload(level: Level);
    def draw(
        world: World,
        level: Level,
        shown: dict[int, bool],
        quads: EffectQuads,
        eye: Vec3,
        forward: Vec3,
        now: float,
        portal: bool = False,
    );

    def close;
}
