impl player_part(
    library: AssetLibrary, part: str, character: str = "sarge", skin: str = "default"
) -> ModelAsset {
    prefix = "models/players/" + character + "/";
    model = parse_md3(library.read(prefix + part + ".md3"));
    mappings: dict[str, str] = {};
    skin_file = prefix + part + "_" + skin + ".skin";
    if not library.exists(skin_file) {
        skin_file = prefix + part + "_default.skin";
    }
    for line in library.read(skin_file).decode("utf-8").splitlines() {
        fields = line.split(",");
        if len(fields) == 2 and fields[1].strip() {
            mappings[fields[0].strip().lower()] = fields[1].strip();
        }
    }
    model.surfaces = [
        surface
        for surface in model.surfaces
        if surface.name.lower() not in mappings
            or not library.pk3.model_hidden(mappings[surface.name.lower()])
    ];
    skins: list[Texture] = [];
    for surface in model.surfaces {
        if surface.name.lower() not in mappings {
            skins.append(default_texture());
            continue;
        }
        material = mappings[surface.name.lower()];
        texture = Texture(name=material);
        library.pk3.texture(texture);
        if not texture.encoded {
            raise ValueError("Missing player skin: " + material);
        }
        surface.stages = library.pk3.model_stages(material);
        skins.append(texture);
    }
    return ModelAsset(model=model, skins=skins);
}

impl character_rig(
    library: AssetLibrary, character: str = "sarge", skin: str = "default"
) -> CharacterRig {
    animations: list[list[int]] = [];
    rows: list[list[float]] = [];
    config = "models/players/" + character + "/animation.cfg";
    settings = animation_settings(library.read(config).decode("utf-8"));
    for fields in settings.frames {
        if len(rows) < 25 {
            animations.append([int(fields[0]), int(fields[1]), int(fields[3])]);
            rows.append(fields);
        }
    }
    if len(rows) < 25 {
        raise ValueError("Incomplete player animations");
    }
    offset = animations[13][0] - animations[6][0];
    for i in range(13, 25) {
        rows[i][0] = rows[i][0] - float(offset);
    }
    return CharacterRig(
        lower=player_part(library, "lower", character, skin),
        upper=player_part(library, "upper", character, skin),
        head=player_part(library, "head", character, skin),
        animations=animations,
        clips=rig_clips(rows),
        footsteps=settings.footsteps,
        sex=settings.sex,
        offset=offset,
        head_offset=settings.head_offset,
        fixed_legs=settings.fixed_legs,
        fixed_torso=settings.fixed_torso,
    );
}

impl animation_settings(text: str) -> AnimationSettings {
    settings = AnimationSettings();
    for line in text.splitlines() {
        fields = line.split("//")[0].split();
        if not fields {
            continue;
        }
        keyword = fields[0].lower();
        if keyword == "footsteps" and len(fields) >= 2 {
            settings.footsteps = Q3_FOOTSTEP_NAMES.get(fields[1].lower(), "step");
        } elif keyword == "sex" and len(fields) >= 2 {
            settings.sex = fields[1].lower()[:1];
        } elif keyword == "headoffset" and len(fields) >= 4 {
            settings.head_offset = Vec3(x=float(fields[1]), y=float(fields[2]), z=float(fields[3]));
        } elif keyword == "fixedlegs" {
            settings.fixed_legs = True;
        } elif keyword == "fixedtorso" {
            settings.fixed_torso = True;
        } elif len(fields) >= 4 and fields[0][0] in "0123456789" {
            settings.frames.append([
                float(fields[0]),
                float(fields[1]),
                float(fields[2]),
                float(fields[3]),
            ]);
        }
    }
    return settings;
}

impl shared_resource(
    world: World, resources: dict[str, ModelResource], key: str, asset: ModelAsset
) -> ModelResource {
    if key not in resources {
        resources[key] = ModelResource(name=key, model=asset.model, skins=asset.skins);
        world +>:HasModelResource:+> resources[key];
    }
    return resources[key];
}

impl character_body(
    world: World, resources: dict[str, ModelResource], rig: CharacterRig, key: str, seed: int = 1
) -> PlayerRig {
    body = dress_rig(
        rig.clips,
        shared_resource(world, resources, key + ":lower", rig.lower),
        shared_resource(world, resources, key + ":upper", rig.upper),
        shared_resource(world, resources, key + ":head", rig.head),
        seed,
    );
    body.character = key;
    body.footsteps = rig.footsteps;
    body.head_offset = rig.head_offset;
    body.fixed_legs = rig.fixed_legs;
    body.fixed_torso = rig.fixed_torso;
    return body;
}

impl weapon_kits(
    world: World,
    library: AssetLibrary,
    resources: dict[str, ModelResource],
    kits: dict[str, WeaponKit],
) -> dict[str, WeaponKit] {
    for (weapon, path) in Q3_HELD_WEAPONS.items() {
        if weapon in kits or not library.exists(path) {
            continue;
        }
        kit = WeaponKit(
            key=weapon,
            light=Q3_FLASH_LIGHTS.get(weapon, Vec3(x=1.0, y=1.0, z=1.0)),
            continuous=weapon in ["lightning", "gauntlet"],
        );
        kit +>:KitPart(role="weapon"):+> shared_resource(
            world, resources, "q3:" + path, library.model(path)
        );
        for role in ["barrel", "flash"] {
            extra = path[:-4] + "_" + role + ".md3";
            if library.exists(extra) {
                kit +>:KitPart(role=role):+> shared_resource(
                    world, resources, "q3:" + extra, library.model(extra)
                );
            }
        }
        kits[weapon] = kit;
    }
    return kits;
}

impl powerup_shells(world: World, library: AssetLibrary, resources: dict[str, ModelResource]) {
    for shader in [
        "powerups/quad",
        "powerups/regen",
        "powerups/battleSuit",
        "powerups/invisibility",
        "powerups/quadWeapon",
        "powerups/battleWeapon",
    ] {
        key = "shader:" + shader;
        if key in resources {
            continue;
        }
        stages = library.pk3.model_stages(shader);
        if not stages {
            continue;
        }
        model = AnimatedModel(surfaces=[AnimatedSurface(name=shader, stages=stages)]);
        resources[key] = ModelResource(name=key, model=model, skins=[stages[0].texture]);
        world +>:HasModelResource:+> resources[key];
    }
}
