impl override_folder -> str {
    chosen = os.getenv("QP_OVERRIDES", "");
    if chosen {
        return chosen;
    }
    configured = os.getenv("QP_CONFIG_DIR", "");
    return (configured or os.path.expanduser("~")) + "/.quakepassion-overrides";
}

impl override_path(game: str, name: str) -> str {
    return override_folder() + "/" + game + "/" + name.replace("/", "_") + ".ent";
}

impl saved_entities(game: str, name: str) -> str {
    path = override_path(game, name);
    if not os.path.isfile(path) {
        return "";
    }
    with open(path, "r") as file {
        return file.read();
    }
}

impl open_built(world: World, name: str, built: Bsp, skill: int = 1) -> Level {
    level = Level(active=True, name=name, skill=skill, bsp=built);
    prepare_level(world, level);
    world +>:HasSignal:+> level.completion;
    return level;
}

impl made_sky(level: Level, directory: str, forged: Forge | None) -> Level {
    materials = forged.materials if forged is not None else None;
    held = materials.archives() if materials is not None else None;
    catalog = held if held is not None else AssetCatalog(game="passion", directory=directory);
    try {
        raise_sky(level, catalog);
    } except Exception as error {
        print("No sky for", level.name + ":", str(error));
    }
    if held is None {
        catalog.close();
    }
    return level;
}

impl open_level(
    world: World,
    directory: str,
    name: str,
    game: str,
    skill: int = 1,
    subdivisions: float = 4.0,
    entities: str | None = None,
    built: Bsp | None = None,
    forged: Forge | None = None,
) -> Level {
    if built is not None {
        guide_level(world, None);
        level = open_built(world, name, built, skill);
        return made_sky(level, directory, None) if built.game == "passion" else level;
    }
    if game == "passion" {
        return made_sky(generate(world, name, directory, forged), directory, forged);
    }
    lump = saved_entities(game, name) if entities is None else entities;
    level = load_level(world, directory, name, game, skill, subdivisions, lump);
    guide_level(world, read_graph(essence_path(game + ":" + name)));
    return level;
}
