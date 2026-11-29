obj PlainLens(FlareLens) {
    has eye: Vec3 = Vec3(),
        scene: float = 100000.0;

    def place(point: Vec3) -> FlarePlace;

    def scene_depth(spot: FlarePlace) -> float;
}

def lamp_world -> World;
def watch(
    world: World,
    frame: int,
    now: float,
    shown: dict[int, bool],
    eye: Vec3 = Vec3(),
    scene: float = 100000.0,
    portal: bool = False,
) -> WatchFlares;

test "flares are off by default and sized as the original sizes them" {
    cvars = FlareCvars();
    assert not cvars.flares.on() and cvars.size.number == 40.0 and cvars.fade.number == 7.0;
    assert abs(flare_reach(200.0, 40.0, 1.0) - (40.0 / 640.0 + 8.0 / 200.0) * 400.0) < 0.0001;
    near = flare_reach(100.0, 40.0, 1.0) / 100.0;
    far = flare_reach(1000.0, 40.0, 1.0) / 1000.0;
    assert near > far and abs(far - 2.0 * (40.0 / 640.0 + 8.0 / 1000.0)) < 0.0001;
}

test "a flare in view fades in over a seventh of a second and is dimmed as it turns away" {
    world = lamp_world();
    flares = [world ->:HasFlare:->][?:LightFlare];
    assert len(flares) == 1 and flares[0].face == 7 and flares[0].fog == 3;
    first = watch(world, 1, 10.0, {7: True});
    assert len(first.lit) == 1 and abs(first.lit[0].main.intensity - 0.007) < 0.0001;
    assert first.lit[0].main.spot.depth == 200.0 and first.lit[0].main.visible;
    assert first.adds == 1 and first.tests == 1;
    half = watch(world, 2, 10.0 + 1.0 / 14.0, {7: True});
    assert abs(half.lit[0].main.intensity - (0.5 + 0.007)) < 0.0001;
    full = watch(world, 3, 10.5, {7: True});
    assert full.lit[0].main.intensity == 1.0;
    assert full.lit[0].main.shade.sub(Vec3(x=1.0, y=0.5, z=0.25)).length() < 0.0001;
    side = watch(world, 4, 10.6, {7: True}, Vec3(x=120.0, y=-60.0));
    assert abs(side.lit[0].main.shade.x - 0.8) < 0.0001
        and abs(side.lit[0].main.spot.depth - 80.0) < 0.0001;
    assert flares[0].shade_from(Vec3(x=400.0)).length() == 0.0;
}

test "the depth buffer hides a flare, whatever stands in front of it" {
    world = lamp_world();
    watch(world, 1, 1.0, {7: True});
    assert watch(world, 2, 2.0, {7: True}).lit[0].main.intensity == 1.0;
    assert FLARE_DEPTH_SLACK == 24.0;
    grazed = watch(world, 3, 2.1, {7: True}, scene=177.0);
    assert grazed.lit[0].main.visible and grazed.lit[0].main.intensity == 1.0;
    hidden = watch(world, 4, 2.2, {7: True}, scene=150.0);
    flare = hidden.lit[0];
    assert not flare.main.visible and abs(flare.main.intensity - (1.0 - 0.007)) < 0.0001;
    assert abs(
        watch(world, 5, 2.2 + 1.0 / 14.0, {7: True}, scene=150.0).lit[0].main.intensity
            - (0.5 - 0.007),
    )
        < 0.0001;
    gone = watch(world, 6, 3.0, {7: True}, scene=150.0);
    assert not gone.lit and flare.main.intensity == 0.0 and gone.tests == 1;
    back = watch(world, 7, 3.1, {7: True});
    assert back.lit[0].main.visible and abs(back.lit[0].main.intensity - 0.007) < 0.0001;
}

test "a flare that leaves the view is tested one frame more, then thrown out" {
    world = lamp_world();
    watch(world, 1, 1.0, {7: True});
    assert watch(world, 2, 2.0, {7: True}).lit[0].main.intensity == 1.0;
    flare = [world ->:HasFlare:->][?:LightFlare][0];
    kept = watch(world, 3, 2.1, {});
    assert kept.adds == 0 and kept.tests == 1 and len(kept.lit) == 1 and flare.main.added == 2;
    dropped = watch(world, 4, 2.2, {});
    assert not dropped.lit and dropped.tests == 0 and flare.main.intensity == 0.0;
    again = watch(world, 5, 2.3, {7: True});
    assert abs(again.lit[0].main.intensity - 0.007) < 0.0001;
    assert watch(world, 6, 2.4, {7: True}, Vec3(y=300.0)).adds == 0;
    assert watch(world, 7, 2.5, {7: True}, Vec3(x=400.0)).adds == 0;
    assert not watch(world, 8, 2.6, {7: True}, Vec3(x=400.0)).lit;
}

test "the view through a portal keeps its own sight of a flare" {
    world = lamp_world();
    flare = [world ->:HasFlare:->][?:LightFlare][0];
    watch(world, 1, 1.0, {7: True});
    watch(world, 2, 2.0, {7: True});
    assert flare.main.intensity == 1.0 and flare.portal.intensity == 0.0;
    mirrored = watch(world, 1, 2.0, {7: True}, Vec3(x=100.0), portal=True);
    assert mirrored.lit[0] is flare and abs(flare.portal.intensity - 0.007) < 0.0001;
    assert flare.portal.spot.depth == 100.0
        and flare.main.spot.depth == 200.0
        and flare.main.intensity == 1.0;
    watch(world, 3, 3.0, {7: True}, scene=10.0);
    watch(world, 2, 3.0, {7: True}, Vec3(x=100.0), portal=True);
    assert not flare.main.visible and flare.portal.visible and flare.portal.intensity == 1.0;
}

test "a sight fades out when hidden and comes back when it is seen again" {
    sight = FlareSight();
    spot = FlarePlace(on_screen=True, depth=100.0);
    sight.add(1, 5.0, Vec3(x=1.0), spot);
    sight.settle(True, 5.0, 7.0);
    sight.add(2, 6.0, Vec3(x=1.0), spot);
    sight.settle(True, 6.0, 7.0);
    assert sight.intensity == 1.0 and sight.visible;
    sight.add(3, 6.1, Vec3(x=1.0), spot);
    sight.settle(False, 6.1, 7.0);
    assert not sight.visible and abs(sight.intensity - (1.0 - 0.007)) < 0.0001;
    sight.add(4, 7.0, Vec3(x=1.0), spot);
    sight.settle(False, 7.0, 7.0);
    assert sight.intensity == 0.0;
    sight.add(5, 7.1, Vec3(x=1.0), spot);
    sight.settle(True, 7.1, 7.0);
    assert sight.visible and abs(sight.intensity - 0.007) < 0.0001;
    sight.add(9, 9.0, Vec3(x=1.0), spot);
    assert not sight.visible and sight.fade_time == 7.0;
}

def perspective_lens(back: float) -> ViewLens;

test "the view's lens places a point as the clip transform does and reads depth back to distance" {
    lens = perspective_lens(100.0);
    spot = lens.place(Vec3(x=150.0, y=75.0, z=-200.0));
    assert spot.on_screen and abs(spot.depth - 300.0) < 0.001;
    assert abs(spot.x - 0.5) < 0.0001 and abs(spot.y - 0.25) < 0.0001;
    assert not lens.place(Vec3(x=301.0, z=-200.0)).on_screen;
    assert not lens.place(Vec3(y=-301.0, z=-200.0)).on_screen;
    assert not lens.place(Vec3(z=200.0)).on_screen;
    assert not lens.place(Vec3(z=97.0)).on_screen;
    p = lens.projection;
    ndc = (float(p.m10) * -300.0 + float(p.m14)) / 300.0;
    assert abs(lens.depth_from(spot, ndc * 0.5 + 0.5) - 300.0) < 0.01;
    assert lens.depth_from(spot, 1.0) > 4000.0;
    slanted = perspective_lens(100.0);
    slanted.projection.m2 = f32(0.2);
    slanted.projection.m6 = f32(-0.1);
    q = slanted.projection;
    eye_x = spot.x * 300.0;
    eye_y = spot.y * 300.0;
    clip_z = float(q.m2) * eye_x + float(q.m6) * eye_y + float(q.m10) * -300.0 + float(q.m14);
    assert abs(slanted.depth_from(spot, clip_z / 300.0 * 0.5 + 0.5) - 300.0) < 0.01;
}

test "a flare in a fog volume is dimmed by the fog between it and the eye" {
    level = Level();
    level.bsp = Bsp(game="q3");
    level.bsp.fogs = [FogVolume(depth=256.0)];
    eye = Vec3();
    ahead = Vec3(x=1.0);
    assert flare_fog(level, -1, Vec3(x=128.0), eye, ahead) == 1.0;
    assert flare_fog(level, 5, Vec3(x=128.0), eye, ahead) == 1.0;
    near = flare_fog(level, 0, Vec3(x=32.0), eye, ahead);
    middle = flare_fog(level, 0, Vec3(x=128.0), eye, ahead);
    assert 0.0 < middle and middle < near and near < 1.0;
    assert flare_fog(level, 0, Vec3(x=300.0), eye, ahead) == 0.0;
}
