edge HasFixture: World --> Fixture {}

edge Hums: Fixture --> Speaker {}

node Fixture(Entity) {
    has effect: str = "",
        visual: Visual = Visual(),
        frames: list[int] = [],
        rate: float = 10.0,
        clock: float = 0.0,
        once: bool = False,
        activation: Signal | None = None,
        usage: str = "";
}

glob FIXTURE_USES: dict[str, str] = {"misc_blackhole": "remove", "misc_satellite_dish": "sweep"};

def load_fixture_uses(world: World, bsp: Bsp);

def fixture_signal(world: World, index: int) -> Signal | None;

walker FixtureTick {
    has dt: float;

    can begin with World entry;

    can animate with Fixture entry;
}
