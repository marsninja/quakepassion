impl slab(collision: CollisionMap) {
    collision.add_brush(
        [Vec3(x=1.0), Vec3(x=-1.0), Vec3(y=1.0), Vec3(y=-1.0), Vec3(z=1.0), Vec3(z=-1.0)],
        [8.0, 8.0, 32.0, 32.0, 96.0, 0.0],
        Vec3(x=-16.0, y=-16.0, z=-24.0),
        Vec3(x=16.0, y=16.0, z=32.0),
        Vec3(),
    );
    collision.models = [1];
}

impl mover_bsp(fields: dict[str, str]) -> Bsp {
    return Bsp(
        game="q3",
        models=[
            Model(head=0, first_face=0, face_count=0),
            Model(head=0, first_face=0, face_count=1, mins=Vec3(z=-128.0)),
        ],
        faces=[Face(vertices=[Vec3(x=-8.0, y=-32.0), Vec3(x=8.0, y=32.0, z=96.0)])],
        entities=[MapEntity(fields=fields)],
    );
}
