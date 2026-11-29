impl floor_map -> CollisionMap {
    collision = CollisionMap();
    collision.add_box(
        Vec3(x=-256.0, y=-256.0, z=-16.0),
        Vec3(x=256.0, y=256.0, z=0.0),
        Vec3(),
        Vec3(x=-16.0, y=-16.0, z=-24.0),
        Vec3(x=16.0, y=16.0, z=32.0),
    );
    collision.add_box(
        Vec3(x=3000.0, y=3000.0, z=0.0),
        Vec3(x=3064.0, y=3064.0, z=64.0),
        Vec3(),
        Vec3(x=-16.0, y=-16.0, z=-24.0),
        Vec3(x=16.0, y=16.0, z=32.0),
    );
    collision.models = [0, 2];
    collision.reindex();
    return collision;
}

impl run_ticks(
    world: World, player: Player, collision: CollisionMap, state: CombatState, count: int
) {
    for i in range(count) {
        world spawn CombatTick(player=player, collision=collision, state=state, dt=1.0 / 120.0);
    }
}
