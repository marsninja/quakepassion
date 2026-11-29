impl wall_map -> CollisionMap {
    collision = CollisionMap();
    collision.add_box(
        Vec3(x=100.0, y=-200.0, z=-200.0), Vec3(x=120.0, y=200.0, z=200.0), Vec3(), Vec3(), Vec3()
    );
    return collision;
}

impl mark_world(nomarks: bool = False) -> World {
    wall = Face(
        planar=True,
        normal=Vec3(x=-1.0),
        plane_dist=-100.0,
        texture=0,
        vertices=[
            Vec3(x=100.0, y=-200.0),
            Vec3(x=100.0, y=200.0),
            Vec3(x=100.0, y=200.0, z=200.0),
            Vec3(x=100.0, y=-200.0, z=200.0),
        ],
        indices=[0, 1, 2, 0, 2, 3],
    );
    floor = Face(
        planar=True,
        normal=Vec3(z=1.0),
        plane_dist=0.0,
        texture=1,
        vertices=[
            Vec3(x=-200.0, y=-200.0),
            Vec3(x=100.0, y=-200.0),
            Vec3(x=100.0, y=200.0),
            Vec3(x=-200.0, y=200.0),
        ],
        indices=[0, 1, 2, 0, 2, 3],
    );
    box = AABB(mins=Vec3(), maxs=Vec3());
    split = Split(normal=Vec3(z=1.0), distance=-1000.0);
    split +>:Front:+> BspArea(name="room", bounds=box, faces=[0, 1]);
    split +>:Back:+> BspArea(name="below", bounds=box);
    world = World();
    world +>:HasMarkSurfaces:+> BspMarkSurfaces(
        head=split,
        faces=[wall, floor],
        textures=[Texture(name="wall", flags=32 if nomarks else 0), Texture(name="floor")],
    );
    return world;
}
