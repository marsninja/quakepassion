impl shell_brushes(mass: Massing, spaces: dict[int, Space]) -> list[list[Side]] {
    found: list[list[Side]] = [];
    for label in shell_brush_steps(mass, spaces, found) {
        continue;
    }
    return found;
}

impl shell_brush_steps(
    mass: Massing, spaces: dict[int, Space], found: list[list[Side]]
) -> Iterator[str] {
    boxes: list[CellBox] = [];
    yield from shell_steps(mass, boxes);
    for (number, box) in enumerate(boxes) {
        if number % 96 == 95 {
            yield "brushes";
        }
        space = spaces.get(box.owner, None);
        if space is None {
            continue;
        }
        kit = kit_of(space.district);
        looks = kit_surfaces(kit, space.variant);
        ceiling = looks[2];
        glowing: list[int] = [];
        if space.sky and box.z0 >= space.z + space.h {
            ceiling = kit.sky;
            glowing = [5];
        }
        wall = looks[0];
        floor = looks[1];
        materials = [wall, wall, wall, wall, floor, ceiling];
        for side in range(6) {
            if not side_sees_air(mass, box, side) {
                materials[side] = "caulk";
            }
        }
        found.append(
            box_brush(
                box.low(),
                box.high(),
                materials,
                kit.scale,
                [side for side in glowing if materials[side] != "caulk"],
            ),
        );
    }
}

impl side_sees_air(mass: Massing, box: CellBox, side: int) -> bool {
    x0 = box.x0;
    x1 = box.x1;
    y0 = box.y0;
    y1 = box.y1;
    z0 = box.z0;
    z1 = box.z1;
    if side == 0 {
        x0 = box.x1;
        x1 = box.x1 + 1;
    } elif side == 1 {
        x0 = box.x0 - 1;
        x1 = box.x0;
    } elif side == 2 {
        y0 = box.y1;
        y1 = box.y1 + 1;
    } elif side == 3 {
        y0 = box.y0 - 1;
        y1 = box.y0;
    } elif side == 4 {
        z0 = box.z1;
        z1 = box.z1 + 1;
    } else {
        z0 = box.z0 - 1;
        z1 = box.z0;
    }
    for z in range(z0, z1) {
        for y in range(y0, y1) {
            for x in range(x0, x1) {
                if mass.air(x, y, z) {
                    return True;
                }
            }
        }
    }
    return False;
}

impl lamp_item(lamp: Lamp3) -> MapItem {
    return MapItem(
        fields={
            "classname": "light",
            "origin": str(int(lamp.x)) + " " + str(int(lamp.y)) + " " + str(int(lamp.z)),
            "light": str(lamp.level),
            "_color": lamp.color,
        },
    );
}

impl map_items(
    mass: Massing, spaces: list[Space], dressing: Dressing, extra: list[MapItem], message: str = ""
) -> list[MapItem] {
    items: list[MapItem] = [];
    for label in map_item_steps(mass, spaces, dressing, extra, message, items) {
        continue;
    }
    return items;
}

impl sky_kit(spaces: list[Space]) -> Kit | None {
    areas: dict[str, int] = {};
    best: Kit | None = None;
    for space in spaces {
        if not space.sky {
            continue;
        }
        kit = kit_of(space.district);
        areas[kit.name] = areas.get(kit.name, 0) + space.w * space.d;
        if best is None or areas[kit.name] > areas[best.name] {
            best = kit;
        }
    }
    return best;
}

impl map_item_steps(
    mass: Massing,
    spaces: list[Space],
    dressing: Dressing,
    extra: list[MapItem],
    message: str,
    items: list[MapItem],
) -> Iterator[str] {
    by_id: dict[int, Space] = {};
    for space in spaces {
        by_id[space.id] = space;
    }
    world = MapItem(
        fields={
            "classname": "worldspawn",
            "message": message,
            "_minlight": "8",
            "_bounce": "1",
            "_falloff": "linear",
            "generator": "passion",
        },
    );
    open_kit = sky_kit(spaces);
    if open_kit is not None {
        world.fields["_sky"] = open_kit.sky;
        world.fields["_sky_source"] = open_kit.source;
    }
    shell: list[list[Side]] = [];
    yield from shell_brush_steps(mass, by_id, shell);
    world.brushes = shell;
    for space in spaces {
        if space.flood <= 0 {
            continue;
        }
        kit = kit_of(space.district);
        material = kit.liquid if space.deadly else kit_water(kit);
        low = Vec3(x=float(space.x) * CELL, y=float(space.y) * CELL, z=float(space.z) * LIFT);
        high = Vec3(
            x=float(space.x + space.w) * CELL,
            y=float(space.y + space.d) * CELL,
            z=float(space.z + space.flood) * LIFT - 4.0,
        );
        liquid = box_brush(
            low, high, [material, material, material, material, material, material], 1.0
        );
        lowered = material.lower();
        contents = 8 if "lava" in lowered else (16 if "slime" in lowered else 32);
        for side in liquid {
            side.contents = contents;
        }
        world.brushes.append(liquid);
    }
    for brush in dressing.brushes {
        world.brushes.append(brush);
    }
    items.append(world);
    for lamp in dressing.lamps {
        items.append(lamp_item(lamp));
    }
    for item in extra {
        items.append(item);
    }
    yield "items";
}

impl start_item(space: Space) -> MapItem {
    x = (float(space.stage[0]) + 0.5) * CELL;
    y = (float(space.stage[1]) + 0.5) * CELL;
    z = float(space.stage[2]) * LIFT + 24.0;
    return MapItem(
        fields={
            "classname": "info_player_start",
            "origin": str(int(x)) + " " + str(int(y)) + " " + str(int(z)),
            "angle": "90",
        },
    );
}
