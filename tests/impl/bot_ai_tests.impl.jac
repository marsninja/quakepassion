impl tester -> BotCharacter {
    return BotCharacter(
        name="Tester",
        attack_skill=0.9,
        weapon_jumping=0.75,
        item_weights=read_weight_config(precompile("i.c", {"i.c": ITEM_WEIGHTS})),
        item_numbers={"item_armor_body": 0, "item_health": 1},
        weapon_weights=read_weight_config(precompile("w.c", {"w.c": WEAPON_WEIGHTS})),
        weapon_numbers={2: 0, 5: 1},
        chats=read_initial_chat(precompile("t.c", {"t.c": CHATS}), "tester"),
        chat_kill=1.0,
        chat_death=1.0,
        chat_insult=0.5,
    );
}

impl pickup(classname: str, kind: str, x: float) -> Pickup {
    return Pickup(
        pos=Vec3(x=x, z=0.0),
        rule=PickupRule(kind=kind, amount=25, capacity=200, model="", classname=classname),
    );
}

impl arena_pair(mind: BotCharacter) -> tuple[World, Opponent, Opponent, ArenaMatch] {
    world = World();
    bot = Opponent(
        arena=True, health=100, pos=Vec3(z=26.0), eye_height=26.0, grounded=True, character=mind
    );
    rival = Opponent(
        arena=True, health=100, pos=Vec3(x=300.0, z=26.0), eye_height=26.0, grounded=True
    );
    arm_bot(bot);
    world +>:HasOpponent:+> bot;
    world +>:HasOpponent:+> rival;
    contest = ArenaMatch();
    world +>:HasMatch:+> contest;
    contest +>:Competes(name="Tester"):+> bot;
    contest +>:Competes(name="Mr Rival"):+> rival;
    return (world, bot, rival, contest);
}

impl floor_collision -> CollisionMap {
    collision = CollisionMap();
    collision.add_box(
        Vec3(x=-2000.0, y=-2000.0, z=-64.0), Vec3(x=2000.0, y=2000.0, z=0.0), Vec3(), Vec3(), Vec3()
    );
    collision.reindex();
    return collision;
}

impl think(world: World, collision: CollisionMap, state: CombatState, seconds: float) {
    rules = weapon_rules("q3");
    steps = int(seconds / 0.1 + 0.5);
    for i in range(steps) {
        world spawn BotTactics(
            player=Player(health=0, pos=Vec3(x=9000.0)),
            collision=collision,
            state=state,
            rules=rules,
            dt=0.1,
        );
    }
}

impl strip_world(world: World) -> LevelItem {
    walks = [(i, i + 1, TRAVEL_WALK) for i in range(1, 8)] + [
        (i + 1, i, TRAVEL_WALK)
        for i in range(1, 8)
    ];
    mesh = build_navmesh(world, strip_aas(8, walks));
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
    armor = pickup("item_armor_body", "armor", 512.0);
    world +>:HasPickup:+> armor;
    item = add_level_item(items, armor, mesh, CollisionMap(), 0);
    assert item is not None;
    item.linked = True;
    mesh.times_to(item.goal_area);
    return item;
}

impl pool_level -> Level {
    water = CollisionMap(hull_mins=Vec3(), hull_maxs=Vec3());
    water.add_box(
        Vec3(x=-2000.0, y=-2000.0, z=-400.0),
        Vec3(x=2000.0, y=2000.0, z=-40.0),
        Vec3(),
        Vec3(),
        Vec3(),
    );
    water.reindex();
    space = LiquidSpace();
    space +>:HasLiquid:+> LiquidVolume(kind=1, volume=water);
    return Level(active=True, bsp=Bsp(game="q3"), liquids=space);
}

impl wet_think(
    world: World, level: Level, collision: CollisionMap, state: CombatState, seconds: float
) {
    rules = weapon_rules("q3");
    for i in range(int(seconds / 0.1 + 0.5)) {
        world spawn ImmerseBots(level=level, dt=0.1);
        world spawn BotTactics(
            player=Player(health=0, pos=Vec3(x=9000.0)),
            collision=collision,
            state=state,
            rules=rules,
            dt=0.1,
            level=level,
        );
    }
}

impl answering(reply: float) -> BotCharacter {
    mind = tester();
    mind.chat_reply = reply;
    mind.reply_chats = read_reply_chats(
        precompile(
            "r.c",
            {"r.c": "[\"weird\", \"odd\"] = 5 { \"How odd of you to say that, \", 7, \".\"; }"},
        ),
    );
    mind.match_templates = [
        MatchTemplate(
            context=128,
            kind=200,
            pieces=[
                MatchPiece(variable=0),
                MatchPiece(strings=[CHAT_EC + ": "]),
                MatchPiece(variable=2),
            ],
        ),
    ];
    return mind;
}
