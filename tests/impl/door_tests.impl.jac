impl opens_from(game: str, origin: Vec3, fields: dict[str, str] = {}) -> bool {
    fixture = DoorFixture();
    fixture.setup(game, fields);
    door = [fixture.world ->:HasDoor:->][?:Door][0];
    fixture.tick(origin);
    return door.state == "opening";
}
