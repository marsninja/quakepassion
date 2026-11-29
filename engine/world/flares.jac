edge HasFlare: World --> LightFlare {}

glob FLARE_DEPTH_SLACK: float = 24.0;

obj FlarePlace {
    has on_screen: bool = False,
        x: float = 0.0,
        y: float = 0.0,
        depth: float = 0.0;
}

obj FlareLens {
    def place(point: Vec3) -> FlarePlace abst;
    def scene_depth(spot: FlarePlace) -> float abst;
}

obj FlareSight {
    has added: int = -2,
        visible: bool = False,
        fade_time: float = 0.0,
        intensity: float = 0.0,
        shade: Vec3 = Vec3(),
        spot: FlarePlace = FlarePlace();
    def add(frame: int, now: float, shade: Vec3, spot: FlarePlace);
    def settle(seen: bool, now: float, rate: float);
}

node LightFlare {
    has face: int,
        origin: Vec3,
        color: Vec3,
        normal: Vec3,
        fog: int = -1,
        main: FlareSight = FlareSight(),
        portal: FlareSight = FlareSight();

    def sight(portal: bool) -> FlareSight;
    def shade_from(eye: Vec3) -> Vec3;
}

def seed_flares(world: World, surfaces: list[FlareSurface]);

walker WatchFlares {
    has lens: dyn FlareLens,
        eye: Vec3 = Vec3(),
        shown: dict[int, bool] = {},
        frame: int = 0,
        now: float = 0.0,
        fade_rate: float = 7.0,
        portal: bool = False,
        lit: list[LightFlare] = [],
        adds: int = 0,
        tests: int = 0;

    can begin with World entry;

    can watch with LightFlare entry;
}
