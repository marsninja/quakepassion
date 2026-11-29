def make_area(name: str, x0: float, x1: float) -> Area;

def door_rect(x: float) -> AABB;

test "vec3 math behaves" {
    v = Vec3(x=3.0, y=4.0, z=0.0);
    assert v.length() == 5.0;
    assert v.normalized().length() > 0.999;
    assert v.dot(Vec3(x=1.0)) == 3.0;
    c = Vec3(x=1.0).cross(Vec3(y=1.0));
    assert c.z == 1.0;
    assert Vec3(x=1.0).lerp(Vec3(x=3.0), 0.5).x == 2.0;
}

test "forward vector is z-up quake style" {
    f = forward_from(0.0, 0.0);
    assert abs(f.x - 1.0) < 0.0001;
    up = forward_from(0.0, 1.5707963);
    assert abs(up.z - 1.0) < 0.0001;
}

test "aabb containment" {
    bb = AABB(mins=Vec3(), maxs=Vec3(x=10.0, y=10.0, z=10.0));
    assert bb.contains(Vec3(x=5.0, y=5.0, z=5.0));
    assert not bb.contains(Vec3(x=11.0, y=5.0, z=5.0));
    assert bb.center().x == 5.0;
    assert bb.size().y == 10.0;
}

test "clock accumulates fixed ticks" {
    c = Clock(tick_rate=0.05);
    assert c.advance(0.12) == 2;
    assert abs(c.accumulator - 0.02) < 0.000001;
    assert c.advance(0.04) == 1;
    c2 = Clock(tick_rate=0.05, max_ticks_per_frame=5);
    assert c2.advance(10.0) == 5;
    assert c2.accumulator == 0.0;
}

test "vis flood crosses facing portals only" {
    w = World();
    a = make_area("a", 0.0, 256.0);
    b = make_area("b", 256.0, 512.0);
    c = make_area("c", 512.0, 768.0);
    w ++> a;
    w ++> b;
    w ++> c;
    a <+:Portal(rect=door_rect(256.0)):+> b;
    b <+:Portal(rect=door_rect(512.0)):+> c;

    eye = Vec3(x=64.0, y=128.0, z=56.0);
    toward = a spawn VisPass(eye=eye, facing=Vec3(x=1.0));
    assert len(toward.visible) == 3;
    away = a spawn VisPass(eye=eye, facing=Vec3(x=-1.0));
    assert len(away.visible) == 1;
    assert away.visible[0] is a;
    mid_eye = Vec3(x=300.0, y=128.0, z=56.0);
    back = b spawn VisPass(eye=mid_eye, facing=Vec3(x=-1.0));
    assert len(back.visible) == 2;
}

test "portal right next to the eye is always visible" {
    rect = door_rect(256.0);
    eye_in_door = Vec3(x=256.0, y=128.0, z=48.0);
    assert portal_visible(eye_in_door, Vec3(x=-1.0), rect);
}

test "area containment lookup finds the right room" {
    w = World();
    a = make_area("a", 0.0, 256.0);
    b = make_area("b", 256.0, 512.0);
    w ++> a;
    w ++> b;
    found = area_containing(w, Vec3(x=300.0, y=10.0, z=10.0));
    assert found is b;
    assert area_containing(w, Vec3(x=9999.0, y=0.0, z=0.0)) is None;
}

test "in edge rewires as the player moves" {
    w = World();
    a = make_area("a", 0.0, 256.0);
    b = make_area("b", 256.0, 512.0);
    w ++> a;
    w ++> b;
    p = Player(pos=Vec3(x=64.0, y=128.0, z=56.0));
    p +>:In:+> a;
    assert area_of(p) is a;

    move_to_area(p, b);
    assert area_of(p) is b;
    assert len([edge p ->:In:->]) == 1;
}

test "think pass reaches every entity in the world" {
    w = World();
    a = make_area("a", 0.0, 256.0);
    b = make_area("b", 256.0, 512.0);
    w ++> a;
    w ++> b;
    p = Player();
    e1 = Entity();
    e2 = Entity();
    move_to_area(p, a);
    move_to_area(e1, a);
    move_to_area(e2, b);

    tp = w spawn ThinkPass(dt=0.05);
    assert tp.entities_visited == 3;
    move_to_area(e2, a);
    assert b.occupants == 0 and a.occupants == 3;
    tp = w spawn ThinkPass(dt=0.05);
    assert tp.entities_visited == 3;
}
