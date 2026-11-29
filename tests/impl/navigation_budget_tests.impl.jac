impl budget_floor -> CollisionMap {
    collision = CollisionMap();
    collision.add_box(
        Vec3(x=-500.0, y=-500.0, z=-40.0), Vec3(x=500.0, y=500.0), Vec3(), Vec3(), Vec3()
    );
    return collision;
}
