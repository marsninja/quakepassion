impl q1_rule(kind: str) -> OpponentRule {
    rule = enemy_rule("q1", kind);
    assert rule is not None;
    return rule;
}

impl knight_floor -> CollisionMap {
    collision = CollisionMap();
    collision.add_box(
        Vec3(x=-2000.0, y=-2000.0, z=-64.0), Vec3(x=2000.0, y=2000.0, z=0.0), Vec3(), Vec3(), Vec3()
    );
    collision.reindex();
    return collision;
}
