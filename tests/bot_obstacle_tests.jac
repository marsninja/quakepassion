def door_strip -> Aas;
def door_map(health: str = "0") -> Bsp;
def door_world(world: World) -> Door;

def find_activator(
    world: World, bsp: Bsp, mesh: NavMesh, top: ActivateGoal | None = None
) -> FindActivator;

test "a route is predicted up to the mover it runs into, and keeps out of areas closed to routing" {
    mesh = build_navmesh(World(), door_strip());
    opened = mesh.times_to(8);
    assert opened[1] < UNREACHED;
    assert predict_mover(mesh, 1, Vec3(x=64.0), 8, TFL_DEFAULT) == 1;
    assert predict_mover(mesh, 1, Vec3(x=64.0), 3, TFL_DEFAULT) == 0;
    assert predict_mover(mesh, 6, Vec3(x=384.0), 8, TFL_DEFAULT) == 0;
    assert mesh.enable_area(5, False) and 5 in mesh.disabled;
    shut = mesh.times_to(8);
    assert shut[1] >= UNREACHED and shut[6] < UNREACHED;
    assert not plan_route(mesh, Vec3(x=64.0), Vec3(x=512.0)).found;
    mesh.times_to(3);
    assert plan_route(mesh, Vec3(x=64.0), Vec3(x=192.0)).found;
    assert not mesh.enable_area(5, True) and 5 not in mesh.disabled;
    assert mesh.times_to(8) is opened;
    assert plan_route(mesh, Vec3(x=64.0), Vec3(x=512.0)).found;
}

test "a bot finds the button behind a relay that opens the door in its way" {
    world = World();
    mesh = build_navmesh(world, door_strip());
    door = door_world(world);
    bsp = door_map();
    search = find_activator(world, bsp, mesh);
    found = search.found;
    assert search.entity == 3 and found.entity == 2 and not found.shoot;
    assert found.goal.area == 2
        and abs(found.goal.origin.x - 124.0) < 0.001
        and abs(found.goal.origin.z - 40.0) < 0.001;
    assert abs(found.goal.maxs.x - 5.0) < 0.001 and abs(found.goal.mins.x + 4.0) < 0.001;
    assert found.areas == [5] and found.areas_disabled and 5 in mesh.disabled;
    assert found.time > 105.0 and found.time < 107.0;
    found.enable_areas(mesh, True);
    assert 5 not in mesh.disabled;
    stale = ActivateGoal(goal=found.goal, entity=2, time=110.0, start_time=97.0);
    again = find_activator(world, bsp, mesh, stale);
    assert again.entity == 0;
    again.found.enable_areas(mesh, True);
    door.position = 1.0;
    door.state = "open";
    assert find_activator(world, bsp, mesh).entity == 0 and not mesh.disabled;
    door.position = 0.0;
    door.state = "closed";
    bsp.entities[1].fields.pop("targetname");
    assert find_activator(world, bsp, mesh).entity == 0 and not mesh.disabled;
}

test "a button with health is shot from where the bot sees it, a door with health at its middle" {
    world = World();
    mesh = build_navmesh(world, door_strip());
    door_world(world);
    bsp = door_map("5");
    search = find_activator(world, bsp, mesh);
    found = search.found;
    assert search.entity == 3 and found.shoot and found.entity == 2 and found.goal.area == 1;
    assert abs(found.target.x - 128.0) < 0.001 and abs(found.target.z - 40.0) < 0.001;
    found.enable_areas(mesh, True);
    bsp.entities[1].fields["health"] = "20";
    shot = find_activator(world, bsp, mesh);
    assert shot.entity == 1 and shot.found.shoot and shot.found.entity == 1;
    assert abs(shot.found.target.x - 308.0) < 0.001 and abs(shot.found.target.z - 48.0) < 0.001;
    assert not mesh.disabled;
    assert activate_weapon([1, 2, 5]) == 2
        and activate_weapon([1, 5, 9]) == 5
        and activate_weapon([1, 4]) == -1;
}

def spot_goal -> BotGoal;

test "the activate stack keeps what a bot is going for and what it just let go" {
    mesh = build_navmesh(World(), door_strip());
    stack = ActivateState();
    task = ActivateGoal(goal=spot_goal(), entity=2, time=20.0, areas=[5]);
    task.enable_areas(mesh, False);
    assert stack.push(task) and stack.top() is task and 5 in mesh.disabled;
    assert stack.going_to(2, 10.0) and not stack.going_to(2, 21.0) and not stack.going_to(7, 10.0);
    assert stack.pop(mesh, 30.0) and stack.top() is None and 5 not in mesh.disabled;
    assert stack.going_to(2, 31.0) and not stack.going_to(2, 32.5);
    assert not stack.pop(mesh, 33.0);
    for i in range(8) {
        assert stack.push(ActivateGoal(goal=spot_goal(), entity=10 + i));
    }
    assert not stack.push(ActivateGoal(goal=spot_goal(), entity=99));
    stack.clear(mesh, 40.0);
    assert stack.top() is None;
}

def mover_ahead -> CollisionMap;

test "BotCheckBlocked: a mover or another player within 3 units along the move blocks it" {
    collision = mover_ahead();
    result = TravelResult();
    check_blocked(collision, Vec3(), Vec3(x=1.0), [], result);
    assert result.blocked and result.block_model == 9;
    clear = TravelResult();
    check_blocked(collision, Vec3(), Vec3(x=-1.0), [], clear);
    assert not clear.blocked;
    bumped = TravelResult();
    check_blocked(floor_collision(), Vec3(), Vec3(y=1.0), [Vec3(y=32.0)], bumped);
    assert bumped.blocked and bumped.block_model == 0;
    apart = TravelResult();
    check_blocked(floor_collision(), Vec3(), Vec3(y=1.0), [Vec3(y=40.0)], apart);
    assert not apart.blocked;
}

test "a blocked leg runs out ten times as fast, and a bot on a mover without reachabilities is on "
    "top of an obstacle" {
    walks = [(1, 2, TRAVEL_WALK), (2, 1, TRAVEL_WALK)];
    mesh = build_navmesh(World(), strip_aas(2, walks));
    mesh.times_to(2);
    collision = mover_ahead();
    bot = Opponent(arena=True, health=100, pos=Vec3(z=26.0), eye_height=26.0, grounded=True);
    route = plan_route(mesh, Vec3(), Vec3(x=128.0));
    assert route.found;
    route.leg_started = 10.0;
    travel = bot spawn FollowRoute(
        mesh=mesh, collision=collision, route=route, eye_height=26.0, clock=10.0, dt=0.1
    );
    assert travel.result.blocked and travel.result.block_model == 9 and not travel.result.on_top;
    assert abs(route.leg_started - 9.0) < 0.0001;
    under = CollisionMap();
    under.add_box(
        Vec3(x=-64.0, y=-64.0, z=-8.0), Vec3(x=64.0, y=64.0, z=0.0), Vec3(), Vec3(), Vec3()
    );
    under.models.append(7);
    under.reindex();
    riding = bot spawn FollowRoute(
        mesh=mesh,
        collision=under,
        route=plan_route(mesh, Vec3(), Vec3(x=128.0)),
        eye_height=26.0,
        clock=10.0,
        dt=0.1,
    );
    assert not riding.result.blocked;
    mesh.aas.areas[1].reach_count = 0;
    stuck = bot spawn FollowRoute(
        mesh=mesh, collision=under, route=route, eye_height=26.0, clock=10.0, dt=0.1
    );
    assert stuck.result.blocked
        and stuck.result.on_top
        and stuck.result.block_model == 7
        and stuck.result.speed == 0.0;
    mesh.aas.areas[1].reach_count = 1;
    perched = bot spawn FollowRoute(
        mesh=mesh,
        collision=floor_collision(),
        route=route,
        eye_height=26.0,
        clock=10.0,
        dt=0.1,
        bodies=[Vec3(z=-56.0)],
    );
    assert perched.result.blocked and perched.result.on_top and perched.result.block_model == 0;
}

def lone_bot(world: World) -> Opponent;
def detour_of(bot: Opponent) -> Vec3;

test "BotAIBlocked sidesteps what blocks the bot, to the other side when it cannot, and gives a "
    "goal up after 0.4 s" {
    world = World();
    bot = lone_bot(world);
    bot.pos = Vec3(z=26.0);
    mind = bot.character;
    assert mind is not None;
    collision = floor_collision();
    collision.add_box(
        Vec3(x=-200.0, y=-60.0, z=0.0), Vec3(x=200.0, y=-20.0, z=128.0), Vec3(), Vec3(), Vec3()
    );
    collision.reindex();
    memory = bot.bot_state;
    brain = bot_brain(world);
    seeking = brain.nodes["seek_ltg"];
    thinker = BotThink(
        bot=bot,
        mind=mind,
        memory=memory,
        collision=collision,
        rules=weapon_rules("q3"),
        now=5.0,
        human=Player(),
        state=CombatState(game="q3"),
    );
    thinker.ai_blocked(seeking, True);
    assert memory.notblocked_time == 5.0 and memory.detour is None;
    memory.travel = TravelResult(direction=Vec3(x=1.0), blocked=True);
    memory.ltg_time = 99.0;
    thinker.now = 5.1;
    thinker.ai_blocked(seeking, True);
    assert memory.avoid_right and memory.detour is None and memory.ltg_time == 99.0;
    thinker.now = 5.2;
    thinker.ai_blocked(seeking, True);
    detour = detour_of(bot);
    assert abs(detour.y - 1.0) < 0.001 and abs(detour.x) < 0.001;
    thinker.now = 5.5;
    thinker.ai_blocked(seeking, True);
    assert memory.ltg_time == 0.0;
    memory.detour = None;
    memory.travel = TravelResult(blocked=True, in_solid=True, failure=True);
    thinker.ai_blocked(seeking, True);
    assert abs(detour_of(bot).length() - 1.0) < 0.001;
}

test "a bot whose route runs into a shut door goes and presses its button first" {
    world = World();
    mesh = build_navmesh(world, door_strip());
    door_world(world);
    level = Level(active=True, bsp=door_map());
    items = BotItems(
        infos=[
            ItemInfo(
                classname="item_armor_body",
                respawntime=25.0,
                mins=Vec3(x=-15.0, y=-15.0, z=-15.0),
                maxs=Vec3(x=15.0, y=15.0, z=15.0),
            ),
        ],
    );
    world +>:HasBotItems:+> items;
    armor = Pickup(
        pos=Vec3(x=512.0),
        rule=PickupRule(
            kind="armor", amount=25, capacity=200, model="", classname="item_armor_body"
        ),
    );
    world +>:HasPickup:+> armor;
    item = add_level_item(items, armor, mesh, CollisionMap(), 0);
    assert item is not None and item.goal_area == 8;
    item.linked = True;
    mesh.times_to(8);
    bot = lone_bot(world);
    collision = floor_collision();
    state = CombatState(game="q3");
    rules = weapon_rules("q3");
    human = Player(health=0, pos=Vec3(x=9000.0));
    world spawn BotTactics(
        player=human, collision=collision, state=state, rules=rules, dt=0.1, level=level
    );
    memory = bot.bot_state;
    task = memory.obstacles.top();
    assert memory.ainode == "seek_activate"
        and task is not None
        and task.entity == 2
        and not task.shoot;
    assert memory.move_goal is task.goal and memory.goal_area == 2 and 5 in mesh.disabled;
    assert abs(task.start_time - memory.clock) < 0.2 and task.time > task.start_time + 5.0;
    bot.pos = Vec3(x=140.0, z=26.0);
    world spawn BotTactics(
        player=human, collision=collision, state=state, rules=rules, dt=0.1, level=level
    );
    assert memory.obstacles.top() is None and 5 not in mesh.disabled;
    assert memory.ainode == "seek_ltg" and memory.obstacles.going_to(2, memory.clock);
    held = ActivateGoal(goal=task.goal, entity=2, time=1000.0, areas=[5]);
    held.enable_areas(mesh, False);
    memory.obstacles.push(held);
    memory.ainode = "seek_activate";
    bot.health = 0;
    world spawn BotTactics(
        player=human, collision=collision, state=state, rules=rules, dt=0.1, level=level
    );
    assert memory.ainode == "respawn" and memory.obstacles.top() is None and 5 not in mesh.disabled;
}

test "a Q3 trigger fires for an arena bot standing in it" {
    world = World();
    volume = CollisionMap(hull_mins=Vec3(), hull_maxs=Vec3());
    volume.add_box(
        Vec3(x=-32.0, y=-32.0, z=-32.0), Vec3(x=32.0, y=32.0, z=64.0), Vec3(), Vec3(), Vec3()
    );
    volume.reindex();
    trigger = TouchTrigger(model=4, volume=volume, interval=2.0);
    world +>:HasTrigger:+> trigger;
    bot = Opponent(arena=True, health=100, pos=Vec3(x=500.0, z=26.0), eye_height=26.0);
    world +>:HasOpponent:+> bot;
    far = Vec3(x=9000.0);
    world spawn TriggerTick(start=far, finish=far, dt=0.1);
    assert trigger.activations == 0;
    bot.pos = Vec3(z=26.0);
    world spawn TriggerTick(start=far, finish=far, dt=0.1);
    assert trigger.activations == 1 and trigger.cooldown == 2.0;
    trigger.cooldown = 0.0;
    bot.arena = False;
    world spawn TriggerTick(start=far, finish=far, dt=0.1);
    assert trigger.activations == 1;
}
