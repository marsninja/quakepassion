impl box(
    cx: float, cy: float, cz: float, sx: float, sy: float, sz: float, color: list[int]
) -> Surface {
    return Surface(center=Vec3(x=cx, y=cy, z=cz), size=Vec3(x=sx, y=sy, z=sz), color=color);
}

impl build_arena(world: World) -> Player {
    warm = [148, 138, 122];
    brown = [112, 86, 58];
    dark = [104, 96, 88];
    rust = [126, 60, 38];
    ember = [198, 100, 34];

    a = Area(
        name="ante",
        bounds=AABB(mins=Vec3(x=0.0, y=0.0, z=0.0), maxs=Vec3(x=256.0, y=256.0, z=128.0)),
        surfaces=[
            box(128, 128, -4, 272, 272, 8, brown),
            box(128, 128, 132, 272, 272, 8, warm),
            box(-4, 128, 64, 8, 272, 128, warm),
            box(128, -4, 64, 272, 8, 128, warm),
            box(128, 260, 64, 272, 8, 128, warm),
            box(254, 48, 64, 8, 96, 128, warm),
            box(254, 208, 64, 8, 96, 128, warm),
            box(254, 128, 112, 8, 64, 32, warm),
            box(180, 200, 16, 32, 32, 32, ember),
        ],
    );

    b = Area(
        name="hall",
        bounds=AABB(mins=Vec3(x=256.0, y=0.0, z=0.0), maxs=Vec3(x=512.0, y=256.0, z=128.0)),
        surfaces=[
            box(384, 128, -4, 272, 272, 8, rust),
            box(384, 128, 132, 272, 272, 8, dark),
            box(516, 128, 64, 8, 272, 128, dark),
            box(384, -4, 64, 272, 8, 128, dark),
            box(384, 260, 64, 272, 8, 128, dark),
            box(258, 48, 64, 8, 96, 128, dark),
            box(258, 208, 64, 8, 96, 128, dark),
            box(258, 128, 112, 8, 64, 32, dark),
            box(400, 80, 64, 24, 24, 128, ember),
            box(440, 192, 64, 24, 24, 128, ember),
        ],
    );

    world ++> a;
    world ++> b;
    a <+:Portal(
        rect=AABB(mins=Vec3(x=250.0, y=96.0, z=0.0), maxs=Vec3(x=262.0, y=160.0, z=96.0))
    ):+> b;

    player = Player(pos=Vec3(x=64.0, y=128.0, z=56.0), yaw=0.0, pitch=0.0);
    move_to_area(player, a);
    return player;
}
