impl mover_note(
    world: World, collision: CollisionMap, leg: Passage, origin: Vec3, grounded: bool
) -> str {
    meshes = [world ->:HasNavMesh:->][?:NavMesh];
    box = mover_box(meshes[0], collision, leg.model) if meshes else None;
    if box is None {
        return "no mover";
    }
    return ("on" if on_mover(collision, box, leg.model, origin) else "off")
        + (" ground " if grounded else " air ")
        + str([int(origin.x), int(origin.y), int(origin.z)])
        + " mover at "
        + str(int(bob_position(box, leg.axis)))
        + " of "
        + str(int(leg.near))
        + ".."
        + str(int(leg.far))
        + " top "
        + str(int(box.maxs.z));
}

impl idle_items(world: World, bot: Opponent) -> str {
    meshes = [world ->:HasNavMesh:->][?:NavMesh];
    stores = [world ->:HasBotItems:->][?:BotItems];
    mind = bot.character;
    if not meshes or not stores or mind is None {
        return "no items";
    }
    mesh = meshes[0];
    memory = bot.bot_state;
    origin = bot.pos.sub(Vec3(z=bot.eye_height));
    area = mesh.locate(origin);
    total = 0;
    placed = 0;
    wanted = 0;
    reachable = 0;
    both = 0;
    free = 0;
    for item in [stores[0] ->:HasLevelItem:->][?:LevelItem] {
        total += 1;
        if not item.linked or item.goal_area == 0 {
            continue;
        }
        placed += 1;
        number = mind.item_numbers.get(item.info.classname, -1);
        weight = mind.item_weights.undecided(memory.inventory, number, memory.dice)
            if number >= 0
            else 0.0;
        t = area_travel_time(mesh, area, origin, item.goal_area, memory.travel_flags);
        if weight > 0.0 {
            wanted += 1;
        }
        if t > 0 {
            reachable += 1;
        }
        if weight > 0.0 and t > 0 {
            both += 1;
            if memory.goals.avoid_time(item.number, stores[0].clock) - float(t) * 0.009 <= 0.0 {
                free += 1;
            }
        }
    }
    ways = [(leg.kind, leg.target) for leg in [mesh.areas[area] ->:Exits:->][?:Passage]];
    return "ways out (travel type, area) "
        + str(ways)
        + " travel flags "
        + str(memory.travel_flags)
        + " last area "
        + str(memory.goals.last_area)
        + " items "
        + str(total)
        + " placed "
        + str(placed)
        + " wanted "
        + str(wanted)
        + " reachable "
        + str(reachable)
        + " both "
        + str(both)
        + " not avoided "
        + str(free);
}

impl level_items(world: World) -> str {
    stores = [world ->:HasBotItems:->][?:BotItems];
    known = 0;
    if stores {
        for item in [stores[0] ->:HasLevelItem:->][?:LevelItem] {
            if item.goal_area != 0 {
                known += 1;
            }
        }
    }
    return str(known) + " of " + str(len([world ->:HasPickup:->][?:Pickup]));
}

impl idle_area(world: World, origin: Vec3) -> str {
    meshes = [world ->:HasNavMesh:->][?:NavMesh];
    if not meshes {
        return "no AAS";
    }
    area = meshes[0].locate(origin);
    return str(area) + " with " + str(meshes[0].aas.areas[area].reach_count) + " reachabilities";
}

impl ladder_names -> list[str] {
    library = AssetLibrary(game="q3");
    names: list[str] = [];
    try {
        library.open(game_directory("q3"));
        for arena in ladder(load_arenas(library)) {
            names.append(arena.map);
        }
    } finally {
        library.close();
    }
    return names;
}

impl bot_frags(contest: ArenaMatch) -> int {
    total = 0;
    for row in standings(contest) {
        if not row.human {
            total += row.frags;
        }
    }
    return total;
}

impl next_arena_name(names: list[str], name: str) -> str {
    for i in range(len(names) - 1) {
        if names[i] == name {
            return names[i + 1];
        }
    }
    return "";
}
