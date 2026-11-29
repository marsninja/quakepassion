def about(a: float, b: float, slack: float = 0.001) -> bool;

def near(a: Vec3, b: Vec3, slack: float = 0.001) -> bool;

test "the arms lie in the face, a repeat of the material long each way" {
    up = Vec3(z=1.0);
    plain = classic_mapping(up, 0.0, 0.0, 0.0, 1.0, 1.0);
    arms = lay_arms(up, plain, 64.0, 32.0);
    assert arms is not None and near(arms[0], Vec3(x=64.0)) and near(arms[1], Vec3(y=-32.0));
    fine = lay_arms(up, classic_mapping(up, 8.0, 4.0, 0.0, 0.5, 1.0), 64.0, 64.0);
    assert fine is not None and near(fine[0], Vec3(x=32.0)) and near(fine[1], Vec3(y=-64.0));
    east = Vec3(x=1.0);
    wall = lay_arms(east, classic_mapping(east, 0.0, 0.0, 0.0, 1.0, 1.0), 64.0, 64.0);
    assert wall is not None and near(wall[0], Vec3(y=64.0)) and near(wall[1], Vec3(z=-64.0));
    slope = Vec3(y=0.6, z=0.8);
    laid = classic_mapping(slope, 3.0, 5.0, 30.0, 1.5, 0.75);
    leaning = lay_arms(slope, laid, 128.0, 64.0);
    assert leaning is not None
        and about(leaning[0].dot(slope), 0.0)
        and about(leaning[1].dot(slope), 0.0);
    foot = Vec3(x=10.0, y=20.0, z=-15.0);
    place = mapping_place(laid, foot);
    along = mapping_place(laid, foot.add(leaning[0]));
    down = mapping_place(laid, foot.add(leaning[1]));
    assert about(along[0] - place[0], 128.0) and about(along[1] - place[1], 0.0);
    assert about(down[0] - place[0], 0.0) and about(down[1] - place[1], 64.0);
    assert lay_arms(up, Mapping(s_axis=Vec3(x=1.0), t_axis=Vec3(z=1.0)), 64.0, 64.0) is None;
    assert about(swept_between(Vec3(x=1.0), Vec3(y=2.0), up), 90.0)
        and about(swept_between(Vec3(x=1.0), Vec3(y=-2.0), up), -90.0);
    assert near(
        onto_plane(Plane3(normal=up, dist=16.0), Vec3(x=3.0, y=4.0, z=99.0)),
        Vec3(x=3.0, y=4.0, z=16.0),
    );
}

test "the dot slides the material, and an arm stretches and swings one way of it alone" {
    up = Vec3(z=1.0);
    floor = Plane3(normal=up, dist=0.0);
    plain = classic_mapping(up, 0.0, 0.0, 0.0, 1.0, 1.0);
    stand = Vec3(x=32.0, y=32.0);
    sizes = [64.0, 64.0];
    slid = lay_dragged(floor, plain, stand, sizes, 0, Vec3(x=48.0, y=32.0, z=7.0));
    assert slid is not None and near(slid.s_axis, plain.s_axis) and about(slid.s_scale, 1.0);
    was = mapping_place(plain, stand);
    now = mapping_place(slid, Vec3(x=48.0, y=32.0));
    assert about(was[0], now[0]) and about(was[1], now[1]);
    assert lay_dragged(floor, plain, stand, sizes, 0, stand) is None;
    coarse = lay_dragged(floor, plain, stand, sizes, 1, Vec3(x=160.0, y=32.0));
    assert coarse is not None;
    arms = lay_arms(up, coarse, 64.0, 64.0);
    assert arms is not None and near(arms[0], Vec3(x=128.0)) and near(arms[1], Vec3(y=-64.0));
    held = mapping_place(coarse, stand);
    assert about(held[0], was[0]) and about(held[1], was[1]);
    aslant = lay_dragged(floor, plain, stand, sizes, 1, Vec3(x=32.0 + 45.2548, y=32.0 + 45.2548));
    assert aslant is not None;
    arms = lay_arms(up, aslant, 64.0, 64.0);
    assert arms is not None
        and near(arms[0], Vec3(x=45.2548, y=45.2548), 0.01)
        and near(arms[1], Vec3(y=-64.0), 0.01);
    tall = lay_dragged(floor, plain, stand, sizes, 2, Vec3(x=32.0, y=0.0));
    assert tall is not None;
    arms = lay_arms(up, tall, 64.0, 64.0);
    assert arms is not None and near(arms[0], Vec3(x=64.0)) and near(arms[1], Vec3(y=-32.0));
    assert lay_dragged(floor, plain, stand, sizes, 1, Vec3(x=96.0, y=32.0)) is None;
    assert lay_dragged(floor, plain, stand, sizes, 1, stand) is None
        and lay_dragged(floor, plain, stand, sizes, 3, Vec3()) is None;
}

test "an arm can turn both ways together, in steps, or only stretch" {
    up = Vec3(z=1.0);
    floor = Plane3(normal=up, dist=0.0);
    plain = classic_mapping(up, 0.0, 0.0, 0.0, 1.0, 1.0);
    stand = Vec3();
    sizes = [64.0, 64.0];
    turned = lay_dragged(floor, plain, stand, sizes, 1, Vec3(y=200.0), "turn");
    assert turned is not None;
    arms = lay_arms(up, turned, 64.0, 64.0);
    assert arms is not None and near(arms[0], Vec3(y=64.0)) and near(arms[1], Vec3(x=64.0));
    stepped = lay_dragged(floor, plain, stand, sizes, 1, Vec3(x=76.6, y=64.3), "turn", 45.0);
    assert stepped is not None;
    arms = lay_arms(up, stepped, 64.0, 64.0);
    assert arms is not None
        and near(arms[0], Vec3(x=45.2548, y=45.2548), 0.01)
        and near(arms[1], Vec3(x=45.2548, y=-45.2548), 0.01);
    straight = lay_dragged(floor, plain, stand, sizes, 1, Vec3(x=128.0, y=6.0), "", 15.0);
    assert straight is not None;
    arms = lay_arms(up, straight, 64.0, 64.0);
    assert arms is not None
        and about(arms[0].y, 0.0)
        and about(arms[0].x, 128.14, 0.01)
        and near(arms[1], Vec3(y=-64.0));
    sized = lay_dragged(floor, plain, stand, sizes, 1, Vec3(x=96.0, y=50.0), "size");
    assert sized is not None;
    arms = lay_arms(up, sized, 64.0, 64.0);
    assert arms is not None and near(arms[0], Vec3(x=96.0)) and near(arms[1], Vec3(y=-64.0));
    slope = Plane3(normal=Vec3(y=0.6, z=0.8), dist=0.0);
    laid = classic_mapping(slope.normal, 0.0, 0.0, 0.0, 1.0, 1.0);
    before = lay_arms(slope.normal, laid, 64.0, 64.0);
    assert before is not None;
    twice = lay_dragged(
        slope, laid, Vec3(), sizes, 1, before[0].scale(2.0).add(slope.normal.scale(30.0))
    );
    assert twice is not None;
    after = lay_arms(slope.normal, twice, 64.0, 64.0);
    assert after is not None and near(after[0], before[0].scale(2.0)) and near(after[1], before[1]);
}
