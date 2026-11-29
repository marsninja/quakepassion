obj DoorFixture {
    has world: World = World(),
        bsp: Bsp = Bsp(),
        collision: CollisionMap = CollisionMap(),
        player: Player = Player();

    def setup(game: str = "q2", fields: dict[str, str] = {});
    def tick(origin: Vec3, dt: float = 0.05);
    def add_floor(top: float = 0.0);
    def add_ceiling(bottom: float);
}

def pair_fixture(game: str, locked: bool = False) -> DoorFixture;
