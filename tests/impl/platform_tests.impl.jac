impl platform_fixture(game: str = "q2", named: bool = False) -> DoorFixture {
    fixture = DoorFixture();
    fixture.setup(
        game,
        {
            "classname": "func_plat",
            "height": "64",
            "speed": "64",
            "targetname": "lift" if named else "",
        },
    );
    return fixture;
}

impl ride(fixture: DoorFixture, player: Player, dt: float) {
    fixture.world spawn DoorTick(
        bsp=fixture.bsp,
        collision=fixture.collision,
        player_origin=player.pos.sub(Vec3(z=fixture.collision.eye_height)),
        player=player,
        dt=dt,
    );
}
