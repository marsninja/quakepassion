glob ITEM_WEIGHTS: str = """
weight "item_armor_body" { return 300; }
weight "item_health" { switch(29) { case 100: return 50; default: return 0; } }
""";

glob WEAPON_WEIGHTS: str = """
weight "Machinegun" { switch(6) { case 1: return 0; default: { switch(19) { case 1: return 0; default: return 30; } } } }
weight "Rocket Launcher" { switch(8) { case 1: return 0; default: { switch(23) { case 1: return 0; default: return 100; } } } }
""";

glob CHATS: str = """
chat "tester"
{
	type "kill_praise" { "Nice one, ", 0, "."; }
	type "kill_insult" { "Nice one, ", 0, "."; }
	type "death_praise" { "You got me, ", 0, "."; }
	type "death_insult" { "You got me, ", 0, "."; }
	type "death_rail" { "You got me, ", 0, "."; }
	type "level_start" { "Here we go, ", 0, "."; }
	type "level_end_victory" { "Too easy, ", 3, "."; }
	type "level_end_lose" { "Well played, ", 2, "."; }
	type "level_end" { "Close one."; }
}
""";

def tester -> BotCharacter;

def pickup(classname: str, kind: str, x: float) -> Pickup;

test "bots choose goals by fuzzy item weight over travel time and avoid them after" {
    walks = [(i, i + 1, TRAVEL_WALK) for i in range(1, 8)] + [
        (i + 1, i, TRAVEL_WALK)
        for i in range(1, 8)
    ];
    mesh = build_navmesh(World(), strip_aas(8, walks));
    items = BotItems(
        infos=[
            ItemInfo(
                classname="item_armor_body",
                respawntime=25.0,
                mins=Vec3(x=-15.0, y=-15.0, z=-15.0),
                maxs=Vec3(x=15.0, y=15.0, z=15.0),
            ),
            ItemInfo(
                classname="item_health",
                respawntime=35.0,
                mins=Vec3(x=-15.0, y=-15.0, z=-15.0),
                maxs=Vec3(x=15.0, y=15.0, z=15.0),
            ),
        ],
    );
    collision = CollisionMap();
    armor = add_level_item(items, pickup("item_armor_body", "armor", 448.0), mesh, collision, 0);
    health = add_level_item(items, pickup("item_health", "health", 192.0), mesh, collision, 0);
    assert armor is not None
        and health is not None
        and armor.goal_area == 7
        and health.goal_area == 3;
    for item in [armor, health] {
        item.linked = True;
        mesh.times_to(item.goal_area);
    }
    mind = tester();
    bot = Opponent(arena=True, health=50, pos=Vec3(x=64.0, z=26.0));
    goals = GoalState();
    dice = WeightDice(state=3);
    assert choose_item_goal(
        items,
        mind.item_weights,
        mind.item_numbers,
        bot_inventory(bot),
        dice,
        goals,
        mesh,
        Vec3(x=64.0),
        TFL_DEFAULT,
    );
    top = goals.top();
    assert top is not None and top.item is armor;
    assert goals.avoid_time(armor.number, items.clock) == 25.0;
    assert choose_item_goal(
        items,
        mind.item_weights,
        mind.item_numbers,
        bot_inventory(bot),
        dice,
        goals,
        mesh,
        Vec3(x=64.0),
        TFL_DEFAULT,
    );
    second = goals.top();
    assert second is not None and second.item is health;
    bot.health = 125;
    assert not choose_item_goal(
        items,
        mind.item_weights,
        mind.item_numbers,
        bot_inventory(bot),
        dice,
        goals,
        mesh,
        Vec3(x=64.0),
        TFL_DEFAULT,
    );
    goals.reset_avoid();
    assert not choose_item_goal(
        items,
        mind.item_weights,
        mind.item_numbers,
        bot_inventory(bot),
        dice,
        GoalState(),
        mesh,
        Vec3(x=64.0),
        TFL_DEFAULT,
        10.0,
    );
}

test "the ai_dmnet.c nodes are a graph of the switches between them" {
    brain = build_bot_brain();
    fight = brain.nodes["battle_fight"];
    targets = [state.name for state in [fight ->:Leads:->][?:AINode]];
    assert sorted(targets) == [
        "battle_chase",
        "battle_retreat",
        "intermission",
        "respawn",
        "seek_ltg",
        "stand",
    ];
    assert [state.name for state in [brain.nodes["respawn"] ->:Leads:->][?:AINode]] == ["seek_ltg"];
    assert [state.name for state in [brain.nodes["intermission"] ->:Leads:->][?:AINode]] == [
        "stand",
    ];
    assert "intermission" not in [
        state.name
        for state in [brain.nodes["stand"] ->:Leads:->][?:AINode]
    ];
}

def arena_pair(mind: BotCharacter) -> tuple[World, Opponent, Opponent, ArenaMatch];

def floor_collision -> CollisionMap;

def think(world: World, collision: CollisionMap, state: CombatState, seconds: float);

test "an outgunned bot with nowhere to retreat fights it out; an armed one fights" {
    collision = floor_collision();
    state = CombatState(game="q3");
    parts = arena_pair(tester());
    world = parts[0];
    bot = parts[1];
    rival = parts[2];
    bot.foe = rival;
    think(world, collision, state, 0.1);
    assert bot.bot_state.enemy is rival and bot.bot_state.ainode == "battle_fight";
    assert bot.bot_state.suicidal and bot.fighting;
    bot.inventory spawn AdjustInventory(kind="weapon_rocketlauncher", amount=1, capacity=1);
    bot.inventory spawn AdjustInventory(kind="rockets", amount=10, capacity=200);
    think(world, collision, state, 0.5);
    assert bot.bot_state.ainode == "battle_fight" and bot.fighting and bot.weapon_slot == 5;
    mind = bot.character;
    assert mind is not None and bot_travel_flags(bot, mind, 0) & TFL_ROCKETJUMP;
}

test "a bot that killed its enemy says so, standing while it types" {
    collision = floor_collision();
    state = CombatState(game="q3");
    parts = arena_pair(tester());
    world = parts[0];
    bot = parts[1];
    rival = parts[2];
    contest = parts[3];
    bot.inventory spawn AdjustInventory(kind="weapon_rocketlauncher", amount=1, capacity=1);
    bot.inventory spawn AdjustInventory(kind="rockets", amount=10, capacity=200);
    bot.foe = rival;
    think(world, collision, state, 0.1);
    mind = bot.character;
    assert mind is not None;
    mind.chat_state.last_chat = -1000.0;
    think(world, collision, state, 0.3);
    assert bot.bot_state.ainode == "battle_fight";
    rival.health = 0;
    bot.foe = None;
    contest.announce_death(rival, bot, "plasmagun");
    think(world, collision, state, 0.3);
    assert bot.bot_state.last_killed_player is rival and bot.bot_state.enemy_death_time > 0.0;
    think(world, collision, state, 1.2);
    assert bot.bot_state.ainode == "stand" and not state.messages;
    think(world, collision, state, 2.2);
    assert state.messages == ["Tester^7: ^2Nice one, rival."];
    assert "sound/player/talk.wav" in state.cues;
    assert bot.bot_state.ainode != "stand";
}

test "a dead bot may say what killed it, and respawns once it has" {
    collision = floor_collision();
    state = CombatState(game="q3");
    parts = arena_pair(tester());
    world = parts[0];
    bot = parts[1];
    rival = parts[2];
    contest = parts[3];
    think(world, collision, state, 0.1);
    mind = bot.character;
    assert mind is not None;
    mind.chat_state.last_chat = -1000.0;
    bot.health = 0;
    bot.respawn_wait = 1.7;
    contest.announce_death(bot, rival, "railgun");
    think(world, collision, state, 0.2);
    assert bot.bot_state.ainode == "respawn" and bot.respawn_wait > 100.0;
    think(world, collision, state, 2.2);
    assert state.messages == ["Tester^7: ^2You got me, rival."];
    assert bot.respawn_wait <= 0.0;
}

def strip_world(world: World) -> LevelItem;

test "a retreating bot heads for its goal and aims back only when skilled enough" {
    for skill in [0.2, 0.9] {
        collision = floor_collision();
        state = CombatState(game="q3");
        mind = tester();
        mind.attack_skill = skill;
        parts = arena_pair(mind);
        world = parts[0];
        bot = parts[1];
        rival = parts[2];
        bot.pos = Vec3(x=64.0, z=26.0);
        rival.pos = Vec3(x=-300.0, z=26.0);
        item = strip_world(world);
        bot.foe = rival;
        think(world, collision, state, 0.3);
        memory = bot.bot_state;
        assert memory.ainode == "battle_retreat" and not bot.fighting;
        goal = memory.move_goal;
        assert goal is not None and goal.item is item and bot.arena_goal is not None;
        assert (memory.view_mode == "enemy") == (skill > 0.3);
    }
}

test "a keen bot chases an enemy out of sight to where it was last seen" {
    collision = floor_collision();
    state = CombatState(game="q3");
    parts = arena_pair(tester());
    world = parts[0];
    bot = parts[1];
    rival = parts[2];
    bot.pos = Vec3(x=64.0, z=26.0);
    rival.pos = Vec3(x=320.0, z=26.0);
    strip_world(world);
    bot.inventory spawn AdjustInventory(kind="weapon_rocketlauncher", amount=1, capacity=1);
    bot.inventory spawn AdjustInventory(kind="rockets", amount=10, capacity=200);
    bot.foe = rival;
    think(world, collision, state, 0.3);
    assert bot.bot_state.ainode == "battle_fight" and bot.bot_state.last_enemy_area == 5;
    collision.add_box(
        Vec3(x=200.0, y=-2000.0, z=0.0), Vec3(x=220.0, y=2000.0, z=6000.0), Vec3(), Vec3(), Vec3()
    );
    collision.reindex();
    think(world, collision, state, 0.1);
    memory = bot.bot_state;
    assert memory.ainode == "battle_chase" and memory.view_mode == "chase";
    goal = memory.move_goal;
    assert goal is not None and goal.area == 5 and memory.goal_area == 5;
}

test "at the match's end each bot says how it went, the leader its victory" {
    for (mine, theirs, said) in [
        (20, 7, "Tester^7: ^2Too easy, rival."),
        (3, 20, "Tester^7: ^2Well played, rival."),
    ] {
        collision = floor_collision();
        state = CombatState(game="q3");
        mind = tester();
        mind.chat_start_end_level = 1.0;
        parts = arena_pair(mind);
        world = parts[0];
        bot = parts[1];
        contest = parts[3];
        scores = [edge contest ->:Competes:->];
        scores[0].frags = mine;
        scores[1].frags = theirs;
        think(world, collision, state, 0.1);
        assert bot.bot_state.ainode == "seek_ltg" and not state.messages;
        contest.finished = True;
        world spawn BotTactics(
            player=Player(health=0, pos=Vec3(x=9000.0)),
            collision=collision,
            state=state,
            rules=weapon_rules("q3"),
            dt=0.1,
            intermission=True,
        );
        assert bot.bot_state.ainode == "intermission";
        assert state.messages == [said] and "sound/player/talk.wav" in state.cues;
        assert not bot.bot_state.talking;
        for i in range(30) {
            world spawn BotTactics(
                player=Player(health=0, pos=Vec3(x=9000.0)),
                collision=collision,
                state=state,
                rules=weapon_rules("q3"),
                dt=0.1,
                intermission=True,
            );
        }
        assert bot.bot_state.ainode == "intermission" and len(state.messages) == 1;
    }
}

test "a match begun after its warmup has its bots seek at once, as Q3's fresh bots do" {
    collision = floor_collision();
    state = CombatState(game="q3");
    mind = tester();
    mind.chat_start_end_level = 1.0;
    parts = arena_pair(mind);
    world = parts[0];
    bot = parts[1];
    contest = parts[3];
    contest.prepared = True;
    think(world, collision, state, 0.2);
    memory = bot.bot_state;
    assert memory.ainode == "seek_ltg" and not memory.talking and not state.messages;
}

test "an intermission that ends within the level stands its bots to type the level's opening line" {
    collision = floor_collision();
    state = CombatState(game="q3");
    mind = tester();
    mind.chat_start_end_level = 1.0;
    parts = arena_pair(mind);
    world = parts[0];
    bot = parts[1];
    think(world, collision, state, 0.1);
    mind.chat_state.last_chat = -1000.0;
    world spawn BotTactics(
        player=Player(health=0, pos=Vec3(x=9000.0)),
        collision=collision,
        state=state,
        rules=weapon_rules("q3"),
        dt=0.1,
        intermission=True,
    );
    memory = bot.bot_state;
    assert memory.ainode == "intermission" and len(state.messages) == 1;
    mind.chat_state.last_chat = -1000.0;
    think(world, collision, state, 0.2);
    assert memory.ainode == "stand" and memory.talking and len(state.messages) == 1;
    think(world, collision, state, 2.0);
    assert state.messages[-1] == "Tester^7: ^2Here we go, tester.";
    assert memory.ainode == "seek_ltg" and not memory.talking;
}

def pool_level -> Level;

def wet_think(
    world: World, level: Level, collision: CollisionMap, state: CombatState, seconds: float
);

test "a bot six seconds under water heads for the surface above it" {
    collision = CollisionMap();
    collision.add_box(
        Vec3(x=-2000.0, y=-2000.0, z=-464.0),
        Vec3(x=2000.0, y=2000.0, z=-400.0),
        Vec3(),
        Vec3(),
        Vec3(),
    );
    collision.reindex();
    state = CombatState(game="q3");
    level = pool_level();
    parts = arena_pair(tester());
    world = parts[0];
    bot = parts[1];
    item = strip_world(world);
    bot.pos = Vec3(x=64.0, z=-274.0);
    bot.grounded = False;
    wet_think(world, level, collision, state, 0.1);
    memory = bot.bot_state;
    assert bot.water_depth == 3 and bot.liquid_kind == 1;
    goal = memory.goals.top();
    assert memory.ainode == "seek_ltg" and goal is not None and goal.item is item;
    mind = bot.character;
    assert mind is not None;
    typist = BotThink(
        bot=bot,
        mind=mind,
        memory=memory,
        collision=collision,
        rules=weapon_rules("q3"),
        now=1.0,
        human=Player(),
        state=state,
        level=level,
    );
    assert not typist.valid_chat_position();
    wet_think(world, level, collision, state, 6.5);
    air = memory.goals.top();
    assert memory.ainode == "seek_nbg" and air is not None and air.flags & GFL_AIR;
    assert abs(air.origin.x - 64.0) < 0.001 and abs(air.origin.z + 40.0) < 0.1 and air.area == 1;
    assert memory.move_goal is air;
    bot.pos = Vec3(x=64.0, z=-19.0);
    wet_think(world, level, collision, state, 0.1);
    assert bot.water_depth == 2 and memory.ainode == "seek_ltg";
    top = memory.goals.top();
    assert top is not None and top.item is item;
}

test "a camper with a rocket launcher goes to a camp spot nearby, stays and looks round, and moves "
    "on when its time is up" {
    collision = floor_collision();
    state = CombatState(game="q3");
    mind = tester();
    mind.camper = 1.0;
    mind.croucher = 1.0;
    mind.camp.camp_time = -1000.0;
    parts = arena_pair(mind);
    world = parts[0];
    bot = parts[1];
    item = strip_world(world);
    items = bot_items(world);
    assert items is not None;
    mesh = [world ->:HasNavMesh:->][?:NavMesh][0];
    found = init_camp_spots(
        items,
        mesh,
        [
            MapEntity(
                fields={"classname": "info_camp", "origin": "128 0 0", "range": "64", "weight": "3"}
            ),
            MapEntity(fields={"classname": "info_player_deathmatch", "origin": "64 0 0"}),
        ],
    );
    spots = [items ->:HasCampSpot:->][?:CampSpot];
    assert found == 1
        and len(spots) == 1
        and spots[0].area == 2
        and spots[0].range == 64.0
        and spots[0].weight == 3.0;
    mesh.times_to(2);
    bot.pos = Vec3(x=64.0, z=26.0);
    think(world, collision, state, 0.6);
    memory = bot.bot_state;
    assert not mind.camp.camping and memory.ainode == "seek_ltg";
    bot.inventory spawn AdjustInventory(kind="weapon_rocketlauncher", amount=1, capacity=1);
    bot.inventory spawn AdjustInventory(kind="rockets", amount=10, capacity=200);
    think(world, collision, state, 0.7);
    spot = mind.camp.goal;
    assert mind.camp.camping and spot is not None and spot.area == 2 and mind.camp.until > 90000.0;
    assert memory.move_goal is spot and memory.goal_area == 2;
    bot.pos = Vec3(x=128.0, z=26.0);
    crouched = False;
    for i in range(80) {
        think(world, collision, state, 0.1);
        crouched = crouched or bot.crouched;
        assert memory.move_goal is None and memory.view_mode == "roam" and bot.arena_goal is None;
    }
    assert crouched and memory.roam_target is not None;
    mind.camp.until = 0.0;
    think(world, collision, state, 0.2);
    assert not mind.camp.camping;
    top = memory.goals.top();
    assert top is not None and top.item is item and memory.move_goal is top;
    mind.camper = 0.05;
    mind.camp.camp_time = -1000.0;
    think(world, collision, state, 1.0);
    assert not mind.camp.camping;
}

def answering(reply: float) -> BotCharacter;

test "a bot answers what a player says, after reading it, standing while it types" {
    collision = floor_collision();
    state = CombatState(game="q3");
    mind = answering(1.0);
    parts = arena_pair(mind);
    world = parts[0];
    bot = parts[1];
    contest = parts[3];
    human = Player(health=100, pos=Vec3(x=9000.0));
    contest +>:Competes(name="You", human=True):+> human;
    think(world, collision, state, 0.1);
    memory = bot.bot_state;
    tries = 0;
    while not state.messages and tries < 8 {
        tries += 1;
        contest.say(human, "You", "you  are   weird!");
        think(world, collision, state, 0.1);
        assert memory.ainode != "stand";
        think(world, collision, state, 2.0);
        if memory.ainode == "stand" {
            assert memory.talking and not state.messages;
            think(world, collision, state, 2.1);
        }
    }
    assert state.messages == ["Tester^7: ^2How odd of you to say that, You."];
    assert contest.chats[-1].speaker is bot
        and contest.chats[-1].text == "How odd of you to say that, You.";
    think(world, collision, state, 6.0);
    assert len(state.messages) == 1 and not mind.chat_state.console;
}

test "a bot that never replies reads what is said and says nothing" {
    collision = floor_collision();
    state = CombatState(game="q3");
    parts = arena_pair(answering(0.0));
    world = parts[0];
    bot = parts[1];
    contest = parts[3];
    human = Player(health=100, pos=Vec3(x=9000.0));
    contest +>:Competes(name="You", human=True):+> human;
    think(world, collision, state, 0.1);
    for i in range(6) {
        contest.say(human, "You", "how odd");
        think(world, collision, state, 2.5);
    }
    assert not state.messages and bot.bot_state.ainode != "stand";
}
