import math;
def camera_at(collision: CollisionMap, middle: Vec3, start: float, reach: float) -> list[Vec3]
    | None;

def shoot(app: App, name: str);

def look(
    app: App, collision: CollisionMap, middle: Vec3, start: float, reach: float, name: str
) -> bool;

def tick_world(app: App, player: Player, contacts: ArenaContactIndex, seconds: float);

with entry {
    renderer = Renderer();
    renderer.open_window();
    world = World();
    level = load_level(world, game_directory("q3"), "q3dm7", "q3");
    populate_pickups(world, level, game_directory("q3"));
    populate_opponents(world, level, game_directory("q3"));
    prepare_arena_links(world, level.collision);
    contest = match_of(world);
    assert contest is not None;
    contest.warmup = 0.0;
    contest.fraglimit = 1000;
    human = spawn_player(level);
    human.god_mode = True;
    app = App(
        world=world, player=human, level=level, renderer=renderer, clock=Clock(), walking=True
    );
    app.renderer.cvars.novis.assign("1");
    app.host.overlay.assign("0");
    join_match(world, human);
    equip_player(human, app.combat, "q3");
    app.quake.upload(level);
    app.models.upload(world);
    app.effects.upload("q3", game_directory("q3"), weapon_effects("q3"));
    app.prepare_presentation();
    assert app.hud.ready and app.hud.has_pic("tab_score") and app.hud.has_pic("font_prop");
    bots = [bot for bot in [world ->:HasOpponent:->][?:Opponent] if bot.arena];
    for bot in bots {
        rig = bot.visual;
        assert isinstance(rig, PlayerRig) and app.hud.has_pic("icon:" + rig.character);
    }
    contacts = ArenaContactIndex();
    tick_world(app, human, contacts, 40.0);
    entries = [edge contest ->:Competes:->];
    entries[0].excellent += 2;
    entries[1].impressive += 1;
    entries[-1].humiliation += 3;
    entries[-1].excellent += 1;
    app.show_scores = True;
    shoot(app, "qp_arena_scoreboard.png");
    app.show_scores = False;

    subject = bots[0];
    for bot in bots {
        if bot.health > 0 {
            subject = bot;
        }
    }
    subject.bot_state.talking = True;
    look(
        app,
        level.collision,
        subject.pos.sub(Vec3(z=subject.eye_height)).add(Vec3(z=24.0)),
        subject.yaw,
        110.0,
        "qp_arena_talk_balloon.png",
    );
    subject.bot_state.talking = False;
    victim = subject;
    victim.inventory spawn AdjustInventory(kind="weapon_railgun", amount=1, capacity=1);
    victim.inventory spawn AdjustInventory(kind="slugs", amount=10, capacity=200);
    victim.shown_weapon = "railgun";
    victim spawn GrantPowerup(kind="quad", duration=30.0);
    victim.armor = 0;
    damage_opponent(
        victim,
        victim.health + 10,
        attacker=bots[-1] if bots[-1] is not victim else bots[0],
        means="railgun",
    );
    tick_world(app, human, contacts, 0.2);
    thrown = [item for item in [world ->:HasPickup:->][?:Pickup] if item.dropped];
    print("THROWN", len(thrown), [in_flight(item) for item in thrown]);
    if thrown {
        look(
            app,
            level.collision,
            thrown[0].pos,
            victim.yaw + math.pi / 2.0,
            140.0,
            "qp_arena_drop_flying.png",
        );
        tick_world(app, human, contacts, 1.5);
        print(
            "LANDED",
            [in_flight(item) for item in thrown],
            [round(item.pos.z, 1) for item in thrown],
        );
        look(
            app,
            level.collision,
            thrown[0].pos,
            victim.yaw + math.pi / 2.0,
            120.0,
            "qp_arena_drop_landed.png",
        );
    }
    tick_world(app, human, contacts, 1.8);
    bodies = [world ->:HasCorpse:->][?:Corpse];
    if bodies {
        body = bodies[-1];
        spot = body.pos.sub(Vec3(z=body.eye_height));
        look(
            app,
            level.collision,
            spot.add(Vec3(z=4.0)),
            body.yaw + math.pi / 3.0,
            110.0,
            "qp_arena_corpse.png",
        );
        assert damage_corpse(world, body, 100);
        tick_world(app, human, contacts, 0.25);
        print("GIBS", len([world ->:HasGib:->][?:Gib]));
        look(
            app,
            level.collision,
            spot.add(Vec3(z=4.0)),
            body.yaw + math.pi / 3.0,
            130.0,
            "qp_arena_gibbed.png",
        );
    }
    app.host.skill.assign("4");
    app.menu.opened = True;
    app.menu.settings_open = True;
    app.menu.setting_selected = 15;
    shoot(app, "qp_arena_skill_menu.png");
    app.menu.opened = False;
    for score in [edge contest ->:Competes:->] {
        if score.human {
            score.frags = contest.fraglimit;
            score.deaths = 0;
            score.impressive = 2;
            score.excellent = 3;
            score.humiliation = 1;
        }
    }
    app.combat.accuracy_shots = 40;
    app.combat.accuracy_hits = 27;
    contest.finished = True;
    app.begin_podium(contest);
    board = app.postgame;
    assert board is not None;
    for bot in bots {
        mind = bot.character;
        if mind is not None {
            mind.chat_start_end_level = 1.0;
            mind.chat_state.last_chat = -1000.0;
        }
    }
    for step in range(3) {
        world spawn BotTactics(
            player=human,
            collision=level.collision,
            state=app.combat,
            rules=app.combat.rules,
            dt=0.1,
            map_name="q3dm7",
            level=level,
            intermission=True,
        );
    }
    app.combat_feedback();
    print("END LINES", app.notify_lines);
    assert [line for line in app.notify_lines if "^7: ^2" in line];
    print("MEDALS", board.medals, board.amounts);
    app.postgame_clock = 2.0;
    board.update(app.postgame_clock);
    shoot(app, "qp_arena_postgame_podium.png");
    app.postgame_clock = 6.5;
    board.update(app.postgame_clock);
    shoot(app, "qp_arena_postgame_awards.png");
    app.postgame_clock = 30.0;
    board.update(app.postgame_clock);
    assert board.phase == 3;
    shoot(app, "qp_arena_postgame_menu.png");
    contest.finished = False;
    lit_bot = bots[0];
    for bot in bots {
        if bot.health > 0 {
            lit_bot = bot;
        }
    }
    middle = lit_bot.pos.sub(Vec3(z=lit_bot.eye_height * 0.5));
    if look(
        app, level.collision, middle, lit_bot.yaw + math.pi / 4.0, 90.0, "qp_arena_bot_lit.png"
    ) {
        lit = level.lighting.sample(lit_bot.pos.sub(Vec3(z=10.0)));
        print(
            "LIGHT at bot",
            round(lit.ambient.x, 3),
            round(lit.ambient.y, 3),
            round(lit.ambient.z, 3),
            "directed",
            round(lit.directed.x, 3),
            round(lit.directed.y, 3),
            round(lit.directed.z, 3),
        );
        level.lighting.grid = None;
        shoot(app, "qp_arena_bot_fullbright.png");
    }
    app.models.close();
    app.effects.close();
    app.quake.close();
    renderer.close();
    print("ARENA SCREENS PASS");
}
