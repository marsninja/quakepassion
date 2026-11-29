impl encoded(library: AssetLibrary, path: str) -> Texture | None {
    if not library.exists(path) {
        return None;
    }
    extension = "." + path.rsplit(".", 1)[-1].lower();
    return Texture(name=path, encoded=library.read(path), extension=extension);
}

impl load_q1_art(hud: HudRenderer, library: AssetLibrary) {
    if not library.exists("gfx.wad") {
        return;
    }
    palette = library.read("gfx/palette.lmp");
    pictures = wad_pictures(library.read("gfx.wad"), palette);
    for (name, picture) in pictures.items() {
        hud.add(name, picture);
    }
    for name in ["complete", "inter", "conback", "loading"] {
        path = "gfx/" + name + ".lmp";
        if library.exists(path) {
            hud.add(name, lump_picture(library.read(path), palette, name));
        }
    }
    hud.ready = hud.has_pic("sbar") and hud.has_pic("num_0");
}

impl load_q2_art(hud: HudRenderer, library: AssetLibrary) {
    names = [
        "i_health",
        "i_jacketarmor",
        "i_combatarmor",
        "i_bodyarmor",
        "a_shells",
        "a_bullets",
        "a_grenades",
        "a_rockets",
        "a_cells",
        "a_slugs",
        "p_quad",
        "p_invulnerability",
        "p_envirosuit",
        "p_rebreather",
    ];
    for digit in ["0", "1", "2", "3", "4", "5", "6", "7", "8", "9", "minus"] {
        names.append("num_" + digit);
        names.append("anum_" + digit);
    }
    for name in names {
        path = "pics/" + name + ".pcx";
        if library.exists(path) {
            hud.add(name, parse_pcx(library.read(path), path, 255));
        }
    }
    for shown in Q2_PICKUPS.values() {
        names.append(shown[1]);
    }
    for extra in [
        "conchars",
        "conback",
        "p_quad",
        "p_silencer",
        "p_adrenaline",
        "p_bandolier",
        "help",
        "inventory",
        "field_3",
        "i_help",
        "i_powershield",
        "i_powerscreen",
        "ch1",
        "loading",
    ] {
        names.append(extra);
    }
    for name in names {
        path = "pics/" + name + ".pcx";
        if library.exists(path) and not hud.has_pic(name) {
            hud.add(name, parse_pcx(library.read(path), path, 255));
        }
    }
    for (key, pic) in Q2_WEAPON_PICS.items() {
        path = "pics/" + pic + ".pcx";
        if library.exists(path) {
            hud.add("w_" + key, parse_pcx(library.read(path), path, 255));
        }
    }
    hud.ready = hud.has_pic("num_0") and hud.has_pic("i_health");
}

impl load_q3_art(hud: HudRenderer, library: AssetLibrary) {
    names = [
        "zero",
        "one",
        "two",
        "three",
        "four",
        "five",
        "six",
        "seven",
        "eight",
        "nine",
        "minus",
    ];
    for name in names {
        art = encoded(library, "gfx/2d/numbers/" + name + "_32b.tga");
        if art is not None {
            hud.add(name, art);
        }
    }
    for (key, icon) in Q3_AMMO_ICONS.items() {
        art = encoded(library, "icons/icona_" + icon + ".tga");
        if art is not None {
            hud.add("ammo_" + key, art);
        }
    }
    for shown in Q3_PICKUPS.values() {
        art = encoded(library, shown[1] + ".tga");
        if art is not None {
            hud.add(shown[1], art);
        }
    }
    for (name, stem) in [("conback", "gfx/misc/console01"), ("conback2", "gfx/misc/console02")] {
        art = encoded(library, stem + ".tga");
        if art is None {
            art = encoded(library, stem + ".jpg");
        }
        if art is not None {
            hud.add(name, art);
        }
    }
    for (name, path) in [
        ("conchars", "gfx/2d/bigchars.tga"),
        ("blood_screen", "gfx/damage/blood_screen.tga"),
        ("armor", "icons/iconr_yellow.tga"),
        ("head", "models/players/sarge/icon_default.tga"),
        ("crosshair", "gfx/2d/crosshaire.tga"),
    ] {
        art = encoded(library, path);
        if art is not None {
            hud.add(name, art);
        }
    }
    extras: list[tuple[str, str]] = [
        ("tab_score", "menu/tab/score.tga"),
        ("tab_time", "menu/tab/time.tga"),
        ("tab_name", "menu/tab/name.tga"),
        ("font_prop", "menu/art/font1_prop.tga"),
    ];
    for level in ["1", "2", "3", "4", "5"] {
        extras.append(("skill" + level, "menu/art/skill" + level + ".tga"));
    }
    for (kind, medal) in Q3_MEDAL_ART.items() {
        extras.append(("medal_" + kind, "menu/medals/medal_" + medal + ".tga"));
    }
    for button in ["menu", "replay", "next"] {
        for state in ["_0", "_1"] {
            extras.append(("button_" + button + state, "menu/art/" + button + state + ".tga"));
        }
    }
    for (name, path) in extras {
        found = encoded(library, path);
        if found is not None {
            hud.add(name, found);
        }
    }
    hud.ready = hud.has_pic("zero") and hud.has_pic("head");
}

impl load_character_icons(hud: HudRenderer, library: AssetLibrary, keys: list[str]) {
    for key in keys {
        parts = key.split(":");
        if len(parts) != 3 or hud.has_pic("icon:" + key) {
            continue;
        }
        found = encoded(library, parts[1] + "/icon_" + parts[2] + ".tga");
        if found is None {
            found = encoded(library, parts[1] + "/icon_default.tga");
        }
        if found is not None {
            hud.add("icon:" + key, found);
        }
    }
}

impl load_levelshot(hud: HudRenderer, library: AssetLibrary, map_name: str) {
    hud.forget("levelshot");
    for (name, stem) in [
        ("levelshot", "levelshots/" + map_name),
        ("unknownmap", "menu/art/unknownmap"),
        ("levelshot_detail", "textures/sfx/detail"),
    ] {
        if hud.has_pic(name) {
            continue;
        }
        art = encoded(library, stem + ".tga");
        if art is None {
            art = encoded(library, stem + ".jpg");
        }
        if art is not None {
            hud.add(name, art);
        }
    }
}

impl load_hud_art(hud: HudRenderer, library: AssetLibrary, game: str) {
    hud.close();
    hud.game = game;
    if game == "q1" {
        load_q1_art(hud, library);
    } elif game == "q2" {
        load_q2_art(hud, library);
    } elif game == "q3" {
        load_q3_art(hud, library);
    }
}

impl load_q3_models(models: HudModels, library: AssetLibrary) {
    models.close();
    for (weapon, path) in Q3_AMMO_MODELS.items() {
        if library.exists(path) {
            asset = library.model(path);
            renderer = ModelRenderer();
            renderer.upload(asset.model, asset.skins);
            models.ammo[weapon] = renderer;
        }
    }
    armor_path = "models/powerups/armor/armor_yel.md3";
    if library.exists(armor_path) {
        asset = library.model(armor_path);
        armor = ModelRenderer();
        armor.upload(asset.model, asset.skins);
        models.armor = armor;
    }
    if library.exists("models/players/sarge/head.md3") {
        part = player_part(library, "head", "sarge", "default");
        head = ModelRenderer();
        head.upload(part.model, part.skins);
        settings = animation_settings(
            library.read("models/players/sarge/animation.cfg").decode("utf-8")
        );
        models.set_head(head, settings.head_offset);
    }
}
