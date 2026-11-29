impl generated_on -> bool {
    return _generated.on;
}

impl set_generated(on: bool) {
    _generated.on = on;
}

impl generated_root -> str {
    configured = os.getenv("QP_GENERATED_DIR", "");
    if configured {
        return configured.rstrip("/");
    }
    return os.path.expanduser("~") + "/.quakepassion-generated";
}

impl generated_folder(pack_id: str) -> str {
    return generated_root() + "/" + pack_id;
}

impl generated_archive_name(game: str) -> str {
    return "zzzz-generated." + ("pk3" if game == "q3" else "pak");
}

impl with_generated(path: str, pack_id: str) -> str {
    if not _generated.on {
        return path;
    }
    folder = generated_folder(pack_id);
    if not os.path.isdir(folder) {
        return path;
    }
    return path + ";" + folder;
}

impl is_generated_folder(folder: str) -> bool {
    return folder.startswith(generated_root() + "/");
}

impl miptex_path(name: str) -> str {
    return "miptex/" + name.lower() + ".mip";
}

impl generated_miptex(textures: list[Texture], paks: list[PakArchive]) -> list[Texture] {
    if not _generated.on {
        return textures;
    }
    made: list[Texture] = [];
    for texture in textures {
        swapped = texture;
        if texture.name and texture.pixels {
            path = miptex_path(texture.name);
            for pak in reversed(paks) {
                if pak.has_file(path) {
                    data = pak.read_file(path);
                    if len(data) >= 40 {
                        width = i32_at(data, 16);
                        height = i32_at(data, 20);
                        offset = i32_at(data, 24);
                        if width == texture.width
                            and height == texture.height
                            and offset >= 40
                            and len(data) >= offset + width * height
                        {
                            swapped = Texture(
                                name=texture.name,
                                width=width,
                                height=height,
                                pixels=data[offset:offset + width * height],
                            );
                        }
                    }
                    break;
                }
            }
        }
        made.append(swapped);
    }
    return made;
}
