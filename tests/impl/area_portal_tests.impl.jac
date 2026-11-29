impl row_of_areas -> Bsp {
    bsp = Bsp(game="q2");
    bsp.areas = [
        [],
        [AreaLink(portal=1, area=2)],
        [AreaLink(portal=1, area=1), AreaLink(portal=2, area=3)],
        [AreaLink(portal=2, area=2)],
    ];
    return bsp;
}

impl test_door(entity: int) -> Door {
    return Door(
        model=1,
        trigger=AABB(mins=Vec3(), maxs=Vec3()),
        travel=Vec3(z=64.0),
        speed=100.0,
        hold_time=3.0,
        entity=entity,
    );
}

impl two_area_level(world: World) -> Level {
    areas: list[BspArea] = [];
    leaves: list[Leaf] = [];
    for index in range(3) {
        area = BspArea(
            name=str(index), index=index, faces=[10 + index], bounds=AABB(mins=Vec3(), maxs=Vec3())
        );
        world ++> area;
        areas.append(area);
        leaves.append(
            Leaf(
                contents=0,
                vis_offset=-1,
                cluster=index,
                area=0 if index == 0 else 1,
                mins=Vec3(),
                maxs=Vec3(),
            ),
        );
    }
    wall = Split(normal=Vec3(x=1.0), distance=0.0);
    inner = Split(normal=Vec3(y=1.0), distance=0.0);
    wall +>:Front:+> areas[0];
    wall +>:Back:+> inner;
    inner +>:Front:+> areas[1];
    inner +>:Back:+> areas[2];
    bsp = Bsp(
        game="q3",
        clusters=3,
        cluster_bytes=1,
        visibility=bytes([3, 0, 0, 0, 1, 0, 0, 0, 7, 7, 7]),
        leaves=leaves,
        models=[
            Model(head=0, first_face=0, face_count=3),
            Model(
                head=0,
                first_face=3,
                face_count=0,
                mins=Vec3(x=-8.0, y=16.0, z=0.0),
                maxs=Vec3(x=8.0, y=80.0, z=96.0),
            ),
        ],
        entities=[MapEntity(fields={"classname": "func_door", "model": "*1"})],
    );
    return Level(active=True, bsp=bsp, areas=areas, splits=[wall, inner]);
}
