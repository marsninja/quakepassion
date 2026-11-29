edge HasLiquid: LiquidSpace --> LiquidVolume {}

node LiquidSpace {}

node LiquidVolume {
    has kind: int,
        volume: CollisionMap,
        model: int = 0,
        offset: Vec3 = Vec3(),
        currents: int = 0;
}

walker SampleLiquid {
    has point: Vec3,
        result: int = 0,
        currents: int = 0;

    can begin with LiquidSpace entry;
    can sample with LiquidVolume entry;
}

walker TraceLiquid {
    has start: Vec3,
        finish: Vec3,
        mins: Vec3 = Vec3(),
        maxs: Vec3 = Vec3(),
        result: Trace = Trace();

    can begin with LiquidSpace entry;

    can sweep with LiquidVolume entry;
}

obj LiquidSample {
    has kind: int = 0,
        currents: int = 0;
}

obj Immersion {
    has depth: int = 0,
        kind: int = 0,
        current: Vec3 = Vec3();
}

obj LiquidProbe {
    def kind_at(point: Vec3) -> int;
}

obj BrushLiquids(LiquidProbe) {
    has space: LiquidSpace;

    def kind_at(point: Vec3) -> int;
}

def liquid_kind(contents: int, game: str) -> int;
def add_liquid_volumes(space: LiquidSpace, bsp: Bsp, model: int);

def load_liquids(bsp: Bsp) -> LiquidSpace;
