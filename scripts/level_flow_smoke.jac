import os;

def tick(app: App);

def shoot(app: App, name: str);
def enter_exit(app: App);

with entry {
    os.makedirs(".jac/screenshots/flow", exist_ok=True);
    renderer = Renderer();
    renderer.open_window();
    app = App(
        world=World(),
        player=Player(),
        renderer=renderer,
        clock=Clock(),
        save_path=".jac/level-flow-save.txt",
    );
    app.load_destination("q1", "e1m7");
    assert app.level.name == "e1m7" and app.walking;
    assert app.total_monsters > 0 and app.entry_save;
    app.combat.kills = 3;
    app.show_scores = True;
    app.simulation_time = 125.0;
    app.render_frame();
    shoot(app, "q1_solo_scoreboard.png");
    enter_exit(app);
    tick(app);
    assert app.stats_screen and app.pending_map == "start" and app.pending_text;
    shoot(app, "q1_intermission.png");
    app.scripted = Intent(fire=True);
    tick(app);
    assert app.stats_screen;
    app.stats_wait = 0.0;
    tick(app);
    assert not app.stats_screen and app.intermission_text;
    shoot(app, "q1_episode_text.png");
    tick(app);
    app.scripted = None;
    assert app.level.name == "start";
    print("FLOW Q1 e1m7 -> stats -> text -> start");
    app.load_destination("q1", "e1m1");
    app.player.inventory spawn AdjustInventory(kind="nails", amount=57, capacity=200);
    app.player.health = 83;
    app.record_entry();
    nails = quantity(app.player.inventory, "nails");
    app.player.inventory spawn AdjustInventory(kind="nails", amount=-nails);
    app.player.health = 0;
    app.restart_level();
    assert app.level.name == "e1m1";
    assert app.player.health == 83 and quantity(app.player.inventory, "nails") == nails;
    print("FLOW Q1 restart keeps", nails, "nails and 83 health");
    app.load_destination("q2", "base1");
    app.player.inventory spawn AdjustInventory(kind="key_data_cd", amount=1);
    app.player.inventory spawn AdjustInventory(kind="unit_flags", amount=3, capacity=255);
    app.record_entry();
    app.player.inventory spawn AdjustInventory(kind="key_data_cd", amount=-1);
    app.player.health = 0;
    app.restart_level();
    assert quantity(app.player.inventory, "key_data_cd") == 1;
    assert quantity(app.player.inventory, "unit_flags") == 3;
    print("FLOW Q2 restart keeps the data CD and unit flags");
    app.help_open = True;
    shoot(app, "q2_help_computer.png");
    app.help_open = False;
    app.begin_stats("bunk1", "start", True, "");
    shoot(app, "q2_unit_stats.png");
    app.stats_wait = 0.0;
    app.finish_stats();
    assert app.level.name == "bunk1";
    assert quantity(app.player.inventory, "key_data_cd") == 1;
    assert quantity(app.player.inventory, "unit_flags") == 0;
    print("FLOW Q2 unit exit keeps keys and clears unit flags");
    renderer.close();
    print("LEVEL FLOW SMOKE PASS");
}
