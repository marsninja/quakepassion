impl traced_essence(name: str) -> str {
    if not name.startswith(TRACE_PREFIX) {
        return "";
    }
    map = name[len(TRACE_PREFIX):];
    for spec in all_originals() {
        if spec.split(":")[1] == map {
            return spec;
        }
    }
    raise ValueError("No original level is called " + map);
}

impl run_of(name: str) -> list[int] {
    spec = traced_essence(name);
    if spec {
        return [hash_label(7, spec) % 2147483646 + 1, 1];
    }
    engine = level_engine(name);
    if not name.startswith(engine + "-") {
        raise ValueError("Expected " + VERSION + "-SEED or " + PREFAB_VERSION + "-SEED");
    }
    words = name[len(engine) + 1:].split("-");
    if len(words) > 2 {
        raise ValueError("Expected " + engine + "-SEED or " + engine + "-SEED-LEVEL");
    }
    run = int(words[0]);
    depth = int(words[1]) if len(words) == 2 else 1;
    if run < 1
        or run > 2147483646
        or depth < 1
        or depth > DEPTH_LIMIT
        or name != level_name(run, depth, engine)
    {
        raise ValueError("Seed must be 1..2147483646 and level 2.." + str(DEPTH_LIMIT));
    }
    return [run, depth];
}

impl level_engine(name: str) -> str {
    if name.startswith(HANDMADE_VERSION + "-") {
        return HANDMADE_VERSION;
    }
    return PREFAB_VERSION if name.startswith(PREFAB_VERSION + "-") else VERSION;
}

impl level_name(run: int, depth: int, engine: str = VERSION) -> str {
    return engine + "-" + str(run) + ("-" + str(depth) if depth > 1 else "");
}

impl next_level(name: str) -> str {
    found = run_of(name);
    return level_name(found[0], min(DEPTH_LIMIT, found[1] + 1), level_engine(name));
}

impl level_seed(run: int, depth: int) -> int {
    if depth <= 1 {
        return run;
    }
    return mix32((run * 2654435761 + depth * 40503) % 4294967296) % 2147483646 + 1;
}

impl seed_from(name: str) -> int {
    found = run_of(name);
    return level_seed(found[0], found[1]);
}

impl Forge.advance(budget: float) -> bool {
    if self.finished {
        return True;
    }
    if self.steps is None {
        self.steps = forge_steps(self);
    }
    steps = self.steps;
    if steps is None {
        return True;
    }
    began = time.time();
    while True {
        before = time.time();
        label = "";
        try {
            label = next(steps, "");
        } except Exception as error {
            self.failure = str(error) if str(error) else "The level could not be made";
        }
        took = time.time() - before;
        self.taken += 1;
        self.spent += took;
        if took > self.longest {
            self.longest = took;
            self.longest_step = self.stage + "/" + label;
        }
        if not label {
            self.finished = True;
            self.steps = None;
            return True;
        }
        self.step = label;
        if time.time() - began >= budget {
            return False;
        }
    }
    return False;
}

impl Forge.complete {
    while not self.advance(60.0) {
        continue;
    }
}

impl Forge.share -> float {
    if self.finished {
        return 1.0;
    }
    shares = {"essence": 0.05, "sculpt": 0.2, "compile": 0.35, "prove": 0.45, "bake": 0.6};
    base = shares.get(self.stage, 0.0);
    job = self.job;
    if self.stage == "bake" and job is not None {
        return base + 0.4 * job.share();
    }
    return base;
}

impl forge_note(line: str) {
    path = os.getenv("QP_FORGE_LOG", "");
    if not path {
        return;
    }
    with open(path, "a") as handle {
        handle.write(str(round(time.time(), 1)) + " " + line + "\n");
    }
}

impl forge_steps(forge: Forge) -> Iterator[str] {
    found = run_of(forge.name);
    seed = level_seed(found[0], found[1]);
    record = Survey(seed=seed, run=found[0], depth=found[1]);
    forge.survey = record;
    traced = traced_essence(forge.name);
    prefabs = level_engine(forge.name) in [PREFAB_VERSION, HANDMADE_VERSION];
    if prefabs {
        yield from prefab_steps(
            forge,
            record,
            seed,
            "handmade" if level_engine(forge.name) == HANDMADE_VERSION else "derived",
        );
    } else {
        forge.stage = "essence";
        yield "essence";
    }
    for essence_try in range(0 if prefabs else (1 if traced else 3)) {
        atlas = named_essence(traced) if traced else pick_essence(seed, found[1] + essence_try);
        if atlas is None {
            raise ValueError(
                "No essence could be read: are the original games' files where Passion looks for "
                "them?",
            );
        }
        made_one = False;
        yield from essence_steps(forge, record, atlas, seed);
        if record.proven or (record.casting is not None and os.getenv("QP_PASSION_UNPROVEN", "")) {
            made_one = True;
        }
        if made_one {
            break;
        }
    }
    if not record.proven
        and not prefabs
        and not (record.casting is not None and os.getenv("QP_PASSION_UNPROVEN", ""))
    {
        raise ValueError(
            "No level made for " + record.essence + " proved: " + " | ".join(record.notes[-6:])
        );
    }
    if prefabs and not record.proven {
        forge_note(forge.name + " plays unproven: " + " | ".join(record.notes[-3:]));
    }
    made_level = forge.made;
    lit_scene = forge.scene;
    if forge.directory
        and made_level is not None
        and lit_scene is not None
        and not os.getenv("QP_FORGE_NOBAKE", "")
    {
        forge.stage = "bake";
        held = Lighting();
        yield from light_job_steps(lit_scene, made_level, LUXEL, 4000000, held);
        job = held.job;
        if job is not None {
            forge.job = job;
            yield from job.work_steps(BAKE_SLICE);
            yield from job.finish_steps();
            yield "lit";
        }
    }
    forge.stage = "ready";
    yield "ready";
}

impl essence_steps(forge: Forge, record: Survey, atlas: LevelGraph, seed: int) -> Iterator[str] {
    record.essence = atlas.game + ":" + atlas.name;
    forge_note(
        forge.name
            + " takes the essence of "
            + record.essence
            + " ("
            + str(len(graph_places(atlas)))
            + " places)",
    );
    yield "picked";
    materials = forge.materials;
    if materials is None {
        materials = ArchiveMaterials(directory=forge.directory)
            if forge.directory
            else SwatchMaterials();
        forge.materials = materials;
    }
    dice = stream_for(seed, "level");
    chosen = False;
    for attempt in range(CANDIDATES) {
        record.candidates += 1;
        trial = dice.child("candidate", attempt);
        forge.stage = "sculpt";
        forge_note(forge.name + " candidate " + str(attempt) + " begins");
        essence = transform_essence(atlas, trial.derive("transform"), attempt < 3, attempt < 2);
        if attempt == 0 {
            laid: LevelGraph | None = None;
            if trial.chance(0.5) {
                donor = kept_donor(record.essence, trial.derive("donor"));
                if donor is not None {
                    laid = splice(essence, donor, trial.derive("splice"), record.notes);
                }
            }
            if laid is None {
                laid = reembed(essence, trial.derive("embed"), record.notes);
            }
            if laid is None {
                record.notes.append("candidate 0: could not be laid out anew");
                continue;
            }
            essence = laid;
        }
        made = Sculpting();
        forge.sculpting = made;
        forge_note(
            forge.name
                + " candidate "
                + str(attempt)
                + " sculpts "
                + str(len(graph_places(essence)))
                + " places",
        );
        yield from sculpt_steps(essence, trial.derive("sculpt"), made);
        forge_note(forge.name + " candidate " + str(attempt) + " sculpted");
        mass = made.mass;
        dressing = made.dressing;
        if mass is None or dressing is None {
            record.notes.append("candidate " + str(attempt) + ": not sculpted");
            continue;
        }
        casting = cast_level(essence, made, trial.derive("cast"));
        if not casting.start or not casting.exit_low {
            record.notes.append("candidate " + str(attempt) + ": no start or way out");
            continue;
        }
        names = ", ".join(sorted(set([kit_of(space.district).name for space in made.spaces])));
        briefing = names;
        items: list[MapItem] = [];
        yield from map_item_steps(mass, made.spaces, dressing, casting.items, briefing, items);
        if items {
            for brush in made.liquids + casting.solids {
                items[0].brushes.append(brush);
            }
        }
        yield "brushwork";
        forge.stage = "compile";
        scene = scene_from_map("passion", forge.name, MapFile(items=items));
        compiling = Compiling();
        forge.compiling = compiling;
        yield from compile_steps(scene, materials, True, compiling);
        compiler = compiling.compiler;
        if compiler is None {
            record.notes.append("candidate " + str(attempt) + ": not compiled");
            continue;
        }
        forge.stage = "prove";
        forge_note(forge.name + " candidate " + str(attempt) + " compiled, proving");
        verdict = prove_made(forge, compiler.result, casting, briefing, essence, mass, made);
        yield "proven";
        record.notes.append("candidate " + str(attempt) + ": " + verdict[1]);
        forge_note(forge.name + " candidate " + str(attempt) + ": " + verdict[1][:160]);
        last = attempt == CANDIDATES - 1 and os.getenv("QP_PASSION_UNPROVEN", "") != "";
        if not verdict[0] and not last {
            continue;
        }
        record.proven = verdict[0];
        record.casting = casting;
        record.items = items;
        record.briefing = briefing;
        record.start = casting.start;
        forge.scene = scene;
        forge.made = compiler.result;
        chosen = True;
        break;
    }
    if chosen {
        yield "chosen";
    }
}

impl prefab_steps(forge: Forge, record: Survey, seed: int, library: str) -> Iterator[str] {
    record.essence = "prefabs:" + library;
    forge.stage = "sculpt";
    yield "prefabs";
    materials = forge.materials;
    if materials is None {
        materials = ArchiveMaterials(directory=forge.directory)
            if forge.directory
            else SwatchMaterials();
        forge.materials = materials;
    }
    spare: Assembly | None = None;
    spare_items: list[MapItem] = [];
    spare_scene: Scene | None = None;
    spare_made: LiveLevel | None = None;
    spare_finishes = False;
    only = int(os.getenv("QP_PREFAB_CANDIDATE", "-1"));
    tries: list[list[int]] = [];
    for attempt in range(CANDIDATES) {
        for weaving in [2, 1, 0] {
            tries.append([attempt, weaving]);
        }
    }
    retry: list[int] = [];
    for trial in tries {
        attempt = trial[0];
        weaving = trial[1];
        if only >= 0 and attempt != only {
            continue;
        }
        if weaving < 2 and retry != [attempt, weaving] {
            continue;
        }
        record.candidates += 1;
        forge.stage = "sculpt";
        weave_notes = len(record.notes);
        built = assemble_prefabs(
            mix32(seed * 31 + attempt) % 2147483646 + 1,
            record.depth,
            record.notes,
            library,
            weaving,
        );
        if built is None {
            record.notes.append("candidate " + str(attempt) + ": the prefabs did not fit");
            continue;
        }
        made_notes = record.notes[weave_notes:];
        hatched = len([line for line in made_notes if "hatch from" in line]) > 0;
        wove = len([
            line
            for line in made_notes
            if "loop from" in line or "window from" in line or "shortcut from" in line
        ])
            > 0;
        if weaving < 2 {
            forge_note(
                forge.name
                    + " candidate "
                    + str(attempt)
                    + ": again "
                    + ("without hatches" if weaving == 1 else "unwoven"),
            );
        }
        forge_note(forge.name + " candidate " + str(attempt) + ": " + built.briefing);
        yield "assembled";
        items: list[MapItem] = [];
        yield from map_item_steps(
            built.mass, built.spaces, built.dressing, built.casting.items, built.briefing, items
        );
        if items {
            for brush in built.casting.solids {
                items[0].brushes.append(brush);
            }
        }
        yield "brushwork";
        forge.stage = "compile";
        scene = scene_from_map("passion", forge.name, MapFile(items=items));
        compiling = Compiling();
        forge.compiling = compiling;
        yield from compile_steps(scene, materials, True, compiling);
        compiler = compiling.compiler;
        if compiler is None {
            record.notes.append("candidate " + str(attempt) + ": not compiled");
            continue;
        }
        forge.stage = "prove";
        verdict = prove_made(
            forge,
            compiler.result,
            built.casting,
            built.briefing,
            None,
            built.mass,
            None,
            library == "derived",
        );
        yield "proven";
        record.notes.append("candidate " + str(attempt) + ": " + verdict[1]);
        forge_note(forge.name + " candidate " + str(attempt) + ": " + verdict[1][:160]);
        finishes = verdict[0] or "(finishes True" in verdict[1];
        retry = [];
        if not verdict[0] and library != "derived" {
            if weaving == 2 and hatched {
                retry = [attempt, 1];
            } elif weaving > 0 and wove {
                retry = [attempt, 0];
            }
        }
        if not verdict[0] {
            if spare is None or (finishes and not spare_finishes) {
                spare = built;
                spare_items = items;
                spare_scene = scene;
                spare_made = compiler.result;
                spare_finishes = finishes;
            }
            continue;
        }
        record.proven = True;
        spare = built;
        spare_items = items;
        spare_scene = scene;
        spare_made = compiler.result;
        break;
    }
    if spare is None {
        raise ValueError(
            "No level could be assembled from prefabs: " + " | ".join(record.notes[-4:])
        );
    }
    record.casting = spare.casting;
    record.items = spare_items;
    record.briefing = spare.briefing;
    record.start = spare.casting.start;
    forge.scene = spare_scene;
    forge.made = spare_made;
    yield "chosen";
}

impl prove_made(
    forge: Forge,
    made: LiveLevel,
    casting: Casting,
    briefing: str,
    essence: LevelGraph | None,
    mass: Massing | None,
    sculpting: Sculpting | None,
    prune: bool = False,
) -> tuple[bool, str] {
    began = time.time();
    world = World();
    level = open_made(world, forge.name, made, casting, briefing);
    if forge.directory {
        populate_pickups(world, level, forge.directory);
        populate_opponents(world, level, forge.directory);
    }
    atlas = read_level_graph(world, level);
    proof = prove_level(atlas, False);
    pruned = 0;
    if prune and proof.finishes and proof.softlocks > 0 {
        pruned = prune_traps(atlas);
        if pruned > 0 {
            proof = prove_level(atlas, False);
        }
    }
    games: dict[str, int] = {};
    for item in casting.items {
        source = item.fields.get("asset_game", "");
        if source {
            games[source] = games.get(source, 0) + 1;
        }
    }
    lead = "q1";
    for (game, count) in games.items() {
        if count > games.get(lead, 0) {
            lead = game;
        }
    }
    kit = start_kit(lead);
    if casting.start {
        for item in casting.items {
            kind = item.fields.get("classname", "");
            words = item.fields.get("origin", "").split();
            if kind.startswith("weapon_")
                and len(words) == 3
                and abs(float(words[0]) - casting.start[0]) < 64.0
                and abs(float(words[1]) - casting.start[1]) < 64.0
                and abs(float(words[2]) - casting.start[2]) < 64.0
            {
                kit.take(item.fields.get("asset_game", lead), kind, 0);
            }
        }
    }
    ledger = budget_route(atlas, proof.route, level.collision, kit);
    if os.getenv("QP_FORGE_BUDGET", "") {
        for ledger_line in ledger.lines {
            print("FORGE", forge.name, "budget", ledger_line);
        }
    }
    lost_exit = len(casting.exit_low) > 0 and atlas.arena;
    clean = proof.finishes and proof.softlocks == 0 and not lost_exit;
    survey = forge.survey;
    if survey is not None {
        survey.lowest = ledger.lowest;
        survey.atlas = atlas;
    }
    line = (
        "proves clean"
            if clean
            else "does not prove (finishes "
                + str(proof.finishes and not lost_exit)
                + ", "
                + str(proof.softlocks)
                + " softlocks"
                + (", the way out on no place" if lost_exit else "")
                + ")"
    )
        + (" with " + str(pruned) + " dead-end places pruned" if pruned else "")
        + ": "
        + str(len(graph_places(atlas)))
        + " places, budget lowest "
        + str(int(ledger.lowest))
        + ", in "
        + str(round(time.time() - began, 1))
        + " s";
    if not clean {
        outside = outside_places(atlas, mass);
        if outside {
            line += " | " + " | ".join(outside);
        }
    }
    destroy_graph(world, level_roots(level));
    if not clean {
        kinds: dict[int, int] = {};
        for place in graph_places(atlas) {
            for move in [edge place ->:Move:->] {
                kinds[move.kind] = kinds.get(move.kind, 0) + 1;
            }
        }
        line += " | moves "
            + " ".join([str(kind) + ":" + str(kinds[kind]) for kind in sorted(kinds.keys())])
            + " | "
            + " | ".join(atlas.notes)
            + " | "
            + " | ".join(explain_proof(atlas, proof));
        if essence is not None and sculpting is not None {
            line += " | " + " | ".join(lost_moves(essence, atlas, sculpting));
        }
    }
    return (clean, line);
}

impl outside_places(atlas: LevelGraph, mass: Massing | None) -> list[str] {
    if mass is None {
        return [];
    }
    out: dict[int, bool] = {};
    for place in graph_places(atlas) {
        cx = int(place.center.x // 32.0);
        cy = int(place.center.y // 32.0);
        cz = int((place.floor + 8.0) // 16.0);
        if not mass.air(cx, cy, cz) {
            out[place.area] = True;
        }
    }
    lines: list[str] = ["outside the walls: " + str(len(out)) + " places"];
    shown = 0;
    for place in graph_places(atlas) {
        if place.area in out and shown < 3 {
            shown += 1;
            lines.append(
                "  outside "
                    + str(place.area)
                    + " at "
                    + str(int(place.center.x))
                    + ","
                    + str(int(place.center.y))
                    + ","
                    + str(int(place.floor))
                    + (" start" if place.start else "")
                    + (" way out" if place.way_out else "")
                    + " moves "
                    + str(len([edge place ->:Move:->])),
            );
        }
    }
    for place in graph_places(atlas) {
        if place.area in out {
            continue;
        }
        for move in [edge place ->:Move:->] {
            if move.to in out and len(lines) < 6 {
                lines.append(
                    "  out by "
                        + str(place.area)
                        + " -> "
                        + str(move.to)
                        + " kind "
                        + str(move.kind)
                        + (" sure" if move.must else " possible")
                        + " at "
                        + str(int(move.start.x))
                        + ","
                        + str(int(move.start.y))
                        + ","
                        + str(int(move.start.z))
                        + " to "
                        + str(int(move.finish.x))
                        + ","
                        + str(int(move.finish.y))
                        + ","
                        + str(int(move.finish.z)),
                );
            }
        }
    }
    return lines if out else [];
}

impl open_made(world: World, name: str, made: LiveLevel, casting: Casting, briefing: str) -> Level {
    bsp = made.bsp;
    level = Level(active=True, name=name, bsp=bsp);
    level.briefing = briefing;
    level.asset_manifest = "|".join([texture.name for texture in bsp.textures])
        + "|"
        + "|".join([
            entity.fields.get("asset_game", "passion") + ":" + entity.fields.get("classname", "")
            for entity in bsp.entities
        ]);
    prepare_level(world, level);
    volume = CollisionMap();
    volume.add_box(
        Vec3(x=casting.exit_low[0], y=casting.exit_low[1], z=casting.exit_low[2]),
        Vec3(x=casting.exit_high[0], y=casting.exit_high[1], z=casting.exit_high[2]),
        Vec3(),
        Vec3(),
        Vec3(),
    );
    extraction = LevelExit(destination="passion_complete", contact=True, volume=volume);
    world +>:HasExit:+> extraction;
    world +>:HasSignal:+> extraction.activation;
    world +>:HasSignal:+> level.completion;
    return level;
}

impl generate(world: World, name: str, directory: str, forged: Forge | None = None) -> Level {
    forge = forged
        if forged is not None and forged.name == name and forged.finished and not forged.failure
        else None;
    if forge is None {
        forge = Forge(name=name, directory=directory);
        forge.complete();
    }
    return open_forged(world, forge);
}

impl open_forged(world: World, forge: Forge) -> Level {
    if forge.failure {
        raise ValueError(forge.failure);
    }
    record = forge.survey;
    made = forge.made;
    if record is None or made is None {
        raise ValueError("Level " + forge.name + " is not made yet");
    }
    casting = record.casting;
    if casting is None or not casting.exit_low {
        raise ValueError("Level " + forge.name + " has no way out");
    }
    level = open_made(world, forge.name, made, casting, record.briefing);
    guide_level(world, record.atlas);
    for held in [record <-:Surveys:<-][?:World] {
        held del --> record;
    }
    world +>:Surveys:+> record;
    return level;
}

impl survey_of(world: World) -> Survey | None {
    found = [world ->:Surveys:->][?:Survey];
    return found[0] if found else None;
}
