impl nav_box(collision: CollisionMap, lo: Vec3, hi: Vec3) {
    collision.add_box(lo, hi, Vec3(), Vec3(), Vec3());
}

impl nav_floor -> CollisionMap {
    collision = CollisionMap();
    nav_box(collision, Vec3(x=-500.0, y=-500.0, z=-40.0), Vec3(x=500.0, y=500.0));
    return collision;
}
