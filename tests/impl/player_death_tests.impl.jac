impl mortal(game: str, origin: Vec3 = Vec3(z=24.0)) -> Player {
    player = Player(pos=origin.add(Vec3(z=movement_profile(game).stand_eye_height)));
    prepare_death(player, game);
    return player;
}

impl death_floor(game: str) -> CollisionMap {
    collision = CollisionMap(eye_height=movement_profile(game).stand_eye_height);
    collision.add_box(
        Vec3(x=-1000.0, y=-1000.0, z=-64.0),
        Vec3(x=1000.0, y=1000.0, z=0.0),
        Vec3(),
        Vec3(x=-16.0, y=-16.0, z=-24.0),
        Vec3(x=16.0, y=16.0, z=32.0),
    );
    collision.reindex();
    return collision;
}

impl unit_box -> CollisionMap {
    volume = CollisionMap();
    volume.add_box(Vec3(x=-8.0, y=-8.0, z=-8.0), Vec3(x=8.0, y=8.0, z=8.0), Vec3(), Vec3(), Vec3());
    volume.reindex();
    return volume;
}

impl lie(player: Player, collision: CollisionMap, game: str, seconds: float, weapon: str = "") {
    for tick in range(int(seconds / TICK + 0.5)) {
        player spawn LieDead(
            collision=collision, profile=movement_profile(game), dt=TICK, weapon=weapon
        );
    }
}

impl gib_room(world: World) -> Area {
    area = Area(
        name="room",
        bounds=AABB(
            mins=Vec3(x=-1000.0, y=-1000.0, z=-1000.0), maxs=Vec3(x=1000.0, y=1000.0, z=1000.0)
        ),
    );
    world ++> area;
    return area;
}

impl gibbable(game: str, area: Area) -> Player {
    player = mortal(game);
    move_to_area(player, area);
    rule = mortality_of(player).rule.gibs;
    assert rule is not None;
    if rule.head {
        player +>:GibsInto:count=1, head=True:+> ModelResource(
            name="head", model=AnimatedModel(), skins=[]
        );
    }
    player +>:GibsInto:count=len(rule.pieces):+> ModelResource(
        name="piece", model=AnimatedModel(), skins=[]
    );
    return player;
}

impl q2_monster(kind: str, origin: Vec3) -> Opponent {
    rule = enemy_rule("q2", kind);
    assert rule is not None;
    return Opponent(
        rule=rule,
        kind=kind,
        game="q2",
        health=rule.health,
        max_health=rule.health,
        pos=origin.add(Vec3(z=22.0)),
        yaw=math.atan2(-origin.y, -origin.x),
        attack_wait=1000.0,
    );
}
