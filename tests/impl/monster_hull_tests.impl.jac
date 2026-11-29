impl gap_room -> CollisionMap {
    collision = CollisionMap();
    player_min = Vec3(x=-16.0, y=-16.0, z=-24.0);
    player_max = Vec3(x=16.0, y=16.0, z=32.0);
    collision.add_box(
        Vec3(x=-1000.0, y=-1000.0, z=-64.0),
        Vec3(x=1000.0, y=1000.0, z=0.0),
        Vec3(),
        player_min,
        player_max,
    );
    collision.add_box(
        Vec3(x=-1000.0, y=-16.0, z=0.0),
        Vec3(x=-40.0, y=16.0, z=400.0),
        Vec3(),
        player_min,
        player_max,
    );
    collision.add_box(
        Vec3(x=40.0, y=-16.0, z=0.0),
        Vec3(x=1000.0, y=16.0, z=400.0),
        Vec3(),
        player_min,
        player_max,
    );
    collision.models = [0, 0, 0];
    collision.reindex();
    return collision;
}

impl supertank -> Opponent {
    return Opponent(own_hull=True, rule=OpponentRule(width=64.0, hull_bottom=0.0, hull_top=112.0));
}
