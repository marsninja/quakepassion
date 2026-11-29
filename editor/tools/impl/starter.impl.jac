impl Starter.commands -> list[tuple[str, str, str]] {
    return [
        (
            "ed_starter",
            "ed_starter [name]",
            "make a starter project: a small lit room with a player's start, saved and ready to "
            "play",
        ),
    ];
}

impl Starter.command(host: dyn ToolHost, scene: Scene, args: list[str]) -> bool {
    if args[0] != "ed_starter" {
        return False;
    }
    name = args[1] if len(args) > 1 else "starter";
    if "/" in name or ".." in name or " " in name {
        host.say("ed_starter [name]: one word for the project's folder");
        return True;
    }
    was_open = host.folder("").endswith("/" + name);
    if not was_open {
        host.run(["ed_project", "new", name, "Starter"]);
    }
    if was_open or not host.folder("").endswith("/" + name) {
        host.say(
            "There is a project called "
                + name
                + " already: ed_project open "
                + name
                + ", or ed_starter <another name>",
        );
        return True;
    }
    host.run(["ed_scene", "room"]);
    made = host.scene_now();
    if made is None {
        return True;
    }
    material = "blockout";
    for brush in made.solids() {
        material = brush.sides[0].material;
    }
    for (low, high, walled) in STARTER_BOXES {
        built = made.create_solid(box_sides(low, high, material));
        if built is not None and walled {
            made.clear_selection();
            made.select_solid(built);
            room = made.tie_selection("func_group");
            if room is not None {
                made.clear_selection();
                made.select(room);
                made.set_fields({"_walls": "16", "_group_name": "walls"}, "Maker");
            }
        }
    }
    for (at, reach) in STARTER_LIGHTS {
        lamp = made.create("light", at);
        made.clear_selection();
        made.select(lamp);
        made.set_fields({"light": str(reach)}, "Light");
    }
    made.clear_selection();
    host.run(["ed_light", "on"]);
    host.run(["ed_save"]);
    host.run(["ed_project", "start", "room"]);
    print(
        "studio: starter "
            + name
            + " brushes="
            + str(len(made.solids()))
            + " entities="
            + str(len(made.items()))
            + " in "
            + host.folder(""),
    );
    host.say(
        "A starter project is ready in " + host.folder("") + ": press Play (F5) to walk in it"
    );
    return True;
}

impl Starter.tick(host: dyn ToolHost, dt: float) {}

impl Starter.draw_through(host: dyn ToolHost, scene: Scene) {}

impl Starter.dump_lines(host: dyn ToolHost, scene: Scene) -> list[str] {
    return [];
}

impl Starter.settings_lines(host: dyn ToolHost) -> list[str] {
    return [];
}
