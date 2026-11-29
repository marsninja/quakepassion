impl Materials.archives -> AssetCatalog | None {
    return None;
}

impl SwatchMaterials.texture(name: str) -> Texture {
    return swatch_texture(name);
}

impl swatch_texture(name: str) -> Texture {
    seed = 7;
    for letter in name {
        seed = (seed * 31 + ord(letter)) % 1000003;
    }
    red = 70 + seed % 90;
    green = 70 + (seed // 97) % 90;
    blue = 70 + (seed // 9409) % 90;
    if not name {
        red = 120;
        green = 120;
        blue = 120;
    }
    size = 64;
    pixels = bytearray(size * size * 4);
    for y in range(size) {
        for x in range(size) {
            shade = 100;
            if x == 0 or y == 0 {
                shade = 60;
            } elif x % 16 == 0 or y % 16 == 0 {
                shade = 88;
            }
            at = (y * size + x) * 4;
            pixels[at] = u8(red * shade // 100);
            pixels[at + 1] = u8(green * shade // 100);
            pixels[at + 2] = u8(blue * shade // 100);
            pixels[at + 3] = u8(255);
        }
    }
    return Texture(name="studio:" + name, width=size, height=size, rgba=bytes(pixels));
}

impl material_hidden(name: str) -> bool {
    last = name.lower().split("/")[-1].split(":")[-1];
    return last in [
        "clip",
        "playerclip",
        "monsterclip",
        "caulk",
        "nodraw",
        "skip",
        "trigger",
        "hint",
        "origin",
        "areaportal",
    ];
}

impl brush_contents(sides: list[Side]) -> int {
    said = 0;
    for side in sides {
        said = said | side.contents;
    }
    if said & LIQUID_BITS != 0 {
        return said & LIQUID_BITS;
    }
    if said != 0 {
        return said;
    }
    if sides and liquid_material(sides[0].material) {
        lowered = sides[0].material.lower();
        if "lava" in lowered {
            return 8;
        }
        return 16 if "slime" in lowered else 32;
    }
    return 1;
}

impl switch_styles(items: list[Item]) -> dict[str, int] {
    styles: dict[str, int] = {};
    for item in items {
        name = item.fields.get("targetname", "");
        style = item.fields.get("style", "0").strip();
        if not item.classname().startswith("light") or not name or name in styles {
            continue;
        }
        if style.isdigit() and int(style) > 0 {
            continue;
        }
        if 32 + len(styles) <= 62 {
            styles[name] = 32 + len(styles);
        }
    }
    return styles;
}

impl LiveCompiler.texture(name: str) -> int {
    if name not in self.texture_index {
        bsp = self.result.bsp;
        self.texture_index[name] = len(bsp.textures);
        bsp.textures.append(self.materials.texture(name));
    }
    return self.texture_index[name];
}

impl LiveCompiler.add(solid: Solid, model: int, volume: bool = False) {
    for label in self.add_steps(solid, model, volume) {
        continue;
    }
}

impl LiveCompiler.add_steps(solid: Solid, model: int, volume: bool = False) -> Iterator[str] {
    bsp = self.result.bsp;
    outlines = brush_windings(solid.sides);
    brush = Brush(contents=0 if volume else brush_contents(solid.sides));
    made: list[int] = [];
    record = bsp.models[model];
    for (index, side) in enumerate(solid.sides) {
        brush.planes.append(len(bsp.planes));
        bsp.planes.append(Plane(normal=side.plane.normal, distance=side.plane.dist));
        outline = outlines[index];
        for point in outline {
            self.low = Vec3(
                x=min(self.low.x, point.x), y=min(self.low.y, point.y), z=min(self.low.z, point.z)
            );
            self.high = Vec3(
                x=max(self.high.x, point.x),
                y=max(self.high.y, point.y),
                z=max(self.high.z, point.z),
            );
            record.mins = Vec3(
                x=min(record.mins.x, point.x),
                y=min(record.mins.y, point.y),
                z=min(record.mins.z, point.z),
            );
            record.maxs = Vec3(
                x=max(record.maxs.x, point.x),
                y=max(record.maxs.y, point.y),
                z=max(record.maxs.z, point.z),
            );
        }
        if volume or len(outline) < 3 or material_hidden(side.material) {
            continue;
        }
        texture = self.texture(side.material);
        image = bsp.textures[texture];
        normal = side.plane.normal;
        pieces = [outline];
        cutter = self.cutter;
        if cutter is not None and model == 0 and solid.serial in self.cut_index {
            pieces = [];
            yield from cutter.piece_steps(
                self.cut_index[solid.serial], outline, normal, side.plane.dist, pieces
            );
        }
        shade = int(
            205.0 + 50.0 * max(0.0, normal.z) + 15.0 * abs(normal.x) - 35.0 * max(0.0, -normal.z)
        );
        for piece in pieces {
            corners = [piece[len(piece) - 1 - i] for i in range(len(piece))];
            face = Face(
                vertices=corners, normal=normal, plane_dist=side.plane.dist, texture=texture
            );
            if brush.contents & LIQUID_BITS != 0 {
                face.warp = True;
                face.two_sided = True;
            }
            for i in range(1, len(corners) - 1) {
                face.indices.extend([0, i, i + 1]);
            }
            for corner in corners {
                texel = side.mapping.texel(corner);
                face.uv.extend([
                    texel[0] / float(max(1, image.width)),
                    texel[1] / float(max(1, image.height)),
                ]);
                face.colors.extend([shade, shade, shade, 255]);
            }
            made.append(len(bsp.faces));
            bsp.leaves[0].faces.append(len(bsp.faces));
            bsp.faces.append(face);
            record.face_count += 1;
        }
    }
    record.brushes.append(len(bsp.brushes));
    bsp.brushes.append(brush);
    self.result.faces_of[solid.serial] = made;
    self.result.brushes += 1;
}

impl LiveCompiler.begin_model -> int {
    bsp = self.result.bsp;
    far = 1000000.0;
    bsp.models.append(
        Model(
            head=0 if bsp.models else -1,
            first_face=len(bsp.faces),
            face_count=0,
            mins=Vec3(x=far, y=far, z=far),
            maxs=Vec3(x=-far, y=-far, z=-far),
        ),
    );
    return len(bsp.models) - 1;
}

impl LiveCompiler.end_model(model: int) {
    record = self.result.bsp.models[model];
    if record.mins.x > record.maxs.x {
        record.mins = Vec3();
        record.maxs = Vec3();
    }
}

impl compile_scene(scene: Scene, materials: Materials, cut: bool = False) -> LiveLevel {
    into = Compiling();
    for label in compile_steps(scene, materials, cut, into) {
        continue;
    }
    compiler = into.compiler;
    if compiler is None {
        raise ValueError("The scene was not compiled");
    }
    return compiler.result;
}

impl compile_steps(
    scene: Scene, materials: Materials, cut: bool, into: Compiling
) -> Iterator[str] {
    compiler = LiveCompiler(materials=materials);
    into.compiler = compiler;
    into.total = len(scene.solids()) * (2 if cut else 1);
    result = compiler.result;
    bsp = result.bsp;
    if cut {
        cutter = FaceCutter();
        for item in scene.items() {
            if item.classname() not in ["worldspawn", "func_group"] {
                continue;
            }
            for solid in scene.solids_of(item) {
                if solid.sides
                    and not material_clear(solid.sides[0].material)
                    and brush_contents(solid.sides) & LIQUID_BITS == 0
                {
                    compiler.cut_index[solid.serial] = cutter.add(
                        solid.sides, brush_windings(solid.sides)
                    );
                }
                into.done += 1;
                if into.done % COMPILE_SLICE == 0 {
                    yield "cut";
                }
            }
        }
        compiler.cutter = cutter;
    }
    bsp.leaves.append(Leaf(contents=0, vis_offset=0, mins=Vec3(), maxs=Vec3(), cluster=0));
    world_model = compiler.begin_model();
    world_fields: dict[str, str] = {"classname": "worldspawn"};
    others: list[Item] = [];
    for item in scene.items() {
        if item.classname() == "worldspawn" {
            for (key, value) in item.fields.items() {
                world_fields[key] = value;
            }
            for solid in scene.solids_of(item) {
                yield from compiler.add_steps(solid, world_model);
                into.done += 1;
                if into.done % COMPILE_SLICE == 0 {
                    yield "compile";
                }
            }
        } elif item.classname() == "func_group" {
            for solid in scene.solids_of(item) {
                yield from compiler.add_steps(solid, world_model);
                into.done += 1;
                if into.done % COMPILE_SLICE == 0 {
                    yield "compile";
                }
            }
        } else {
            others.append(item);
        }
    }
    compiler.end_model(world_model);
    bsp.entities.append(MapEntity(fields=world_fields));
    starts = 0;
    switches = switch_styles(scene.items());
    for item in others {
        fields: dict[str, str] = dict(item.fields);
        solids = scene.solids_of(item);
        if solids {
            model = compiler.begin_model();
            volume = item.classname().startswith("trigger_")
                or item.classname() == "func_areaportal";
            for solid in solids {
                compiler.add(solid, model, volume);
            }
            compiler.end_model(model);
            fields["model"] = "*" + str(model);
        } elif fields.get("model", "").startswith("*") {
            result.warnings.append(item.title() + " names a map model the scene does not have");
            fields.pop("model", None);
        }
        if item.classname().startswith("light") and item.fields.get("targetname", "") in switches {
            fields["style"] = str(switches[item.fields.get("targetname", "")]);
        }
        if item.classname() == "info_player_start" {
            starts += 1;
        }
        bsp.entities.append(MapEntity(fields=fields));
    }
    if starts == 0 {
        result.warnings.append("The scene has no info_player_start");
    }
    if len(bsp.models) < 2 {
        compiler.end_model(compiler.begin_model());
    }
    room = Vec3(x=64.0, y=64.0, z=64.0);
    bsp.leaves[0].mins = compiler.low.sub(room);
    bsp.leaves[0].maxs = compiler.high.add(room);
    bsp.models[0].vis_leaf_count = 0;
    bsp.clusters = 1;
    bsp.cluster_bytes = 1;
    bsp.visibility = bytes([0, 0, 0, 0, 0, 0, 0, 0, 1]);
    yield "compiled";
}

impl same_point(first: Vec3, second: Vec3) -> bool {
    return abs(first.x - second.x) < 0.0001
        and abs(first.y - second.y) < 0.0001
        and abs(first.z - second.z) < 0.0001;
}

impl liquid_material(name: str) -> bool {
    lowered = name.lower();
    return lowered.split("/")[-1].split(":")[-1].startswith("*")
        or "water" in lowered
        or "slime" in lowered
        or "lava" in lowered;
}

impl level_changes(old: Bsp, new: Bsp) -> LiveChanges | None {
    if len(old.faces) != len(new.faces)
        or len(old.brushes) != len(new.brushes)
        or len(old.planes) != len(new.planes)
        or len(old.models) != len(new.models)
        or len(old.textures) != len(new.textures)
        or len(old.entities) != len(new.entities)
        or len(old.models) == 0
    {
        return None;
    }
    for (index, entity) in enumerate(old.entities) {
        if entity.fields != new.entities[index].fields {
            return None;
        }
    }
    for (index, texture) in enumerate(old.textures) {
        if texture.name != new.textures[index].name {
            return None;
        }
    }
    for (index, model) in enumerate(old.models) {
        other = new.models[index];
        if model.first_face != other.first_face
            or model.face_count != other.face_count
            or model.brushes != other.brushes
        {
            return None;
        }
    }
    world = old.models[0];
    found = LiveChanges();
    for index in range(len(old.faces)) {
        was = old.faces[index];
        now = new.faces[index];
        if was.texture != now.texture or len(was.vertices) != len(now.vertices) {
            return None;
        }
        moved = not same_point(was.normal, now.normal)
            or was.uv != now.uv
            or was.colors != now.colors;
        for corner in range(len(was.vertices)) {
            if not moved and not same_point(was.vertices[corner], now.vertices[corner]) {
                moved = True;
            }
        }
        if not moved {
            continue;
        }
        if index < world.first_face
            or index >= world.first_face + world.face_count
            or (
                0 <= was.texture < len(old.textures)
                and liquid_material(old.textures[was.texture].name)
            )
        {
            return None;
        }
        found.faces.append(index);
    }
    for index in range(len(old.brushes)) {
        before = old.brushes[index];
        after = new.brushes[index];
        if before.contents != after.contents or before.planes != after.planes {
            return None;
        }
        moved = False;
        for plane in before.planes {
            if not same_point(old.planes[plane].normal, new.planes[plane].normal)
                or abs(old.planes[plane].distance - new.planes[plane].distance) > 0.0001
            {
                moved = True;
            }
        }
        if moved {
            if index not in world.brushes {
                return None;
            }
            found.brushes.append(index);
        }
    }
    return found;
}

impl take_changes(old: Bsp, new: Bsp, changes: LiveChanges) {
    for index in changes.faces {
        old.faces[index] = new.faces[index];
    }
    for index in changes.brushes {
        for plane in old.brushes[index].planes {
            old.planes[plane] = new.planes[plane];
        }
    }
    for (index, model) in enumerate(old.models) {
        model.mins = new.models[index].mins;
        model.maxs = new.models[index].maxs;
    }
    if old.leaves and new.leaves {
        old.leaves[0].mins = new.leaves[0].mins;
        old.leaves[0].maxs = new.leaves[0].maxs;
    }
}
