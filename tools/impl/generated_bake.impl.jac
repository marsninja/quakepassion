impl run_bake(args: list[str]) {
    if len(args) < 2 {
        print("usage: neojac run tools -- bake <q1|q2|q3> <folder> [prefix...]");
        sys.exit(2);
    }
    game = args[0];
    folder = args[1] + "/" + game;
    prefixes = [prefix.lower() for prefix in args[2:]];
    pack = shelf().find(game);
    if pack is None {
        print("generated-bake: no pack " + game);
        sys.exit(2);
    }
    began = time.time();
    manifest = build_manifest(game, game, pack_path(pack));
    palette = quake2_palette() if game == "q2" else quake_palette();
    context = BakeContext(game=game, palette=palette, atlas=atlas_skins(manifest));
    for slot in slots_of(manifest) {
        context.slots[slot.kind + ":" + slot.name.lower()] = slot;
    }
    if os.getenv("QP_BAKE_LIST", "") != "" {
        for slot in slots_of(manifest) {
            family = "";
            if slot.kind in ["sound"] {
                family = "voice" if spoken(slot.name) else sound_family(slot.name);
            } elif slot.kind in ["mdl", "md2", "md3"] {
                family = model_family(slot.name);
            } elif slot.kind in ["miptex", "wal", "image", "pcx", "lmp"] {
                family = texture_family(slot.name, game);
            }
            print(slot.kind + "\t" + slot.name + "\t" + family + "\t" + slot.notes.get("role", ""));
        }
        sys.exit(0);
    }
    os.makedirs(folder, exist_ok=True);
    target = folder + "/zzzz-generated." + ("pk3" if game == "q3" else "pak");
    archive = ArchiveWriter(path=target, zip=game == "q3");
    archive.begin();
    made = 0;
    for slot in slots_of(manifest) {
        if prefixes {
            lower = slot.name.lower();
            wanted = False;
            for prefix in prefixes {
                if lower.startswith(prefix) {
                    wanted = True;
                }
            }
            if not wanted {
                continue;
            }
        }
        for (name, data) in fill(context, slot) {
            archive.add(name, data);
            made += 1;
        }
    }
    archive.finish();
    print(
        "generated-bake "
            + game
            + ": "
            + str(made)
            + " files in "
            + str(int(time.time() - began))
            + " s -> "
            + target,
    );
}
