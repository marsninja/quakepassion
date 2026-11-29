impl corridor(game: str) -> CollisionMap {
    map = CollisionMap(eye_height=26.0 if game == "q3" else 22.0);
    mins = Vec3(x=-16.0, y=-16.0, z=-24.0);
    maxs = Vec3(x=16.0, y=16.0, z=32.0);
    map.add_box(Vec3(x=-500.0, y=-100.0, z=-10.0), Vec3(x=500.0, y=100.0), Vec3(), mins, maxs);
    map.add_box(Vec3(x=0.0, y=-100.0, z=45.0), Vec3(x=100.0, y=100.0, z=100.0), Vec3(), mins, maxs);
    map.reindex();
    return map;
}
