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

impl walk_ladder -> list[str] {
    renderer = Renderer();
    renderer.open_window();
    app = App(world=World(), player=Player(), renderer=renderer, clock=Clock(), smoke=True);
    app.host.overlay.assign("0");
    names = ladder_names();
    only = os.getenv("QP_LADDER_ONLY", "");
    if only {
        names = [name for name in names if name in only.split(",")];
    }
    frames = int(float(os.getenv("QP_SECONDS", "20")) * 60.0);
    app.fixed_dt = float(os.getenv("QP_WALK_DT", str(1.0 / 60.0)));
    problems: list[str] = [];
    app.load_destination("q3", names[0]);
    if not app.audio.ready {
        app.audio.open("q3", game_directory("q3"));
    }
    app.audio.volume.assign("0");
    app.smoke = False;
    app.walking = True;
    for name in names {
        try {
            app.load_destination("q3", name);
        } except Exception as error {
            problems.append(name + ": load failed: " + str(error));
            print("LADDER", name, "LOAD FAILED", error);
            continue;
        }
        if app.level.name != name {
            problems.append(name + ": did not load");
            continue;
        }
        app.player.god_mode = True;
        app.skip_time = True;
        contest = match_of(app.world);
        if contest is None {
            problems.append(name + ": no match");
            continue;
        }
        contest.warmup = 0.0;
        bots = [app.world ->:HasOpponent:->][?:Opponent];
        starts: list[Vec3] = [bot.pos.add(Vec3()) for bot in bots];
        travelled: list[float] = [0.0 for bot in bots];
        times: list[float] = [];
        alive: list[bool] = [bot.health > 0 for bot in bots];
        nodes: list[dict[str, int]] = [{} for bot in bots];
        stood: list[Vec3] = [bot.pos.add(Vec3()) for bot in bots];
        doing: list[int] = [0 for bot in bots];
        leaving: list[Vec3] = [Vec3() for bot in bots];
        hurt: list[int] = [0 for bot in bots];
        stood_health: list[int] = [bot.health for bot in bots];
        moving: list[str] = ["" for bot in bots];
        airborne: list[bool] = [False for bot in bots];
        waited: list[int] = [0 for bot in bots];
        rides: list[list[str]] = [[] for bot in bots];
        aimless: list[int] = [0 for bot in bots];
        for i in range(frames) {
            started = time.time();
            app.step();
            times.append((time.time() - started) * 1000.0);
            for j in range(len(bots)) {
                bot = bots[j];
                memory = bot.bot_state;
                state = memory.ainode;
                nodes[j][state] = nodes[j].get(state, 0) + 1;
                leg = memory.route.passages[0] if memory.route.passages else None;
                if bot.grounded and bot.health > 0 {
                    stood[j] = bot.pos.sub(Vec3(z=bot.eye_height));
                    doing[j] = -1 if bot.fighting else (leg.kind if leg is not None else 0);
                    stood_health[j] = bot.health;
                    airborne[j] = False;
                    detour = memory.detour;
                    moving[j] = state
                        + " steering "
                        + str([round(bot.steering.x, 2), round(bot.steering.y, 2)])
                        + " travel "
                        + str([
                            round(memory.travel.direction.x, 2),
                            round(memory.travel.direction.y, 2),
                        ])
                        + " at "
                        + str(int(memory.travel.speed))
                        + (
                            " sidestep " + str([round(detour.x, 2), round(detour.y, 2)])
                                if detour is not None
                                else ""
                        )
                        + " route "
                        + str([len(bot.route), len(bot.route_areas), len(memory.route.points)])
                        + " speed "
                        + str(int(Vec3(x=bot.velocity.x, y=bot.velocity.y).length()));
                } elif bot.health > 0 and not airborne[j] {
                    airborne[j] = True;
                    leaving[j] = bot.velocity.add(Vec3());
                    hurt[j] = stood_health[j] - bot.health;
                }
                if memory.travel.waiting {
                    waited[j] += 1;
                }
                if leg is not None and leg.model > 0 and bot.health > 0 and i % 10 == 0 {
                    rides[j].append(
                        mover_note(
                            app.world,
                            app.level.collision,
                            leg,
                            bot.pos.sub(Vec3(z=bot.eye_height)),
                            bot.grounded,
                        ),
                    );
                    if len(rides[j]) > 6 {
                        rides[j].pop(0);
                    }
                }
                if bot.arena_goal is None and not bot.fighting {
                    aimless[j] += 1;
                }
                if alive[j] and bot.health <= 0 {
                    killer = bot.killer;
                    feet = bot.pos.sub(Vec3(z=bot.eye_height));
                    print(
                        "LADDER",
                        name,
                        "death",
                        competitor_name(contest, bot),
                        "at",
                        round(float(i) / 60.0, 1),
                        "s means",
                        bot.death_means or "none",
                        "by",
                        (competitor_name(contest, killer) or "the player")
                            if killer is not None
                            else "the world",
                        "at",
                        [int(feet.x), int(feet.y), int(feet.z)],
                        "velocity",
                        [int(bot.velocity.x), int(bot.velocity.y), int(bot.velocity.z)],
                        "node",
                        state,
                        "weapon",
                        bot.weapon_slot,
                        "last stood at",
                        [int(stood[j].x), int(stood[j].y), int(stood[j].z)],
                        "doing",
                        doing[j],
                        "left the ground at",
                        [int(leaving[j].x), int(leaving[j].y), int(leaving[j].z)],
                        "having lost",
                        hurt[j],
                        "health;",
                        moving[j],
                        "leg from",
                        [int(leg.start.x), int(leg.start.y), int(leg.start.z)]
                            if leg is not None
                            else [],
                        "to",
                        [int(leg.finish.x), int(leg.finish.y), int(leg.finish.z)]
                            if leg is not None
                            else [],
                        "on the mover",
                        rides[j],
                    );
                }
                alive[j] = bot.health > 0;
            }
            if i % 30 == 29 {
                for j in range(len(bots)) {
                    travelled[j] += bots[j].pos.sub(starts[j]).length();
                    starts[j] = bots[j].pos.add(Vec3());
                }
            }
        }
        ordered = sorted(times);
        median = ordered[len(ordered) // 2];
        worst = ordered[-1];
        frags = bot_frags(contest);
        idle = len([d for d in travelled if d < 64.0]);
        for j in range(len(bots)) {
            mind = bots[j].character;
            if travelled[j] < 64.0 and mind is not None {
                print(
                    "LADDER",
                    name,
                    "idle",
                    competitor_name(contest, bots[j]),
                    "moved",
                    int(travelled[j]),
                    "nodes",
                    nodes[j],
                    "attack skill",
                    mind.attack_skill,
                    "jumper",
                    mind.jumper,
                    "croucher",
                    mind.croucher,
                    "weapon",
                    bots[j].weapon_slot,
                    "health",
                    bots[j].health,
                    "frames waiting for a mover",
                    waited[j],
                    "frames with no goal",
                    aimless[j],
                    "leg",
                    doing[j],
                    "at",
                    [int(stood[j].x), int(stood[j].y), int(stood[j].z)],
                    "area",
                    idle_area(app.world, stood[j]),
                    idle_items(app.world, bots[j]),
                );
            }
        }
        print(
            "LADDER",
            name,
            "bots",
            len(bots),
            "median ms",
            round(median, 1),
            "worst ms",
            round(worst, 1),
            "bot frags",
            frags,
            "idle bots",
            idle,
            "level items",
            level_items(app.world),
        );
        if median > 25.0 {
            problems.append(name + ": median frame " + str(round(median, 1)) + " ms");
        }
        if bots and idle == len(bots) {
            problems.append(name + ": no bot moved");
        }
        for score in [edge contest ->:Competes:->] {
            if score.human {
                score.frags = contest.fraglimit;
            }
        }
        how = "by frag";
        for i in range(frames) {
            app.step();
            if app.postgame is not None {
                break;
            }
        }
        if app.postgame is None {
            how = "forced";
            contest.finished = True;
            app.begin_podium(contest);
        }
        if app.postgame is None {
            problems.append(name + ": no postgame");
            continue;
        }
        expected = next_arena_name(names, name);
        app.finish_arena(contest);
        print("LADDER", name, "ended", how, "-> next", app.level.name, "(expected", expected + ")");
        if expected and app.level.name != expected {
            problems.append(name + ": left for " + app.level.name + ", expected " + expected);
        }
    }
    print("LADDER PROBLEMS", len(problems));
    for problem in problems {
        print("LADDER PROBLEM", problem);
    }
    renderer.close();
    return problems;
}
