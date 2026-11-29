import os;

def shoot(app: App, name: str);

def tick(app: App);

with entry {
    os.makedirs(".jac/screenshots/q2hud", exist_ok=True);
    renderer = Renderer();
    renderer.open_window();
    app = App(
        world=World(),
        player=Player(),
        renderer=renderer,
        clock=Clock(),
        save_path=".jac/q2-presentation-save.txt",
    );
    app.load_destination("q2", "base1");
    assert app.hud.ready and app.hud.has_pic("help") and app.hud.has_pic("ch1");
    assert app.hud.has_pic("inventory") and app.hud.has_pic("i_help");
    computer = help_for(app.world);
    computer.primary = "Establish communication\nlink to command ship.";
    computer.secondary = "Locate base installation\nelevator.";
    computer.unread = 2;
    app.simulation_time = 0.85;
    status = app.hud_status();
    assert status.help_unread;
    shoot(app, "q2_help_icon.png");
    app.scripted = Intent(help=True);
    tick(app);
    app.scripted = None;
    assert app.help_open and computer.unread == 0;
    assert not app.hud_status().help_unread;
    shoot(app, "q2_help_computer.png");
    for (kind, amount, capacity) in [
        ("weapon_shotgun", 1, 1),
        ("weapon_machinegun", 1, 1),
        ("weapon_railgun", 1, 1),
        ("shells", 24, 100),
        ("bullets", 150, 200),
        ("slugs", 10, 50),
        ("cells", 75, 200),
        ("grenades", 5, 50),
        ("power_shield", 1, 1),
        ("powerup_quad", 1, 2),
        ("key_data_cd", 1, 1),
    ] {
        app.player.inventory spawn AdjustInventory(kind=kind, amount=amount, capacity=capacity);
    }
    app.player.armor = 50;
    app.player.armor_ratio = 0.6;
    app.scripted = Intent(inventory=True);
    tick(app);
    app.scripted = None;
    assert app.inventory_open and not app.help_open;
    shoot(app, "q2_inventory.png");
    app.scripted = Intent(inventory=True);
    tick(app);
    app.scripted = None;
    assert not app.inventory_open;
    app.player +>:Empowered:+> Powerup(kind="power_shield", remaining=-1.0);
    app.simulation_time = 0.85;
    status = app.hud_status();
    assert status.armor == 75 and status.armor_icon == "i_powershield";
    app.simulation_time = 0.25;
    status = app.hud_status();
    assert status.armor == 50 and status.armor_icon == "";
    app.simulation_time = 0.85;
    app.player spawn Damage(amount=12);
    app.render_frame();
    assert app.view.status_flashes() & 2;
    shoot(app, "q2_power_armor.png");
    app.combat.kills = 12;
    app.begin_stats("bunk1", "start", True, "");
    assert app.stats_wait == 5.0;
    shoot(app, "q2_unit_end.png");
    app.toggle_help();
    shoot(app, "q2_unit_end_help.png");
    renderer.close();
    print("Q2 PRESENTATION SMOKE PASS");
}
