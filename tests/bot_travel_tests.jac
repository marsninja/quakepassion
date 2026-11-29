import math;
def strip_aas(count: int, links: list[tuple[int, int, int]], lava: list[int] = []) -> Aas;

test "travel tables keep to the travel flags: rocket jumps and lava only when allowed" {
    aas = strip_aas(
        4,
        [
            (1, 2, TRAVEL_WALK),
            (2, 1, TRAVEL_WALK),
            (2, 3, TRAVEL_WALK),
            (3, 2, TRAVEL_WALK),
            (1, 4, TRAVEL_ROCKETJUMP),
            (4, 3, TRAVEL_WALK),
        ],
        [3],
    );
    mesh = build_navmesh(World(), aas);
    assert mesh.locate(Vec3(x=64.0)) == 1 and mesh.locate(Vec3(x=250.0)) == 4;
    plain = mesh.times_to(4);
    assert plain[1] >= UNREACHED;
    jumping = mesh.times_to(4, TFL_DEFAULT | TFL_ROCKETJUMP);
    assert jumping[1] < UNREACHED;
    assert mesh.times_to(3)[2] >= UNREACHED;
    assert mesh.times_to(3, TFL_DEFAULT | TFL_LAVA)[2] < UNREACHED;
    route = plan_route(mesh, Vec3(x=64.0), Vec3(x=256.0), 32, TFL_DEFAULT | TFL_ROCKETJUMP);
    assert route.found
        and route.passages[0] is not None
        and route.passages[0].kind == TRAVEL_ROCKETJUMP;
    assert route.areas[0] == 4;
    assert area_travel_time(mesh, 1, Vec3(x=64.0), 4) == 0;
    assert area_travel_time(mesh, 1, Vec3(x=64.0), 4, TFL_DEFAULT | TFL_ROCKETJUMP) > 0;
    fresh = build_navmesh(World(), aas);
    fresh.times_to(2);
    assert fresh.times_for(2, TFL_DEFAULT | TFL_ROCKETJUMP) is not None and fresh.jobs;
}

test "a rocket jump walks to its start looking down, then jumps and fires" {
    fake = strip_aas(2, [(1, 2, TRAVEL_ROCKETJUMP)]);
    mesh = build_navmesh(World(), fake);
    mesh.times_to(2, TFL_DEFAULT | TFL_ROCKETJUMP);
    passage = plan_route(
        mesh, Vec3(x=64.0), Vec3(x=128.0), 32, TFL_DEFAULT | TFL_ROCKETJUMP
    ).passages[0];
    assert passage is not None;
    far = travel_weapon_jump(Vec3(x=0.0), passage, 0.0, 0.0, "rocketlauncher");
    assert far.view_set and far.pitch == 90.0 and far.weapon == "rocketlauncher";
    assert not far.jump and far.direction.x > 0.99 and far.speed == 400.0;
    there = travel_weapon_jump(passage.start, passage, 0.0, 0.0, "rocketlauncher");
    assert not there.jump;
    ready = travel_weapon_jump(passage.start, passage, 0.0, 89.0, "rocketlauncher");
    assert ready.jump and ready.attack and ready.speed == 800.0;
    steer = air_control(Vec3(x=80.0, z=100.0), Vec3(x=20.0, z=300.0), Vec3(x=128.0));
    assert steer is not None and steer.air_control and steer.direction.x > 0.0;
    bot = Opponent(arena=True, pos=passage.start.add(Vec3(z=26.0)), eye_height=26.0, grounded=True);
    route = BotRoute();
    route.add(passage.finish, 2, passage=passage);
    follow = bot spawn FollowRoute(
        mesh=mesh,
        collision=CollisionMap(),
        route=route,
        eye_height=26.0,
        clock=0.0,
        view_pitch=89.0,
    );
    assert follow.result.jump and follow.result.attack and route.jumped;
    late = bot spawn FollowRoute(
        mesh=mesh,
        collision=CollisionMap(),
        route=route,
        eye_height=26.0,
        clock=7.0,
        view_pitch=89.0,
    );
    assert not late.result.failure and not route.points;
}

test "bobbing platforms are waited for, boarded, ridden and left" {
    ends = bob_ends((2 << 16) | 9, (100 << 16) | (-300 & 65535));
    assert ends == (1, 100.0, -300.0);
    aas = strip_aas(2, [(1, 2, TRAVEL_FUNCBOB)]);
    mesh = build_navmesh(World(), aas);
    passage = [mesh.areas[1] ->:Exits:->][?:Passage][0];
    passage.model = 9;
    passage.axis = 2;
    passage.near = 0.0;
    passage.far = 200.0;
    passage.start = Vec3(x=64.0);
    passage.finish = Vec3(x=400.0, z=200.0);
    mesh.mover_bounds[9] = AABB(
        mins=Vec3(x=96.0, y=-32.0, z=-8.0), maxs=Vec3(x=160.0, y=32.0, z=8.0)
    );
    collision = CollisionMap();
    collision.add_box(
        Vec3(x=96.0, y=-32.0, z=-8.0), Vec3(x=160.0, y=32.0, z=8.0), Vec3(z=100.0), Vec3(), Vec3()
    );
    collision.models.append(9);
    collision.bounds[0] = AABB(
        mins=Vec3(x=96.0, y=-32.0, z=-8.0), maxs=Vec3(x=160.0, y=32.0, z=208.0)
    );
    collision.reindex();
    box = mover_box(mesh, collision, 9);
    assert box is not None and box.mins.z == 92.0;
    waiting = travel_funcbob(mesh, collision, Vec3(x=0.0), True, passage);
    assert waiting.waiting and waiting.direction.x > 0.99;
    collision.set_offset(0, Vec3());
    boarding = travel_funcbob(mesh, collision, Vec3(x=64.0, z=8.0), True, passage);
    assert not boarding.waiting and boarding.direction.x > 0.99;
    riding = travel_funcbob(mesh, collision, Vec3(x=128.0, z=8.25), True, passage);
    assert riding.speed == 0.0;
    collision.set_offset(0, Vec3(z=200.0));
    leaving = travel_funcbob(mesh, collision, Vec3(x=128.0, z=208.25), True, passage);
    assert leaving.direction.x > 0.99 and leaving.speed == 400.0;
}

test "a swimming bot swims straight for its waypoint and water jumps out" {
    aas = strip_aas(3, [(1, 2, TRAVEL_SWIM), (2, 3, TRAVEL_WATERJUMP)]);
    mesh = build_navmesh(World(), aas);
    mesh.times_to(3);
    route = plan_route(mesh, Vec3(x=64.0), Vec3(x=192.0), 32);
    assert route.found and len(route.points) == 3 and route.launches[1].z == 0.0;
    passage = route.passages[1];
    assert passage is not None and passage.kind == TRAVEL_WATERJUMP and route.areas[1] == 3;
    bot = Opponent(arena=True, pos=Vec3(x=64.0, z=-74.0), eye_height=26.0, water_depth=2);
    swim = BotRoute();
    swim.add(Vec3(x=124.0, z=-20.0), 2, passage=route.passages[0]);
    follow = bot spawn FollowRoute(
        mesh=mesh, collision=CollisionMap(), route=swim, eye_height=26.0, clock=0.0
    );
    heading = follow.result.direction;
    assert abs(heading.x - 0.6) < 0.001 and abs(heading.z - 0.8) < 0.001;
    assert follow.result.view_set and abs(follow.result.pitch + 53.13) < 0.01;
    bot.water_depth = 0;
    walk = bot spawn FollowRoute(
        mesh=mesh, collision=CollisionMap(), route=swim, eye_height=26.0, clock=0.0
    );
    assert walk.result.direction.z == 0.0
        and walk.result.direction.x > 0.99
        and not walk.result.view_set;
    far = travel_water_jump(Vec3(x=passage.finish.x - 100.0, z=passage.finish.z), passage);
    assert far.view_set and far.pitch < 0.0 and far.direction.x > 0.98;
    near = travel_water_jump(Vec3(x=passage.finish.x - 30.0, z=passage.finish.z), passage);
    assert near.direction.z > 0.7 and near.direction.x > 0.3;
    level = Vec3(x=passage.finish.x - 100.0, z=passage.finish.z);
    assert abs(travel_water_jump(level, passage).pitch + math.degrees(math.atan2(15.0, 100.0)))
        < 0.001;
    assert abs(travel_water_jump(level, passage, 1.0).pitch + math.degrees(math.atan2(55.0, 100.0)))
        < 0.001;
    assert abs(
        travel_water_jump(level, passage, -1.0).pitch - math.degrees(math.atan2(25.0, 100.0))
    )
        < 0.001;
    aside = travel_water_jump(level, passage, 0.0, Vec3(y=1.0));
    assert aside.direction.y > 0.99 and abs(aside.yaw) < 0.001;
    rising = finish_water_jump(level, passage, True, [0.0, 0.0, 0.0]);
    assert rising.view_set
        and rising.speed == 400.0
        and abs(rising.direction.z - 70.0 / math.sqrt(14900.0)) < 0.001;
    assert finish_water_jump(level, passage, False, [0.0, 0.0, 0.0]).speed == 0.0;
    bot.pos = Vec3(x=150.0, z=26.0);
    bot.water_depth = 2;
    jump = BotRoute();
    jump.add(passage.finish, 3, passage=passage);
    out = bot spawn FollowRoute(
        mesh=mesh, collision=CollisionMap(), route=jump, eye_height=26.0, clock=0.0
    );
    assert out.result.view_set and len(jump.points) == 1 and out.result.direction.x > 0.0;
}

test "a passage taken five times running is avoided for six seconds, and a timed-out leg is "
    "planned again" {
    aas = strip_aas(3, [(1, 3, TRAVEL_WALK), (1, 2, TRAVEL_WALK), (2, 3, TRAVEL_WALK)]);
    mesh = build_navmesh(World(), aas);
    mesh.times_to(3);
    exits = [mesh.areas[1] ->:Exits:->][?:Passage];
    direct = [passage for passage in exits if passage.target == 3][0];
    round_way = [passage for passage in exits if passage.target == 2][0];
    avoid = AvoidReach();
    for attempt in range(4) {
        avoid.add(direct, 1.0 + float(attempt) * 5.0);
        assert avoid.tries == attempt + 1 and not avoid.avoids(direct, 1.0 + float(attempt) * 5.0);
    }
    avoid.add(round_way, 17.0);
    assert avoid.passage is direct and avoid.tries == 4;
    avoid.add(direct, 21.0);
    assert avoid.tries == 5
        and avoid.avoids(direct, 21.0)
        and avoid.avoids(direct, 27.0)
        and not avoid.avoids(direct, 27.5);
    usual = plan_route(mesh, Vec3(x=64.0), Vec3(x=192.0));
    assert usual.found and usual.areas[0] == 3;
    detour = plan_route(mesh, Vec3(x=64.0), Vec3(x=192.0), avoid=avoid, now=22.0);
    assert detour.found and detour.areas[0] == 2;
    avoid.reset_last();
    assert avoid.tries == 4 and not avoid.avoids(direct, 22.0);
    avoid.add(direct, 30.0);
    assert avoid.tries == 1;
    avoid.reset();
    assert avoid.passage is None and avoid.tries == 0;
    bot = Opponent(
        arena=True, health=100, pos=Vec3(x=64.0, z=26.0), eye_height=26.0, grounded=True
    );
    route = plan_route(mesh, Vec3(x=64.0), Vec3(x=192.0));
    first = bot spawn FollowRoute(
        mesh=mesh, collision=CollisionMap(), route=route, eye_height=26.0, clock=40.0, avoid=avoid
    );
    assert avoid.passage is direct
        and avoid.tries == 1
        and route.noted
        and first.result.direction.x > 0.9;
    bot spawn FollowRoute(
        mesh=mesh, collision=CollisionMap(), route=route, eye_height=26.0, clock=41.0, avoid=avoid
    );
    assert avoid.tries == 1;
    late = bot spawn FollowRoute(
        mesh=mesh, collision=CollisionMap(), route=route, eye_height=26.0, clock=45.5, avoid=avoid
    );
    assert not late.result.failure
        and late.result.speed == 0.0
        and not route.points
        and not route.areas;
}

test "a bot slows into its goal and onto a teleporter" {
    assert goal_area_speed(300.0) == 400.0
        and goal_area_speed(50.0) == 200.0
        and goal_area_speed(2.0) == 0.0;
    aas = strip_aas(2, [(1, 2, TRAVEL_TELEPORT)]);
    mesh = build_navmesh(World(), aas);
    mesh.times_to(2);
    bot = Opponent(arena=True, health=100, pos=Vec3(x=0.0, z=26.0), eye_height=26.0, grounded=True);
    route = plan_route(mesh, Vec3(x=0.0), Vec3(x=128.0));
    far = bot spawn FollowRoute(
        mesh=mesh, collision=CollisionMap(), route=route, eye_height=26.0, clock=0.0
    );
    assert route.passages[0] is not None and far.result.speed == 400.0;
    bot.pos = Vec3(x=60.0, z=26.0);
    near = bot spawn FollowRoute(
        mesh=mesh, collision=CollisionMap(), route=route, eye_height=26.0, clock=0.0
    );
    assert near.result.speed == 200.0;
    last = BotRoute();
    last.add(Vec3(x=120.0), 0);
    bot.pos = Vec3(x=70.0, z=26.0);
    closing = bot spawn FollowRoute(
        mesh=mesh, collision=CollisionMap(), route=last, eye_height=26.0, clock=0.0
    );
    assert closing.result.speed == 200.0 and closing.result.direction.x > 0.99;
}

test "a route never turns straight back into the area it just left" {
    aas = strip_aas(
        4,
        [
            (1, 2, TRAVEL_WALK),
            (2, 1, TRAVEL_WALK),
            (2, 3, TRAVEL_WALK),
            (3, 4, TRAVEL_WALK),
            (1, 4, TRAVEL_WALK),
        ],
    );
    mesh = build_navmesh(World(), aas);
    times = mesh.times_to(4);
    exits = [mesh.areas[1] ->:Exits:->][?:Passage];
    short_cut = [passage for passage in exits if passage.target == 4][0];
    short_cut.time = 100000;
    back = [
        passage
        for passage in [mesh.areas[2] ->:Exits:->][?:Passage]
        if passage.target == 1
    ][0];
    onward = [
        passage
        for passage in [mesh.areas[2] ->:Exits:->][?:Passage]
        if passage.target == 3
    ][0];
    assert best_exit(mesh, 2, Vec3(x=128.0), times, TFL_DEFAULT) is back;
    assert best_exit(mesh, 2, Vec3(x=128.0), times, TFL_DEFAULT, None, 0.0, 1) is onward;
    route = plan_route(mesh, Vec3(x=64.0), Vec3(x=256.0));
    assert route.found and [area for area in route.areas if area > 0] == [2, 3, 4];
}

test "a bot walks off a ledge at the speed that lands it, and steers for the landing in the air" {
    aas = strip_aas(2, [(1, 2, TRAVEL_WALKOFFLEDGE)]);
    mesh = build_navmesh(World(), aas);
    passage = [mesh.areas[1] ->:Exits:->][?:Passage][0];
    passage.start = Vec3(x=80.0);
    passage.finish = Vec3(x=128.0, z=-100.0);
    assert abs(fall_speed(passage.start, passage.finish) - 96.0) < 0.001;
    assert fall_speed(passage.start, Vec3(x=128.0, z=10.0)) is None
        and fall_speed(passage.start, Vec3(x=900.0, z=-100.0)) is None;
    far = travel_walk_off_ledge(Vec3(x=0.0), passage);
    assert far.speed == 400.0 and far.direction.x > 0.99;
    near = travel_walk_off_ledge(Vec3(x=60.0), passage);
    assert abs(near.speed - 96.0) < 0.001 and near.direction.x > 0.99;
    passage.finish = Vec3(x=90.0, z=-100.0);
    assert travel_walk_off_ledge(Vec3(x=30.0), passage).speed == 344.0;
    assert travel_walk_off_ledge(Vec3(x=60.0), passage).speed == 100.0;
    passage.finish = Vec3(x=128.0, z=-100.0);
    falling = finish_walk_off_ledge(Vec3(x=90.0, z=-10.0), Vec3(x=100.0, z=-50.0), passage);
    assert falling.air_control and falling.direction.x > 0.9;
    bot = Opponent(
        arena=True, health=100, pos=Vec3(x=60.0, z=26.0), eye_height=26.0, grounded=True
    );
    route = BotRoute();
    route.add(passage.start, 0, passage=passage);
    route.add(passage.finish, 2, passage=passage);
    follow = bot spawn FollowRoute(
        mesh=mesh, collision=CollisionMap(), route=route, eye_height=26.0, clock=0.0
    );
    assert abs(follow.result.speed - 96.0) < 0.001;
}

test "a bot slows up to a barrier and jumps it within 9 units" {
    aas = strip_aas(2, [(1, 2, TRAVEL_BARRIERJUMP)]);
    mesh = build_navmesh(World(), aas);
    mesh.times_to(2);
    bot = Opponent(
        arena=True, health=100, pos=Vec3(x=40.0, z=26.0), eye_height=26.0, grounded=True
    );
    route = plan_route(mesh, Vec3(x=40.0), Vec3(x=128.0));
    assert route.found and route.launches[0].z > 0.0;
    far = bot spawn FollowRoute(
        mesh=mesh, collision=CollisionMap(), route=route, eye_height=26.0, clock=0.0
    );
    assert far.result.speed == 240.0 and far.launch is None;
    bot.pos = Vec3(x=70.0, z=26.0);
    close = bot spawn FollowRoute(
        mesh=mesh, collision=CollisionMap(), route=route, eye_height=26.0, clock=0.0
    );
    assert close.launch is None and close.result.speed == 60.0;
    bot.pos = Vec3(x=72.0, z=26.0);
    jump = bot spawn FollowRoute(
        mesh=mesh, collision=CollisionMap(), route=route, eye_height=26.0, clock=0.0
    );
    launched = jump.launch;
    assert launched is not None and launched.z == 270.0 and launched.x > 0.0;
}

test "a bot ducks into an area only the crouching box fits, along a crouch reachability, and under "
    "a low ceiling" {
    aas = strip_aas(3, [(1, 2, TRAVEL_WALK), (2, 3, TRAVEL_CROUCH)]);
    aas.areas[2].presence = PRESENCE_CROUCH;
    mesh = build_navmesh(World(), aas);
    mesh.times_to(3);
    bot = Opponent(
        arena=True, health=100, pos=Vec3(x=20.0, z=26.0), eye_height=26.0, grounded=True
    );
    route = plan_route(mesh, Vec3(x=20.0), Vec3(x=192.0));
    far = bot spawn FollowRoute(
        mesh=mesh, collision=CollisionMap(), route=route, eye_height=26.0, clock=0.0
    );
    assert not far.result.crouch;
    bot.pos = Vec3(x=65.0, z=26.0);
    near = bot spawn FollowRoute(
        mesh=mesh, collision=CollisionMap(), route=route, eye_height=26.0, clock=0.0
    );
    assert near.result.crouch and near.result.direction.x > 0.99;
    bot.pos = Vec3(x=130.0, z=26.0);
    along = bot spawn FollowRoute(
        mesh=mesh, collision=CollisionMap(), route=route, eye_height=26.0, clock=0.0
    );
    assert route.passages[0] is not None
        and route.passages[0].kind == TRAVEL_CROUCH
        and along.result.crouch;
    low = CollisionMap();
    low.add_box(
        Vec3(x=-500.0, y=-500.0, z=20.0),
        Vec3(x=500.0, y=500.0, z=60.0),
        Vec3(),
        Vec3(x=-15.0, y=-15.0, z=-24.0),
        Vec3(x=15.0, y=15.0, z=32.0),
    );
    low.reindex();
    open_route = BotRoute();
    open_route.add(Vec3(x=400.0), 0);
    bot.pos = Vec3(x=300.0, z=26.0);
    under = bot spawn FollowRoute(
        mesh=mesh,
        collision=low.for_body(26.0, 16.0),
        route=open_route,
        eye_height=26.0,
        clock=0.0,
        ducked=True,
    );
    assert under.result.crouch;
    clear = bot spawn FollowRoute(
        mesh=mesh,
        collision=CollisionMap(),
        route=open_route,
        eye_height=26.0,
        clock=0.0,
        ducked=True,
    );
    assert not clear.result.crouch;
}

obj Flooded(LiquidProbe) {
    def kind_at(point: Vec3) -> int;
}

test "a walking bot slows up to a gap ahead, but not to water" {
    collision = CollisionMap();
    collision.add_box(
        Vec3(x=-500.0, y=-500.0, z=-64.0), Vec3(x=50.0, y=500.0, z=0.0), Vec3(), Vec3(), Vec3()
    );
    collision.reindex();
    gap = gap_distance(collision, Vec3(), Vec3(x=1.0));
    assert gap >= 48.0 and gap <= 64.0;
    assert gap_distance(collision, Vec3(), Vec3(x=-1.0)) == 0.0;
    assert gap_distance(collision, Vec3(), Vec3(x=1.0), Flooded()) == 0.0;
    assert gap_distance(collision, Vec3(x=300.0), Vec3(x=1.0)) == 1.0;
    mesh = build_navmesh(World(), strip_aas(2, [(1, 2, TRAVEL_WALK)]));
    mesh.times_to(2);
    bot = Opponent(arena=True, health=100, pos=Vec3(z=26.0), eye_height=26.0, grounded=True);
    route = plan_route(mesh, Vec3(), Vec3(x=128.0));
    walk = bot spawn FollowRoute(
        mesh=mesh, collision=collision, route=route, eye_height=26.0, clock=0.0
    );
    assert walk.result.speed == 40.0 + 2.0 * gap and route.gap == gap;
    wade = bot spawn FollowRoute(
        mesh=mesh,
        collision=collision,
        route=plan_route(mesh, Vec3(), Vec3(x=128.0)),
        eye_height=26.0,
        clock=0.0,
        liquids=Flooded(),
    );
    assert wade.result.speed == 400.0;
}

test "a bot's way keeps clear of live grenades" {
    aas = strip_aas(3, [(1, 3, TRAVEL_WALK), (1, 2, TRAVEL_WALK), (2, 3, TRAVEL_WALK)]);
    mesh = build_navmesh(World(), aas);
    mesh.times_to(3);
    exits = [mesh.areas[1] ->:Exits:->][?:Passage];
    direct = [passage for passage in exits if passage.target == 3][0];
    round_way = [passage for passage in exits if passage.target == 2][0];
    round_way.start = Vec3(x=64.0, y=400.0);
    round_way.finish = Vec3(x=128.0, y=400.0);
    onward = [mesh.areas[2] ->:Exits:->][?:Passage][0];
    onward.start = Vec3(x=140.0, y=400.0);
    onward.finish = Vec3(x=192.0, y=400.0);
    assert line_distance_squared(Vec3(x=50.0, y=30.0), Vec3(), Vec3(x=100.0)) == 900.0;
    assert line_distance_squared(Vec3(x=130.0, y=40.0), Vec3(), Vec3(x=100.0)) == 2500.0;
    grenade = [AvoidSpot(origin=Vec3(x=150.0), radius=160.0)];
    assert avoid_spot_type(Vec3(x=64.0), direct, grenade) == AVOID_ALWAYS;
    assert avoid_spot_type(
        Vec3(x=64.0, y=300.0), round_way, [AvoidSpot(origin=Vec3(x=150.0, y=-200.0), radius=160.0)]
    )
        == 0;
    assert avoid_spot_type(
        Vec3(x=64.0), direct, [AvoidSpot(origin=Vec3(x=150.0), radius=160.0, kind=AVOID_DONTBLOCK)]
    )
        == AVOID_DONTBLOCK;
    assert avoid_spot_type(Vec3(x=64.0), direct, [AvoidSpot(origin=Vec3(x=-400.0), radius=160.0)])
        == 0;
    usual = plan_route(mesh, Vec3(x=64.0), Vec3(x=192.0));
    assert usual.found and usual.areas[0] == 3;
    far_grenade = [AvoidSpot(origin=Vec3(x=150.0, y=-150.0), radius=160.0)];
    assert avoid_spot_type(Vec3(x=64.0), direct, far_grenade) == AVOID_ALWAYS;
    assert avoid_spot_type(Vec3(x=64.0), round_way, far_grenade) == 0;
    detour = plan_route(mesh, Vec3(x=64.0), Vec3(x=192.0), spots=far_grenade);
    assert detour.found and detour.areas[0] == 2;
}

test "a walk goes by the reachability's start, then on to its end" {
    mesh = build_navmesh(World(), strip_aas(2, [(1, 2, TRAVEL_WALK)]));
    mesh.times_to(2);
    bot = Opponent(
        arena=True, health=100, pos=Vec3(x=80.0, y=30.0, z=26.0), eye_height=26.0, grounded=True
    );
    route = plan_route(mesh, Vec3(x=80.0, y=30.0), Vec3(x=128.0));
    first = bot spawn FollowRoute(
        mesh=mesh, collision=CollisionMap(), route=route, eye_height=26.0, clock=0.0
    );
    assert first.result.direction.y < -0.99 and not route.begun;
    bot.pos = Vec3(x=80.0, y=6.0, z=26.0);
    on = bot spawn FollowRoute(
        mesh=mesh, collision=CollisionMap(), route=route, eye_height=26.0, clock=0.0
    );
    assert on.result.direction.x > 0.99 and route.begun;
    bot.pos = Vec3(x=92.0, y=6.0, z=26.0);
    still = bot spawn FollowRoute(
        mesh=mesh, collision=CollisionMap(), route=route, eye_height=26.0, clock=0.0
    );
    assert still.result.direction.x > 0.98;
}

test "a bot thrown by a jump pad steers for where the pad lands it, not back for the pad" {
    aas = strip_aas(2, [(1, 2, TRAVEL_JUMPPAD)]);
    mesh = build_navmesh(World(), aas);
    mesh.times_to(2);
    passage = [mesh.areas[1] ->:Exits:->][?:Passage][0];
    passage.finish = Vec3(x=128.0, z=200.0);
    bot = Opponent(
        arena=True, health=100, pos=Vec3(x=40.0, z=26.0), eye_height=26.0, grounded=True
    );
    route = plan_route(mesh, Vec3(x=40.0), Vec3(x=128.0, z=200.0), goal_area=2);
    walking = bot spawn FollowRoute(
        mesh=mesh, collision=CollisionMap(), route=route, eye_height=26.0, clock=0.0
    );
    assert walking.result.direction.x > 0.99 and not walking.result.air_control;
    bot.grounded = False;
    bot.pos = Vec3(x=90.0, z=326.0);
    bot.velocity = Vec3(x=20.0, z=100.0);
    flying = bot spawn FollowRoute(
        mesh=mesh, collision=CollisionMap(), route=route, eye_height=26.0, clock=0.1
    );
    assert flying.result.air_control and flying.result.direction.x > 0.9;
    assert finish_jump_pad(Vec3(x=90.0, z=300.0), Vec3(x=20.0, z=100.0), passage).air_control;
    high = finish_jump_pad(Vec3(x=90.0, z=100000.0), Vec3(z=10.0), passage);
    assert high.air_control and high.speed == 400.0 and high.direction.x > 0.99;
}

test "a bot falling toward a jump pad steers for the pad until it has been through the pad's area" {
    aas = strip_aas(3, [(1, 2, TRAVEL_WALK), (2, 3, TRAVEL_JUMPPAD)]);
    mesh = build_navmesh(World(), aas);
    mesh.times_to(3);
    pad = [mesh.areas[2] ->:Exits:->][?:Passage][0];
    pad.finish = Vec3(x=192.0, y=300.0);
    route = plan_route(mesh, Vec3(x=120.0), pad.finish, goal_area=3);
    assert route.found and route.passages[0] is pad;
    bot = Opponent(
        arena=True,
        health=100,
        pos=Vec3(x=60.0, z=326.0),
        eye_height=26.0,
        velocity=Vec3(z=-300.0),
        grounded=False,
    );
    falling = bot spawn FollowRoute(
        mesh=mesh, collision=CollisionMap(), route=route, eye_height=26.0, clock=0.0
    );
    assert falling.result.air_control and falling.result.direction.x > 0.99 and not route.jumped;
    bot.pos = Vec3(x=130.0, z=46.0);
    bot.velocity = Vec3(z=500.0);
    thrown = bot spawn FollowRoute(
        mesh=mesh, collision=CollisionMap(), route=route, eye_height=26.0, clock=0.1
    );
    assert thrown.result.air_control and thrown.result.direction.y > 0.9 and route.jumped;
    assert came_through(mesh, Vec3(x=90.0, z=200.0), Vec3(x=-400.0, z=300.0), 2);
    assert not came_through(mesh, Vec3(x=60.0, z=200.0), Vec3(z=-300.0), 2);
    bot.grounded = True;
    bot.pos = Vec3(x=60.0, z=26.0);
    bot.velocity = Vec3();
    short = bot spawn FollowRoute(
        mesh=mesh, collision=CollisionMap(), route=route, eye_height=26.0, clock=0.2
    );
    assert not route.points and short.result.speed == 0.0;
}

test "a bot with the map's AAS and no route to its goal makes no move of its own" {
    floor = CollisionMap();
    floor.add_box(
        Vec3(x=-2000.0, y=-2000.0, z=-64.0), Vec3(x=2000.0, y=2000.0, z=0.0), Vec3(), Vec3(), Vec3()
    );
    floor.reindex();
    goal = Vec3(x=128.0, z=22.03125);
    apart = World();
    mesh = build_navmesh(apart, strip_aas(2, []));
    mesh.times_to(2);
    stuck = Opponent(
        arena=True,
        grounded=True,
        pos=Vec3(x=40.0, z=22.03125),
        last_seen=goal,
        arena_goal=goal,
        alert=100.0,
        attack_wait=1000.0,
    );
    apart +>:HasOpponent:+> stuck;
    state = CombatState(game="q3");
    for i in range(120) {
        apart spawn CombatTick(
            player=Player(health=0, pos=Vec3(x=9000.0)),
            collision=floor,
            state=state,
            dt=1.0 / 120.0,
        );
    }
    assert abs(stuck.pos.x - 40.0) < 1.0 and abs(stuck.pos.y) < 1.0;
    joined = World();
    linked = build_navmesh(joined, strip_aas(2, [(1, 2, TRAVEL_WALK)]));
    linked.times_to(2);
    roamer = Opponent(
        arena=True,
        grounded=True,
        pos=Vec3(x=40.0, z=22.03125),
        last_seen=goal,
        arena_goal=goal,
        alert=100.0,
        attack_wait=1000.0,
    );
    joined +>:HasOpponent:+> roamer;
    for i in range(120) {
        joined spawn CombatTick(
            player=Player(health=0, pos=Vec3(x=9000.0)),
            collision=floor,
            state=CombatState(game="q3"),
            dt=1.0 / 120.0,
        );
    }
    assert roamer.pos.x > 80.0;
}
