impl AssetLibrary.open(directory: str) {
    self.close();
    self.directory = directory;
    if self.game == "q3" {
        self.pk3.open(directory);
    } elif self.game == "q1" or self.game == "q2" {
        for path in archive_paths(directory, ".pak") {
            self.paks.append(open_pak(path));
        }
    } else {
        raise ValueError("Unknown game asset format");
    }
}

impl AssetLibrary.exists(name: str) -> bool {
    if self.game == "q3" {
        return self.pk3.exists(name);
    }
    return any([archive.has_file(name) for archive in self.paks]) or self.loose_path(name) != "";
}

impl AssetLibrary.loose_path(name: str) -> str {
    return loose_file(self.directory, name);
}

impl AssetLibrary.read(name: str) -> bytes {
    if self.game == "q3" {
        return self.pk3.read(name);
    }
    for archive in reversed(self.paks) {
        if archive.has_file(name) {
            return archive.read_file(name);
        }
    }
    path = self.loose_path(name);
    if path {
        with open(path, "rb") as handle {
            return handle.read();
        }
    }
    raise ValueError("Missing game asset: " + name);
}

impl AssetLibrary.model(name: str, skin: int = 0) -> ModelAsset {
    key = name + ":" + str(skin);
    if key in self.cache {
        return self.cache[key];
    }
    model = AnimatedModel();
    skins: list[Texture] = [];
    if self.game == "q1" {
        if name.endswith(".bsp") {
            data = self.read(name);
            swapped: list[Texture] = [];
            if generated_on() {
                swapped = generated_miptex(parse_bsp(data).textures, self.paks);
            }
            model = parse_item_bsp(data, self.read("gfx/palette.lmp"), swapped);
            for surface in model.surfaces {
                skins.append(surface.embedded_skins[0]);
            }
            result = ModelAsset(model=model, skins=skins);
            self.cache[key] = result;
            return result;
        }
        model = parse_mdl(self.read(name), self.read("gfx/palette.lmp"));
        for surface in model.surfaces {
            if skin < 0 or skin >= len(surface.skin_groups) {
                raise ValueError("MDL skin out of range");
            }
            skins.append(surface.embedded_skins[surface.skin_groups[skin].first]);
        }
    } elif self.game == "q2" {
        model = parse_md2(self.read(name));
        for surface in model.surfaces {
            if skin < 0 or skin >= len(surface.skins) {
                raise ValueError("MD2 skin out of range");
            }
            skins.append(parse_pcx(self.read(surface.skins[skin]), surface.skins[skin]));
        }
    } elif self.game == "q3" {
        model = parse_md3(self.read(name));
        model.surfaces = [
            surface
            for surface in model.surfaces
            if skin < 0
                or skin >= len(surface.skins)
                or not self.pk3.model_hidden(surface.skins[skin])
        ];
        for surface in model.surfaces {
            if skin < 0 or skin >= len(surface.skins) {
                raise ValueError("MD3 surface needs a skin mapping");
            }
            if not surface.skins[skin] {
                skins.append(default_texture());
                continue;
            }
            texture = Texture(name=surface.skins[skin]);
            surface.stages = self.pk3.model_stages(surface.skins[skin]);
            self.pk3.texture(texture);
            if not texture.encoded {
                print("Missing model material:", texture.name, "in", name);
                skins.append(default_texture());
                continue;
            }
            skins.append(texture);
        }
    } else {
        raise ValueError("Unknown game model format");
    }
    result = ModelAsset(model=model, skins=skins);
    self.cache[key] = result;
    return result;
}

impl AssetLibrary.close {
    self.pk3.close();
    self.directory = "";
    self.paks = [];
    self.cache = {};
}
