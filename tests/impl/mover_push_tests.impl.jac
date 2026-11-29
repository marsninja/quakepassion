impl lift_fixture(game: str) -> DoorFixture {
    fixture = DoorFixture();
    fixture.setup(game, {"classname": "func_plat", "height": "64", "speed": "64"});
    return fixture;
}

impl lift(fixture: DoorFixture, dt: float) {
    fixture.world spawn DoorTick(
        bsp=fixture.bsp, collision=fixture.collision, player_origin=Vec3(x=1000.0), dt=dt
    );
}

impl item(pos: Vec3) -> Pickup {
    return Pickup(rule=PickupRule(kind="shells", amount=20, capacity=100, model=""), pos=pos);
}

impl floor_map(top: float) -> CollisionMap {
    collision = CollisionMap();
    collision.add_brush(
        [Vec3(x=1.0), Vec3(x=-1.0), Vec3(y=1.0), Vec3(y=-1.0), Vec3(z=1.0), Vec3(z=-1.0)],
        [1000.0, 1000.0, 1000.0, 1000.0, top, 64.0 - top],
        Vec3(x=-16.0, y=-16.0, z=-24.0),
        Vec3(x=16.0, y=16.0, z=32.0),
        Vec3(),
    );
    collision.models = [0];
    collision.reindex();
    return collision;
}

impl turret_map -> CollisionMap {
    collision = CollisionMap();
    collision.add_brush(
        [Vec3(x=1.0), Vec3(x=-1.0), Vec3(y=1.0), Vec3(y=-1.0), Vec3(z=1.0), Vec3(z=-1.0)],
        [80.0, 0.0, 8.0, 8.0, 8.0, 8.0],
        Vec3(x=-16.0, y=-16.0, z=-24.0),
        Vec3(x=16.0, y=16.0, z=32.0),
        Vec3(z=100.0),
    );
    collision.models = [1];
    collision.allow_rotation(0);
    collision.reindex();
    return collision;
}
