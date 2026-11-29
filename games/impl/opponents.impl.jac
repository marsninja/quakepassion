impl named_frame(known: list[str], name: str, result: list[int]) -> int {
    found = -1;
    for i in range(len(known)) {
        if known[i] == name and (found < 0 or (result and i == result[-1] + 1)) {
            found = i;
        }
    }
    return found;
}

impl frame_indices(
    frames: list[AnimationFrame], names: list[str], path: str, label: str
) -> list[int] {
    known = [frame.name for frame in frames];
    result: list[int] = [];
    for name in names {
        found = named_frame(known, name, result);
        if found < 0 {
            raise ValueError("Missing " + label + " frame: " + path + ":" + name);
        }
        result.append(found);
    }
    return result;
}

impl gait_indices(frames: list[AnimationFrame], gait: Gait, path: str, label: str) -> list[int] {
    if gait.steps and len(gait.steps) != len(gait.frames) {
        raise ValueError("Mismatched " + label + " distances: " + path);
    }
    return frame_indices(frames, gait.frames, path, label);
}

impl reaction_indices(
    frames: list[AnimationFrame], sequence: Reaction, path: str, label: str
) -> list[int] {
    if sequence.steps and len(sequence.steps) != len(sequence.frames) {
        raise ValueError("Mismatched " + label + " distances: " + path + ":" + sequence.name);
    }
    return frame_indices(frames, sequence.frames, path, label);
}

impl link_reactions(enemy: Opponent, frames: list[AnimationFrame], rule: OpponentRule, path: str) {
    enemy.pain_animations = [
        reaction_indices(frames, sequence, path, "pain")
        for sequence in rule.pains
    ];
    enemy.death_animations = [
        reaction_indices(frames, sequence, path, "death")
        for sequence in rule.deaths
    ];
    if enemy.death_animations {
        enemy.death_animation = enemy.death_animations[0];
    }
    if rule.knockdown.frames {
        enemy.knockdown_animation = reaction_indices(frames, rule.knockdown, path, "knockdown");
    }
}

impl register_reaction_sounds(world: World, enemy: Opponent, rule: OpponentRule) {
    for pain_sound in rule.pain_sounds {
        register_speaker(world, enemy, pain_sound);
    }
    register_speaker(world, enemy, rule.death_sound);
    for sequence in rule.pains + rule.deaths + [rule.knockdown] {
        for event in sequence.events {
            for path in event.sounds {
                register_speaker(world, enemy, path);
            }
        }
        register_speaker(world, enemy, sequence.sound);
    }
}

impl register_speaker(world: World, enemy: Opponent, path: str) -> Speaker | None {
    if not path {
        return None;
    }
    for i in range(len(enemy.speaker_paths)) {
        if enemy.speaker_paths[i] == path {
            return enemy.speakers[i];
        }
    }
    speaker = Speaker(path=enemy.sound_prefix + path, origin=enemy.pos.add(Vec3()));
    world +>:HasSpeaker:+> speaker;
    enemy.speakers.append(speaker);
    enemy.speaker_paths.append(path);
    return speaker;
}

impl populate_finale(world: World, level: Level, directory: str) -> int {
    trains = [world ->:HasTeleportTrain:->][?:TeleportTrain];
    if not trains {
        return 0;
    }
    catalog = AssetCatalog(game=level.bsp.game, directory=directory);
    try {
        loaded = catalog.model("q1:progs/teleport.mdl");
        resource = ModelResource(
            name="q1:progs/teleport.mdl", model=loaded.model, skins=loaded.skins
        );
        world +>:HasModelResource:+> resource;
        for train in trains {
            train.visual = attach_model(train, resource);
            move_to_area(train, level.areas[level.locate(train.pos)]);
        }
    } finally {
        catalog.close();
    }
    return len(trains);
}

impl prepare_arena(
    world: World, level: Level, library: AssetLibrary, roster: list[BotInfo], botfiles: BotFiles
) -> ArenaMatch {
    for entity in level.bsp.entities {
        fields = entity.fields;
        if fields.get("classname", "") != "info_player_deathmatch" {
            continue;
        }
        parts = fields.get("origin", "0 0 0").split();
        if len(parts) != 3 {
            raise ValueError("Invalid spawn origin");
        }
        world +>:HasSpawn:+> SpawnPoint(
            pos=Vec3(x=float(parts[0]), y=float(parts[1]), z=float(parts[2])),
            yaw=atof(fields.get("angle", "0")) * math.pi / 180.0,
        );
    }
    arena = find_arena(load_arenas(library), level.name);
    bots = load_bots(library);
    names = arena.bots if arena is not None and arena.bots else ["sarge", "grunt", "major"];
    for name in names {
        roster.append(find_bot(bots, name));
    }
    aas_path = "maps/" + level.name + ".aas";
    if library.exists(aas_path) {
        shipped = parse_aas(library.read(aas_path));
        mesh = build_navmesh(world, graph_aas(graph_from_aas(shipped, level), shipped), level.bsp);
        known = BotItems(infos=botfiles.item_config());
        world +>:HasBotItems:+> known;
        init_camp_spots(known, mesh, level.bsp.entities);
    }
    contest = ArenaMatch(
        fraglimit=arena.fraglimit if arena is not None else 20,
        timelimit=arena.timelimit if arena is not None else 0,
        title=arena.longname if arena is not None else level.name,
        warmup=4.0,
    );
    world +>:HasMatch:+> contest;
    return contest;
}

impl arena_entities(world: World, roster: list[BotInfo], player_start: Vec3) -> list[MapEntity] {
    placed: list[Vec3] = [player_start];
    result: list[MapEntity] = [];
    for index in range(len(roster)) {
        choice = world spawn ChooseSpawn(avoid=placed, seed=1 + index * 7919);
        spot = choice.pick();
        if spot is None {
            break;
        }
        placed.append(spot.pos);
        result.append(
            MapEntity(
                fields={
                    "classname": "arena_bot",
                    "origin": str(spot.pos.x) + " " + str(spot.pos.y) + " " + str(spot.pos.z),
                    "angle": str(spot.yaw * 180.0 / math.pi),
                    "bot": str(index),
                },
            ),
        );
    }
    return result;
}

impl attach_leaving(
    world: World,
    level: Level,
    enemy: Opponent,
    frames: list[AnimationFrame],
    resource: ModelResource,
    path: str,
) {
    for sequence in enemy.rule.deaths {
        for event in sequence.events {
            leaves = event.leaves;
            if leaves is None or [enemy ->:Sheds:->] {
                continue;
            }
            spot = enemy.pos.add(enemy.visual.offset);
            figure = Fixture(
                pos=spot,
                yaw=enemy.yaw,
                frames=frame_indices(frames, leaves.frames, path, "leaving"),
            );
            figure.visual = attach_model(figure, resource);
            figure.visual.first = figure.frames[0];
            figure.visual.second = figure.frames[0];
            figure.visual.visible = False;
            move_to_area(figure, level.areas[level.locate(spot)]);
            world +>:HasFixture:+> figure;
            enemy +>:Sheds:+> figure;
            if leaves.sound {
                hum = Speaker(
                    path=leaves.sound, origin=spot.add(Vec3()), attenuation=3.0, looping=True
                );
                world +>:HasSpeaker:+> hum;
                figure +>:Hums:+> hum;
            }
        }
    }
}

impl successor_body(enemy: Opponent, follower: OpponentRule, kind: str, seed: int) -> Opponent {
    return Opponent(
        pos=enemy.pos.add(Vec3()),
        eye_height=enemy.eye_height,
        dormant=True,
        home=enemy.pos.add(Vec3()),
        shot_random=seed,
        rule=follower,
        health=follower.health,
        max_health=follower.health,
        yaw=enemy.yaw,
        game=enemy.game,
        kind=kind,
        skill=enemy.skill,
        own_hull=enemy.own_hull,
    );
}

impl populate_opponents(world: World, level: Level, directory: str) -> int {
    catalog = AssetCatalog(game=level.bsp.game, directory=directory);
    resources: dict[str, ModelResource] = {};
    rigs: dict[str, CharacterRig] = {};
    kits: dict[str, WeaponKit] = {};
    corners: dict[str, TrackPoint] = {};
    for corner in [world ->:HasTrack:->][?:TrackPoint] {
        if corner.name not in corners {
            corners[corner.name] = corner;
        }
    }
    count = 0;
    player_start = spawn_player(level).pos;
    entities = level.bsp.entities;
    roster: list[BotInfo] = [];
    contest: ArenaMatch | None = None;
    botfiles: BotFiles | None = None;
    try {
        if level.bsp.game == "q3" {
            botfiles = BotFiles(library=catalog.source("q3"));
            contest = prepare_arena(world, level, catalog.source("q3"), roster, botfiles);
            entities = entities + arena_entities(world, roster, player_start);
        }
        for entity_index in range(len(entities)) {
            entity = entities[entity_index];
            fields = entity.fields;
            if level.bsp.game == "q2"
                and fields.get("classname", "") == "target_spawner"
                and fields.get("target", "").startswith("monster_")
            {
                fields = {
                    "classname": fields["target"],
                    "origin": fields.get("origin", "0 0 0"),
                    "angle": fields.get("angle", "0"),
                    "spawnflags": "2",
                };
            }
            source = fields.get("asset_game", level.bsp.game);
            kind = fields.get("classname", "");
            flags = atoi(fields.get("spawnflags", "0"));
            path = "";
            arena = source == "q3";
            rule = OpponentRule(damage=6, speed=320.0);
            bot = BotInfo(name="Sarge");
            if arena {
                if kind == "arena_bot" {
                    bot = roster[atoi(fields.get("bot", "0"))];
                } elif level.bsp.game == "q3" or kind != "info_player_deathmatch" {
                    continue;
                }
                path = "models/players/" + bot.model;
            } else {
                definition = enemy_rule(source, kind, flags);
                if definition is None {
                    continue;
                }
                rule = definition;
                path = rule.model;
            }
            parts = fields.get("origin", "0 0 0").split();
            if len(parts) != 3 {
                raise ValueError("Invalid opponent origin");
            }
            origin = Vec3(x=float(parts[0]), y=float(parts[1]), z=float(parts[2]));
            at_corner = source == "q1" and kind in ["misc_explobox", "misc_explobox2"];
            if at_corner {
                origin = origin.add(Vec3(x=16.0, y=16.0));
            }
            position = origin.add(Vec3(z=level.collision.eye_height + (9.0 if arena else 0.0)));
            handicap = bot_handicap(bot_skill(level.skill));
            if arena and position.sub(player_start).length() < 80.0 {
                continue;
            }
            enemy = Opponent(
                pos=position,
                eye_height=level.collision.eye_height,
                dormant=rule.script == "chthon"
                    or (source == "q2" and flags & 2 != 0 and not rule.decoration),
                home=position,
                shot_random=1 + count * 7919,
                arena=level.bsp.game == "q3",
                rule=rule,
                health=handicap + 25 if kind == "arena_bot" else rule.health,
                max_health=handicap if kind == "arena_bot" else rule.health,
                decision_wait=float(count % 12) / 120.0,
                support_wait=float(count % 6) / 120.0,
                yaw=atof(fields.get("angle", "0")) * math.pi / 180.0,
                game=source,
                sound_prefix=source + ":"
                    if level.bsp.game == "passion" and source in ["q1", "q2", "q3"]
                    else "",
                skill=level.skill,
                ambush=source in ["q1", "q2"] and flags & 1 != 0 and kind != "arena_bot",
                kind=kind,
                own_hull=not arena and source == level.bsp.game,
            );
            ensure_profiles(enemy);
            if rule.attack_sound {
                enemy.attack_speaker = register_speaker(world, enemy, rule.attack_sound);
            }
            if rule.melee_sound {
                enemy.melee_speaker = register_speaker(world, enemy, rule.melee_sound);
            }
            for profile in enemy.profiles {
                register_speaker(world, enemy, profile.sound);
                register_speaker(world, enemy, profile.extra_sound);
                register_speaker(world, enemy, profile.alternate_sound);
                register_speaker(world, enemy, profile.hit_sound);
            }
            register_speaker(world, enemy, rule.sight_sound);
            register_speaker(world, enemy, rule.sight_alternate);
            register_reaction_sounds(world, enemy, rule);
            for scripted in rule.sounds {
                register_speaker(world, enemy, scripted);
            }
            idle = register_speaker(world, enemy, rule.idle_sound);
            if idle is not None {
                idle.attenuation = 2.0;
            }
            for signal in [world ->:HasSignal:->][?:Signal] {
                if entity_index in signal.entities {
                    enemy.activation = signal;
                }
            }
            if path and arena {
                key = source + ":" + path + ":" + bot.skin;
                library = catalog.source(source);
                if key not in rigs {
                    rigs[key] = character_rig(library, bot.model, bot.skin);
                }
                kits = weapon_kits(world, library, resources, kits);
                powerup_shells(world, library, resources);
                body = character_body(world, resources, rigs[key], key, count + 1);
                body.offset = Vec3(z=-level.collision.eye_height);
                body.voice = player_voice(library, bot.model);
                body.footsteps = rigs[key].footsteps;
                enemy.visual = body;
                enemy +>:HasVisual:+> body;
                for (weapon, kit) in kits.items() {
                    enemy +>:Arms(key=weapon):+> kit;
                }
                hold_weapon(enemy, "machinegun");
                for sound in rig_sound_paths(body) {
                    if library.exists(sound) {
                        register_speaker(world, enemy, sound);
                    }
                }
                enemy.modeled = True;
            } elif path {
                key = source + ":" + path + ":" + str(rule.skin);
                if key not in resources {
                    library = catalog.source(source);
                    loaded = library.model(path, skin=rule.skin);
                    resource = ModelResource(name=key, model=loaded.model, skins=loaded.skins);
                    resources[key] = resource;
                    world +>:HasModelResource:+> resource;
                }
                enemy.visual = attach_model(enemy, resources[key]);
                if source == "q2" and not arena and not rule.inert and not rule.decoration {
                    hurt_key = source + ":" + path + ":" + str(rule.skin | 1);
                    if hurt_key != key and hurt_key not in resources {
                        try {
                            hurt = catalog.source(source).model(path, skin=rule.skin | 1);
                            resources[hurt_key] = ModelResource(
                                name=hurt_key, model=hurt.model, skins=hurt.skins
                            );
                            world +>:HasModelResource:+> resources[hurt_key];
                        } except ValueError {
                            hurt_key = key;
                        }
                    }
                    if hurt_key != key and hurt_key in resources {
                        enemy +>:Bloodied:+> resources[hurt_key];
                    }
                }
                enemy.visual.offset = Vec3(
                    x=-16.0 if corner else 0.0,
                    y=-16.0 if corner else 0.0,
                    z=-level.collision.eye_height
                        - (0.0 if enemy.own_hull else -24.0 - rule.hull_bottom),
                );
                frames = resources[key].model.surfaces[0].frames;
                pain_family = "";
                death_family = "";
                pain_number = -1;
                death_number = -1;
                walk_family = "";
                walk_number = -1;
                run_family = "";
                run_number = -1;
                stand_family = "";
                stand_number = -1;
                for i in range(len(frames)) {
                    frame_name = frames[i].name;
                    family = frame_name.rstrip("0123456789");
                    suffix = frame_name[len(family):];
                    number = int(suffix) if suffix else 0;
                    if frame_name.startswith("pain") {
                        if not pain_family {
                            pain_family = family;
                            pain_number = number - 1;
                        }
                        if family == pain_family and number == pain_number + 1 {
                            pain_number = number;
                            enemy.pain_animation.append(i);
                        }
                    }
                    if frame_name.startswith("death") {
                        if not death_family {
                            death_family = family;
                            death_number = number - 1;
                        }
                        if family == death_family and number == death_number + 1 {
                            death_number = number;
                            enemy.death_animation.append(i);
                        }
                    }
                    if frame_name.startswith("run") {
                        if not run_family {
                            run_family = family;
                            run_number = number - 1;
                        }
                        if family == run_family and number == run_number + 1 {
                            run_number = number;
                            enemy.animation.append(i);
                        }
                    }
                    if frame_name.startswith("walk") or frame_name.startswith("prowl_") {
                        if not walk_family {
                            walk_family = family;
                            walk_number = number - 1;
                        }
                        if family == walk_family and number == walk_number + 1 {
                            walk_number = number;
                            enemy.walk_animation.append(i);
                        }
                    }
                    if frame_name.startswith("stand") {
                        if not stand_family {
                            stand_family = family;
                            stand_number = number - 1;
                        }
                        if family == stand_family and number == stand_number + 1 {
                            stand_number = number;
                            enemy.idle_animation.append(i);
                        }
                    }
                    if frame_name.startswith("attack")
                        or frame_name.startswith("attak")
                        or frame_name.startswith("shoot")
                    {
                        enemy.attack_animation.append(i);
                    }
                }
                link_reactions(enemy, frames, rule, path);
                if rule.duck_frames {
                    enemy.duck_animation = frame_indices(frames, rule.duck_frames, path, "duck");
                }
                if rule.run.frames {
                    enemy.animation = gait_indices(frames, rule.run, path, "run");
                }
                if rule.walk.frames {
                    enemy.walk_animation = gait_indices(frames, rule.walk, path, "walk");
                }
                enemy.walk_animations = [
                    gait_indices(frames, other, path, "walk")
                    for other in rule.other_walks
                ];
                if rule.idle_frames {
                    enemy.idle_animation = frame_indices(frames, rule.idle_frames, path, "idle");
                }
                if rule.attack_frames {
                    enemy.attack_animation = frame_indices(
                        frames, rule.attack_frames, path, "attack"
                    );
                }
                enemy.melee_animation = frame_indices(frames, rule.melee_frames, path, "melee");
                enemy.alternate_melee_animation = frame_indices(
                    frames, rule.alternate_melee_frames, path, "alternate melee"
                );
                for profile in enemy.profiles {
                    enemy.profile_animations.append(
                        frame_indices(frames, profile.frames, path, profile.name)
                    );
                }
                if not enemy.animation {
                    enemy.animation = enemy.idle_animation;
                }
                attach_leaving(world, level, enemy, frames, resources[key], path);
                enemy.modeled = True;
            }
            if arena {
                if botfiles is None {
                    botfiles = BotFiles(library=catalog.source("q3"));
                }
                files: BotFiles = botfiles;
                enemy.character = load_bot_character(files, bot.aifile, bot_skill(level.skill));
                arm_bot(enemy);
                for path in Q3_FIRE_SOUNDS {
                    register_speaker(world, enemy, path);
                }
            }
            if not arena {
                walk_to = fields.get("target", "");
                if walk_to in corners and not corners[walk_to].combat {
                    enemy +>:Patrols:+> corners[walk_to];
                }
                hold_at = fields.get("combattarget", "");
                if source == "q2" and hold_at in corners and corners[hold_at].combat {
                    enemy +>:Holds:+> corners[hold_at];
                }
            }
            gibs = gib_rule(source, kind);
            if gibs is not None
                and link_gibs(world, enemy, gibs, catalog.source(source), source, resources)
            {
                enemy.gib_rule = gibs;
                register_speaker(world, enemy, gibs.sound);
            }
            if source == "q1" and kind == "monster_oldone" {
                stand_key = "q1:progs/player.mdl:0";
                if stand_key not in resources {
                    stand_in = catalog.source(source).model("progs/player.mdl", 0);
                    resources[stand_key] = ModelResource(
                        name=stand_key, model=stand_in.model, skins=stand_in.skins
                    );
                    world +>:HasModelResource:+> resources[stand_key];
                }
                spot = enemy.pos.sub(Vec3(x=32.0, y=264.0, z=enemy.eye_height));
                figure = Fixture(pos=spot, yaw=math.radians(290.0), frames=[1]);
                figure.visual = attach_model(figure, resources[stand_key]);
                figure.visual.first = 1;
                figure.visual.second = 1;
                figure.visual.visible = False;
                move_to_area(figure, level.areas[level.locate(spot)]);
                world +>:HasFixture:+> figure;
                enemy +>:LeftStanding:+> figure;
            }
            drop = None if arena else monster_drop(source, kind, fields);
            if drop is not None {
                drop_key = source + ":" + drop.model + ":" + str(drop.skin);
                if drop_key not in resources {
                    carried = catalog.source(source).model(drop.model, drop.skin);
                    resources[drop_key] = ModelResource(
                        name=drop_key, model=carried.model, skins=carried.skins
                    );
                    world +>:HasModelResource:+> resources[drop_key];
                }
                dropped = Pickup(rule=drop, pos=position, active=False);
                dropped.visual = attach_model(dropped, resources[drop_key]);
                dropped.visual.spin = item_spin(source, drop, resources[drop_key].model.flags);
                dropped.visual.light_flags = item_light_flags(source);
                dropped.visual.visible = False;
                world +>:HasPickup:+> dropped;
                enemy +>:Drops:+> dropped;
            }
            enemy.visual.visible = not enemy.dormant;
            move_to_area(enemy, level.areas[level.locate(position)]);
            world +>:HasOpponent:+> enemy;
            if arena and contest is not None {
                contest +>:Competes:name=bot.name:+> enemy;
            }
            count += 1;
            if rule.successor {
                follower = enemy_rule(source, rule.successor, 0);
                if follower is None {
                    raise ValueError("Unknown successor: " + rule.successor);
                }
                heir = successor_body(enemy, follower, rule.successor, 1 + count * 7919);
                ensure_profiles(heir);
                for profile in heir.profiles {
                    register_speaker(world, heir, profile.sound);
                    register_speaker(world, heir, profile.extra_sound);
                    register_speaker(world, heir, profile.alternate_sound);
                }
                register_speaker(world, heir, follower.sight_sound);
                register_reaction_sounds(world, heir, follower);
                heir.activation = enemy.activation;
                enemy.activation = Signal();
                enemy.successor = heir;
                heir_key = source + ":" + follower.model + ":" + str(follower.skin);
                if heir_key not in resources {
                    heir_loaded = catalog.source(source).model(follower.model, skin=follower.skin);
                    heir_resource = ModelResource(
                        name=heir_key, model=heir_loaded.model, skins=heir_loaded.skins
                    );
                    resources[heir_key] = heir_resource;
                    world +>:HasModelResource:+> heir_resource;
                }
                heir.visual = attach_model(heir, resources[heir_key]);
                heir.visual.offset = Vec3(
                    z=-level.collision.eye_height
                        - (0.0 if heir.own_hull else -24.0 - follower.hull_bottom),
                );
                heir_frames = resources[heir_key].model.surfaces[0].frames;
                heir.idle_animation = frame_indices(
                    heir_frames, follower.idle_frames, follower.model, "idle"
                );
                heir.animation = gait_indices(heir_frames, follower.run, follower.model, "run");
                heir.walk_animation = gait_indices(
                    heir_frames, follower.walk, follower.model, "walk"
                );
                heir.walk_animations = [
                    gait_indices(heir_frames, other, follower.model, "walk")
                    for other in follower.other_walks
                ];
                link_reactions(heir, heir_frames, follower, follower.model);
                for profile in heir.profiles {
                    heir.profile_animations.append(
                        frame_indices(heir_frames, profile.frames, follower.model, profile.name)
                    );
                }
                attach_leaving(
                    world, level, heir, heir_frames, resources[heir_key], follower.model
                );
                heir.modeled = True;
                heir.visual.visible = False;
                move_to_area(heir, level.areas[level.locate(position)]);
                world +>:HasOpponent:+> heir;
                count += 1;
            }
        }
        if contest is not None {
            prepare_podium(world, catalog.source("q3"), contest, resources, rigs, kits);
        }
    } finally {
        catalog.close();
    }
    for driver in link_turret_drivers(world) {
        register_speaker(world, driver, "sound/weapons/rocklf1a.wav");
    }
    return count;
}

impl prepare_podium(
    world: World,
    library: AssetLibrary,
    contest: ArenaMatch,
    resources: dict[str, ModelResource],
    rigs: dict[str, CharacterRig],
    kits: dict[str, WeaponKit],
) {
    podium_path = "models/mapobjects/podium/podium4.md3";
    if not library.exists(podium_path) {
        return;
    }
    loaded = library.model(podium_path);
    stage = ModelResource(name="q3:" + podium_path, model=loaded.model, skins=loaded.skins);
    world +>:HasModelResource:+> stage;
    podium = Podium();
    podium.visual = attach_model(podium, stage);
    podium.visual.visible = False;
    world +>:HasPodium:+> podium;
    entries = [edge contest ->:Competes:->];
    actors = [contest ->:Competes:->];
    for i in range(min(len(entries), len(actors))) {
        bot = actors[i];
        if not isinstance(bot, Opponent) or not isinstance(bot.visual, PlayerRig) {
            continue;
        }
        key = bot.visual.character;
        if key not in rigs {
            continue;
        }
        model = key.split(":")[1].split("/")[-1];
        figure = podium_figure(
            character_body(world, resources, rigs[key], key), "sound/player/" + model + "/taunt.wav"
        );
        figure +>:Portrays:+> bot;
        podium +>:Poses(name=entries[i].name):+> figure;
    }
    key = "q3:models/players/sarge:default";
    if key not in rigs {
        rigs[key] = character_rig(library, "sarge", "default");
    }
    kits = weapon_kits(world, library, resources, kits);
    human = podium_figure(
        character_body(world, resources, rigs[key], key), "sound/player/sarge/taunt.wav"
    );
    reflection = player_body(character_body(world, resources, rigs[key], key));
    world +>:HasBody:+> reflection;
    for (weapon, kit) in kits.items() {
        human +>:Wields(key=weapon):+> kit;
        reflection +>:Carries(key=weapon):+> kit;
    }
    podium +>:Poses(human=True):+> human;
}

impl player_voice(library: AssetLibrary, model: str) -> str {
    voice = "sound/player/" + model + "/";
    return voice if library.exists(voice + "pain100_1.wav") else "sound/player/sarge/";
}
