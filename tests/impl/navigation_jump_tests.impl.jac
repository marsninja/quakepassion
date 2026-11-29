impl jump_gap -> CollisionMap {
    collision = CollisionMap();
    collision.add_box(
        Vec3(x=-100.0, y=-100.0, z=-40.0), Vec3(x=20.0, y=100.0), Vec3(), Vec3(), Vec3()
    );
    collision.add_box(
        Vec3(x=60.0, y=-100.0, z=-40.0), Vec3(x=200.0, y=100.0), Vec3(), Vec3(), Vec3()
    );
    return collision;
}
