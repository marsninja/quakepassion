impl path_of(items: list[Item], begun: list[Item]) -> list[Item] {
    named: dict[str, list[Item]] = {};
    aiming: dict[str, list[Item]] = {};
    for item in items {
        if item.origin() is None {
            continue;
        }
        name = item.fields.get("targetname", "");
        if name {
            if name not in named {
                named[name] = [];
            }
            named[name].append(item);
        }
        aim = item.fields.get("target", "");
        if aim {
            if aim not in aiming {
                aiming[aim] = [];
            }
            aiming[aim].append(item);
        }
    }
    found: list[Item] = [];
    waiting = [item for item in begun if item.origin() is not None];
    while len(waiting) > 0 {
        item = waiting.pop(0);
        if item in found {
            continue;
        }
        found.append(item);
        for other in named.get(item.fields.get("target", ""), []) {
            if other not in found {
                waiting.append(other);
            }
        }
        for other in aiming.get(item.fields.get("targetname", ""), []) {
            if other not in found {
                waiting.append(other);
            }
        }
    }
    return found;
}

impl Paths.commands -> list[tuple[str, str, str]] {
    return [
        (
            "ed_path",
            "ed_path [pick] | move <dx> <dy> <dz>",
            "the whole path a selected corner belongs to: pick every corner of it, or move them "
            "all together",
        ),
    ];
}

impl Paths.command(host: dyn ToolHost, scene: Scene, args: list[str]) -> bool {
    if args[0] != "ed_path" {
        return False;
    }
    how = args[1] if len(args) > 1 else "pick";
    chosen = scene.selection();
    if how not in ["pick", "move"] {
        host.say("ed_path [pick] | move <dx> <dy> <dz>");
        return True;
    }
    whole = path_of(scene.items(), chosen);
    if len(whole) < 2 {
        host.say("Select a corner of a path: an entity with a target, or one that is a target");
        return True;
    }
    moved_by = Vec3();
    if how == "move" {
        try {
            moved_by = Vec3(x=float(args[2]), y=float(args[3]), z=float(args[4]));
        } except (ValueError, IndexError) {
            host.say("ed_path move <dx> <dy> <dz>");
            return True;
        }
    }
    scene.clear_selection();
    for item in whole {
        scene.select(item, add=True);
    }
    if how == "move" and not scene.shift_selection(moved_by, True) {
        host.say("The path did not move");
        return True;
    }
    print(
        "studio: path corners="
            + str(len(whole))
            + (
                " moved="
                    + str(int(moved_by.x))
                    + ","
                    + str(int(moved_by.y))
                    + ","
                    + str(int(moved_by.z))
                    if how == "move"
                    else ""
            ),
    );
    host.say(
        str(len(whole))
            + " corners of the path "
            + ("moved together" if how == "move" else "picked"),
    );
    return True;
}

impl Paths.tick(host: dyn ToolHost, dt: float) {}

impl Paths.draw_through(host: dyn ToolHost, scene: Scene) {}

impl Paths.dump_lines(host: dyn ToolHost, scene: Scene) -> list[str] {
    return [];
}

impl Paths.settings_lines(host: dyn ToolHost) -> list[str] {
    return [];
}
