impl box_volume -> CollisionMap {
    volume = CollisionMap();
    volume.add_box(
        Vec3(x=-32.0, y=-32.0, z=-32.0), Vec3(x=32.0, y=32.0, z=32.0), Vec3(), Vec3(), Vec3()
    );
    volume.reindex();
    return volume;
}
