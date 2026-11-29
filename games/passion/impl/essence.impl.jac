impl essence_folder -> str {
    configured = os.getenv("QP_CONFIG_DIR", "");
    return (configured or os.path.expanduser("~")) + "/.quakepassion-essences";
}

impl essence_path(spec: str) -> str {
    return essence_folder() + "/" + spec.replace(":", "-") + ".graph";
}

impl essence_clean(atlas: LevelGraph) -> bool {
    for note in atlas.notes {
        if note.startswith("proof clean") {
            return True;
        }
    }
    return False;
}

impl essence_lowest(atlas: LevelGraph) -> float {
    for note in atlas.notes {
        if note.startswith("lowest ") {
            return float(note[7:]);
        }
    }
    return 100.0;
}

impl read_essence(spec: str) -> LevelGraph {
    parts = spec.split(":");
    game = parts[0];
    began = time.time();
    world = World();
    directory = game_directory(game);
    level = load_level(world, directory, parts[1], game, 1);
    populate_pickups(world, level, directory);
    populate_opponents(world, level, directory);
    atlas = read_level_graph(world, level);
    proof = prove_level(atlas);
    if proof.finishes and proof.softlocks > 0 and prune_traps(atlas) > 0 {
        proof = prove_level(atlas);
    }
    ledger = budget_route(atlas, proof.route, level.collision, start_kit(game));
    clean = proof.finishes and proof.softlocks == 0;
    atlas.notes.append(
        "proof "
            + ("clean" if clean else "failed")
            + ": finishes "
            + str(proof.finishes)
            + ", "
            + str(proof.softlocks)
            + " softlocks",
    );
    atlas.notes.append("required " + " ".join(proof.required));
    atlas.notes.append("lowest " + str(round(ledger.lowest, 1)));
    atlas.notes.append("read in " + str(round(time.time() - began, 1)) + " s");
    destroy_graph(world, level_roots(level));
    return atlas;
}

impl load_essence(spec: str) -> LevelGraph | None {
    kept = read_graph(essence_path(spec));
    if kept is not None {
        return kept;
    }
    try {
        atlas = read_essence(spec);
    } except Exception as failure {
        return None;
    }
    save_essence(atlas, spec);
    return atlas;
}

impl save_essence(atlas: LevelGraph, spec: str) {
    write_graph(atlas, essence_path(spec));
    with open(essence_path(spec) + ".verdict", "w") as handle {
        handle.write("\n".join(atlas.notes) + "\n");
    }
}

impl kept_notes(spec: str) -> list[str] | None {
    path = essence_path(spec);
    if not os.path.exists(path) {
        return None;
    }
    if not os.path.exists(path + ".verdict") {
        kept = read_graph(path);
        if kept is None {
            return None;
        }
        save_essence(kept, spec);
        return kept.notes;
    }
    text = "";
    with open(path + ".verdict") as handle {
        text = handle.read();
    }
    return [line for line in text.split("\n") if line];
}

impl notes_clean(notes: list[str]) -> bool {
    for note in notes {
        if note.startswith("proof clean") {
            return True;
        }
    }
    return False;
}

impl essence_order(seed: int) -> list[str] {
    pool: list[str] = [];
    for spec in all_originals() {
        notes = kept_notes(spec);
        if notes is not None and not notes_clean(notes) {
            continue;
        }
        pool.append(spec);
    }
    order = stream_for(seed, "essences").order(len(pool));
    return [pool[index] for index in order];
}

impl pick_essence(seed: int, depth: int) -> LevelGraph | None {
    order = essence_order(seed);
    found: list[LevelGraph] = [];
    for offset in range(len(order)) {
        spec = order[(depth - 1 + offset) % len(order)];
        atlas = load_essence(spec);
        if atlas is None or not essence_clean(atlas) {
            continue;
        }
        found.append(atlas);
        if depth < 3 or len(found) >= 3 {
            break;
        }
    }
    if not found {
        return None;
    }
    best = found[0];
    for atlas in found {
        if essence_lowest(atlas) < essence_lowest(best) {
            best = atlas;
        }
    }
    return best;
}

impl named_essence(spec: str) -> LevelGraph | None {
    return load_essence(spec);
}

impl kept_donor(besides: str, dice: Stream) -> LevelGraph | None {
    clean: list[str] = [];
    for spec in all_originals() {
        if spec == besides {
            continue;
        }
        notes = kept_notes(spec);
        if notes is not None and notes_clean(notes) {
            clean.append(spec);
        }
    }
    if not clean {
        return None;
    }
    return read_graph(essence_path(clean[dice.below(len(clean))]));
}
