impl Makers.commands -> list[tuple[str, str, str]] {
    return [
        (
            "ed_maker",
            "ed_maker [hollow <thickness> | walls <thickness> | arch <count> [thickness] | off]",
            "have the selected group (or the selected brushes, as a new group) built as shells of "
            "walls, as walls alone or as arches, the brushes themselves kept as they are",
        ),
    ];
}

impl Makers.command(host: dyn ToolHost, scene: Scene, args: list[str]) -> bool {
    if args[0] != "ed_maker" {
        return False;
    }
    how = args[1] if len(args) > 1 else "";
    if not how {
        count = 0;
        for item in scene.items() {
            if makes(item.fields) {
                said = " ".join([
                    key + "=" + item.fields[key].replace(" ", ",")
                    for key in MAKER_KEYS
                    if key in item.fields
                ]);
                print(
                    "studio: maker #"
                        + str(item.serial)
                        + " "
                        + said
                        + " brushes="
                        + str(len(scene.solids_of(item))),
                );
                count += 1;
            }
        }
        print("studio: makers " + str(count));
        host.say(
            str(count) + (" maker" if count == 1 else " makers") + " in the scene"
                if count > 0
                else "No makers: ed_maker hollow|walls|arch <number> on a group",
        );
        return True;
    }
    numbers: list[str] = [];
    for word in args[2:] {
        try {
            float(word);
            numbers.append(word);
        } except ValueError {
            break;
        }
    }
    if how not in ["hollow", "walls", "arch", "off"]
        or (how != "off" and (len(numbers) == 0 or float(numbers[0]) <= 0.0))
    {
        host.say(
            "ed_maker [hollow <thickness> | walls <thickness> | arch <count> [thickness] | off]"
        );
        return True;
    }
    groups: list[Item] = [
        item
        for item in scene.selection()
        if len(scene.solids_of(item)) > 0 and item.classname() != "worldspawn"
    ];
    if len(groups) == 0 and len(scene.selected_solids()) > 0 and how != "off" {
        made = scene.tie_selection("func_group");
        if made is not None {
            groups = [made];
        }
    }
    if len(groups) == 0 {
        host.say("Select the group to make something of, or the brushes for a new one");
        return True;
    }
    scene.clear_selection();
    for item in groups {
        scene.select(item, add=True);
    }
    change: dict[str, str | None] = {};
    for key in MAKER_KEYS {
        change[key] = " ".join(numbers[:2] if how == "arch" else numbers[:1])
            if key == "_" + how
            else None;
    }
    if not scene.set_fields(change, "Maker") {
        host.say("They are so already");
        return True;
    }
    print("studio: maker " + how + " " + " ".join(numbers[:2]) + " groups=" + str(len(groups)));
    host.say(
        str(len(groups))
            + (" group is" if len(groups) == 1 else " groups are")
            + " built as "
            + {
                "hollow": "shells of walls",
                "walls": "walls alone",
                "arch": "arches",
                "off": "they are",
            }[how],
    );
    return True;
}

impl Makers.tick(host: dyn ToolHost, dt: float) {}

impl Makers.draw_through(host: dyn ToolHost, scene: Scene) {}

impl Makers.dump_lines(host: dyn ToolHost, scene: Scene) -> list[str] {
    return [];
}

impl Makers.settings_lines(host: dyn ToolHost) -> list[str] {
    return [];
}
