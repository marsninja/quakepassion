impl secret_fixture(
    flags: int = 0, named: bool = False, game: str = "q1", hold: str = "5"
) -> DoorFixture {
    f = DoorFixture();
    f.setup(
        game,
        {
            "classname": "func_door_secret",
            "angle": "0",
            "wait": hold,
            "spawnflags": str(flags),
            "targetname": "remote" if named else "",
        },
    );
    load_secret_doors(f.world, f.bsp, f.collision);
    connect_targets(f.world, f.bsp);
    return f;
}
