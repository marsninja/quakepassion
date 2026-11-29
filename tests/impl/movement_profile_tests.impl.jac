impl mp_mins -> Vec3 {
    return Vec3(x=-16.0, y=-16.0, z=-24.0);
}

impl mp_maxs -> Vec3 {
    return Vec3(x=16.0, y=16.0, z=32.0);
}

impl mp_floor(reach: float = 4000.0) -> CollisionMap {
    collision = CollisionMap();
    collision.add_box(
        Vec3(x=-4000.0, y=-4000.0, z=-64.0),
        Vec3(x=reach, y=4000.0, z=0.0),
        Vec3(),
        mp_mins(),
        mp_maxs(),
    );
    collision.reindex();
    return collision;
}

impl mp_standing(x: float = 0.0, velocity: Vec3 = Vec3()) -> Player {
    return Player(pos=Vec3(x=x, z=24.03125 + 22.0), velocity=velocity, grounded=True);
}

impl mp_ladder(top: float) -> CollisionMap {
    collision = mp_floor();
    collision.add_box(
        Vec3(x=32.0, y=-4000.0, z=-64.0),
        Vec3(x=4000.0, y=4000.0, z=top),
        Vec3(),
        mp_mins(),
        mp_maxs(),
    );
    collision.hulls[-1].climbable = True;
    collision.reindex();
    return collision;
}

impl mp_brush_map(game: str, contents: int) -> Bsp {
    bsp = Bsp(game=game, models=[Model(head=-1, first_face=0, face_count=0, brushes=[0])]);
    for n in [Vec3(x=1.0), Vec3(x=-1.0), Vec3(y=1.0), Vec3(y=-1.0), Vec3(z=1.0), Vec3(z=-1.0)] {
        bsp.planes.append(Plane(normal=n, distance=10.0));
    }
    bsp.brushes = [Brush(planes=[0, 1, 2, 3, 4, 5], contents=contents)];
    return bsp;
}
