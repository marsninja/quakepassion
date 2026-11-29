impl row_level(world: World, game: str, visibility: bytes, areas: list[int]) -> Level {
    nodes: list[BspArea] = [];
    leaves: list[Leaf] = [];
    for index in range(3) {
        leaf_node = BspArea(
            name=str(index), index=index, faces=[10 + index], bounds=AABB(mins=Vec3(), maxs=Vec3())
        );
        world ++> leaf_node;
        nodes.append(leaf_node);
        leaves.append(
            Leaf(
                contents=0,
                vis_offset=-1,
                cluster=index,
                area=areas[index],
                mins=Vec3(),
                maxs=Vec3(),
            ),
        );
    }
    near = Split(normal=Vec3(x=1.0), distance=0.0);
    far = Split(normal=Vec3(x=1.0), distance=-64.0);
    near +>:Front:+> nodes[0];
    near +>:Back:+> far;
    far +>:Front:+> nodes[1];
    far +>:Back:+> nodes[2];
    bsp = Bsp(
        game=game,
        clusters=3,
        cluster_bytes=1,
        visibility=visibility,
        leaves=leaves,
        models=[Model(head=0, first_face=0, face_count=3)],
    );
    return Level(active=True, bsp=bsp, areas=nodes, splits=[near, far]);
}

impl q2_vis(pvs: list[int], phs: list[int]) -> bytes {
    data = struct.pack("<i", 3);
    for cluster in range(3) {
        data += struct.pack("<ii", 28 + cluster, 31 + cluster);
    }
    return data + bytes(pvs) + bytes(phs);
}

impl reach(world: World, level: Level, eye: Vec3) -> SoundReach {
    rule = hearing_rule(level.bsp.game);
    assert rule is not None;
    return world spawn SoundReach(level=level, rule=rule, origin=eye.sub(Vec3(z=22.0)), eye=eye);
}

impl speaker_at(world: World, x: float, looping: bool = False) -> Speaker {
    speaker = Speaker(path="sound/test.wav", origin=Vec3(x=x), looping=looping, playing=looping);
    world +>:HasSpeaker:+> speaker;
    return speaker;
}
