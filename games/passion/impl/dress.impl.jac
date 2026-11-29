impl Dressing.add_lamp(space: Space, lamp: Lamp3) {
    self.lamps.append(lamp);
    self.lit[space.id] = self.lit.get(space.id, 0) + 1;
}

impl box_brush(
    low: Vec3, high: Vec3, materials: list[str], scale: float, glowing: list[int] = []
) -> list[Side] {
    faces = [
        (Vec3(x=1.0), high.x),
        (Vec3(x=-1.0), -low.x),
        (Vec3(y=1.0), high.y),
        (Vec3(y=-1.0), -low.y),
        (Vec3(z=1.0), high.z),
        (Vec3(z=-1.0), -low.z),
    ];
    sides: list[Side] = [];
    for (index, face) in enumerate(faces) {
        normal = face[0];
        side = Side(
            plane=Plane3(normal=normal, dist=face[1]),
            material=materials[index],
            mapping=classic_mapping(normal, 0.0, 0.0, 0.0, scale, scale),
        );
        if index in glowing {
            side.flags = 1;
            side.value = GLOW_VALUE;
        }
        sides.append(side);
    }
    return sides;
}

impl plain_box(low: Vec3, high: Vec3, material: str, scale: float) -> list[Side] {
    return box_brush(
        low, high, [material, material, material, material, material, material], scale
    );
}

impl direction_step(direction: int) -> list[int] {
    if direction == 0 {
        return [1, 0];
    }
    if direction == 1 {
        return [-1, 0];
    }
    if direction == 2 {
        return [0, 1];
    }
    return [0, -1];
}

impl wall_strip(
    direction: int, line: int, start: int, finish: int, low: float, high: float, depth: float
) -> list[Vec3] {
    if direction == 0 {
        face = float(line + 1) * CELL;
        return [
            Vec3(x=face - depth, y=float(start) * CELL, z=low),
            Vec3(x=face, y=float(finish + 1) * CELL, z=high),
        ];
    }
    if direction == 1 {
        face = float(line) * CELL;
        return [
            Vec3(x=face, y=float(start) * CELL, z=low),
            Vec3(x=face + depth, y=float(finish + 1) * CELL, z=high),
        ];
    }
    if direction == 2 {
        face = float(line + 1) * CELL;
        return [
            Vec3(x=float(start) * CELL, y=face - depth, z=low),
            Vec3(x=float(finish + 1) * CELL, y=face, z=high),
        ];
    }
    face = float(line) * CELL;
    return [
        Vec3(x=float(start) * CELL, y=face, z=low),
        Vec3(x=float(finish + 1) * CELL, y=face + depth, z=high),
    ];
}

impl run_cell(direction: int, line: int, along: int) -> list[int] {
    if direction < 2 {
        return [line, along];
    }
    return [along, line];
}

impl dress(mass: Massing, spaces: list[Space], dice: Stream) -> Dressing {
    made = Dressing();
    for label in dress_steps(mass, spaces, dice, made) {
        continue;
    }
    return made;
}

impl dress_steps(
    mass: Massing, spaces: list[Space], dice: Stream, made: Dressing
) -> Iterator[str] {
    by_id: dict[int, Space] = {};
    for space in spaces {
        by_id[space.id] = space;
    }
    yield from edge_trim_steps(mass, by_id, made);
    pilasters(mass, by_id, made, dice);
    ceiling_lamps(mass, by_id, made, dice);
    dark_rooms(mass, by_id, made);
    glowing_pits(by_id, made);
    court_lamps(by_id, made);
    hanging_lamps(mass, by_id, made);
    yield "lamps";
    yield from railing_steps(mass, by_id, made);
    window_bars(by_id, made);
    yield "bars";
}

impl owner_space(by_id: dict[int, Space], owner: int) -> Space | None {
    if owner <= 0 or (owner - 1) not in by_id {
        return None;
    }
    return by_id[owner - 1];
}

impl wall_stands(mass: Massing, x: int, y: int, z: int, down: bool) -> bool {
    for lift in range(6) {
        if mass.air(x, y, z - lift if down else z + lift) {
            return False;
        }
    }
    return True;
}

impl tall_room(by_id: dict[int, Space], owner: int) -> bool {
    space = owner_space(by_id, owner);
    return space is not None and space.role not in ["corridor", "window"] and space.h >= 12;
}

impl in_room(by_id: dict[int, Space], owner: int) -> bool {
    space = owner_space(by_id, owner);
    return space is not None and space.role not in ["corridor", "window"];
}

impl edge_trims(mass: Massing, by_id: dict[int, Space], made: Dressing) {
    for label in edge_trim_steps(mass, by_id, made) {
        continue;
    }
}

impl edge_trim_steps(mass: Massing, by_id: dict[int, Space], made: Dressing) -> Iterator[str] {
    for direction in range(4) {
        step = direction_step(direction);
        lines = mass.nx if direction < 2 else mass.ny;
        length = mass.ny if direction < 2 else mass.nx;
        for z in range(mass.nz) {
            if z % 4 == 3 {
                yield "trim";
            }
            for line in range(lines) {
                for top in [False, True] {
                    run_start = -1;
                    run_owner = 0;
                    for along in range(length + 1) {
                        owner = 0;
                        if along < length {
                            cell = run_cell(direction, line, along);
                            cx = cell[0];
                            cy = cell[1];
                            cell_owner = mass.at(cx, cy, z);
                            if cell_owner > 0
                                and wall_stands(mass, cx + step[0], cy + step[1], z, top)
                                and (not top or tall_room(by_id, cell_owner))
                                and in_room(by_id, cell_owner)
                            {
                                if (not top and not mass.air(cx, cy, z - 1))
                                    or (top and not mass.air(cx, cy, z + 1))
                                {
                                    owner = cell_owner;
                                }
                            }
                        }
                        if owner != run_owner {
                            if run_owner > 0 and run_start >= 0 {
                                space = owner_space(by_id, run_owner);
                                if space is not None {
                                    kit = kit_of(space.district);
                                    if top {
                                        low = float(z + 1) * LIFT - TRIM_HIGH;
                                        high = float(z + 1) * LIFT;
                                    } else {
                                        low = float(z) * LIFT;
                                        high = float(z) * LIFT + TRIM_HIGH;
                                    }
                                    corners = wall_strip(
                                        direction, line, run_start, along - 1, low, high, TRIM_DEPTH
                                    );
                                    made.brushes.append(
                                        plain_box(corners[0], corners[1], kit.trim, kit.scale)
                                    );
                                    start_cell = run_cell(direction, line, run_start);
                                    if not top
                                        and space.role != "corridor"
                                        and mass.headroom(start_cell[0], start_cell[1], z) >= 8
                                    {
                                        band = wall_strip(
                                            direction,
                                            line,
                                            run_start,
                                            along - 1,
                                            low,
                                            low + WAINSCOT_HIGH,
                                            3.0,
                                        );
                                        made.brushes.append(
                                            plain_box(band[0], band[1], kit.lower, kit.scale)
                                        );
                                    }
                                }
                            }
                            run_owner = owner;
                            run_start = along;
                        }
                    }
                }
            }
        }
    }
}

impl pilasters(mass: Massing, by_id: dict[int, Space], made: Dressing, dice: Stream) {
    for space in by_id.values() {
        if space.role in ["corridor", "window"] or space.kind in ["shaft", "vault"] {
            continue;
        }
        kit = kit_of(space.district);
        owner = space.id + 1;
        gap = 3;
        lamp_every = 2;
        for direction in range(4) {
            step = direction_step(direction);
            if direction == 0 {
                line = space.x + space.w - 1;
            } elif direction == 1 {
                line = space.x;
            } elif direction == 2 {
                line = space.y + space.d - 1;
            } else {
                line = space.y;
            }
            first = space.y if direction < 2 else space.x;
            last = (space.y + space.d if direction < 2 else space.x + space.w) - 1;
            lines = [line];
            if space.kind == "traced" {
                lines = list(range(space.x, space.x + space.w))
                    if direction < 2
                    else list(range(space.y, space.y + space.d));
            }
            for line in lines {
                for z in range(space.z, space.z + space.h) {
                    count = 0;
                    placed = 0;
                    for along in range(first + 1, last) {
                        cell = run_cell(direction, line, along);
                        cx = cell[0];
                        cy = cell[1];
                        if mass.at(cx, cy, z) != owner or mass.air(cx, cy, z - 1) {
                            count = 0;
                            continue;
                        }
                        rise = mass.headroom(cx, cy, z);
                        if rise < OPEN_HIGH + 1 {
                            count = 0;
                            continue;
                        }
                        whole = True;
                        for up in range(rise) {
                            if mass.air(cx + step[0], cy + step[1], z + up) {
                                whole = False;
                            }
                        }
                        for side in [-1, 1] {
                            near = run_cell(direction, line, along + side);
                            if not mass.standing(near[0], near[1], z)
                                or mass.at(near[0], near[1], z) != owner
                            {
                                whole = False;
                            }
                        }
                        if not whole {
                            count = 0;
                            continue;
                        }
                        count += 1;
                        if count % gap != 2 {
                            continue;
                        }
                        low = float(z) * LIFT;
                        high = float(z + rise) * LIFT;
                        middle = (float(along) + 0.5) * CELL;
                        half = PILASTER_WIDE * 0.5;
                        shaft = pilaster_box(
                            direction, line, middle - half, middle + half, low, high, PILASTER_DEEP
                        );
                        made.brushes.append(plain_box(shaft[0], shaft[1], kit.support, kit.scale));
                        plinth = pilaster_box(
                            direction,
                            line,
                            middle - half - 4.0,
                            middle + half + 4.0,
                            low,
                            low + 24.0,
                            PILASTER_DEEP + 4.0,
                        );
                        made.brushes.append(plain_box(plinth[0], plinth[1], kit.trim, kit.scale));

                        placed += 1;
                        if (placed - 1) % lamp_every == 0 {
                            height = low + min(112.0, max(80.0, (high - low) * 0.45));
                            add_wall_lamp(
                                made, kit, direction, line, middle, height, PILASTER_DEEP, space
                            );
                        }
                    }
                }
            }
        }
    }
}

impl pilaster_box(
    direction: int, line: int, start: float, finish: float, low: float, high: float, depth: float
) -> list[Vec3] {
    if direction == 0 {
        face = float(line + 1) * CELL;
        return [Vec3(x=face - depth, y=start, z=low), Vec3(x=face, y=finish, z=high)];
    }
    if direction == 1 {
        face = float(line) * CELL;
        return [Vec3(x=face, y=start, z=low), Vec3(x=face + depth, y=finish, z=high)];
    }
    if direction == 2 {
        face = float(line + 1) * CELL;
        return [Vec3(x=start, y=face - depth, z=low), Vec3(x=finish, y=face, z=high)];
    }
    face = float(line) * CELL;
    return [Vec3(x=start, y=face, z=low), Vec3(x=finish, y=face + depth, z=high)];
}

impl facing_side(direction: int) -> int {
    if direction == 0 {
        return 1;
    }
    if direction == 1 {
        return 0;
    }
    if direction == 2 {
        return 3;
    }
    return 2;
}

impl add_wall_lamp(
    made: Dressing,
    kit: Kit,
    direction: int,
    line: int,
    middle: float,
    height: float,
    depth: float,
    space: Space,
) {
    fixture = pilaster_box(
        direction, line, middle - 8.0, middle + 8.0, height - 8.0, height + 8.0, depth + 4.0
    );
    glow = facing_side(direction);
    made.brushes.append(
        box_brush(
            fixture[0],
            fixture[1],
            [kit.trim, kit.trim, kit.trim, kit.trim, kit.trim, kit.trim][:glow]
                + [kit.light]
                + [kit.trim, kit.trim, kit.trim, kit.trim, kit.trim, kit.trim][glow + 1:],
            kit.scale,
            [glow],
        ),
    );
    out = depth + 28.0;
    step = direction_step(direction);
    if direction < 2 {
        face = float(line + 1) * CELL if direction == 0 else float(line) * CELL;
        x = face - float(step[0]) * out;
        y = middle;
    } else {
        face = float(line + 1) * CELL if direction == 2 else float(line) * CELL;
        x = middle;
        y = face - float(step[1]) * out;
    }
    made.add_lamp(
        space, Lamp3(x=x, y=y, z=height, level=lamp_strength(kit, space), color=kit.lamp_color)
    );
}

impl lamp_strength(kit: Kit, space: Space) -> int {
    return int(float(kit.lamp_level) * (1.0 - 0.3 * max(0.0, min(1.0, space.tension))));
}

impl ceiling_lamps(mass: Massing, by_id: dict[int, Space], made: Dressing, dice: Stream) {
    for space in by_id.values() {
        kit = kit_of(space.district);
        owner = space.id + 1;
        corridor = space.role == "corridor";
        if corridor or space.role == "window" or made.lit.get(space.id, 0) > 0 {
            continue;
        }
        gap = 4 if corridor else 5;
        for cz in range(space.z, space.z + space.h) {
            for cy in range(space.y, space.y + space.d) {
                for cx in range(space.x, space.x + space.w) {
                    if mass.at(cx, cy, cz) != owner
                        or mass.air(cx, cy, cz + 1)
                        or not mass.air(cx, cy, cz - 1)
                    {
                        continue;
                    }
                    if (cx % gap) != (gap // 2) or (cy % gap) != (gap // 2) {
                        continue;
                    }
                    if corridor and not (mass.air(cx + 1, cy, cz) and mass.air(cx, cy + 1, cz)) {
                        continue;
                    }
                    floor = cz;
                    while floor > 0 and mass.air(cx, cy, floor - 1) {
                        floor -= 1;
                    }
                    reach = cz + 1 - floor;
                    if reach > 18 or space.sky {
                        continue;
                    }
                    top = float(cz + 1) * LIFT;
                    x = float(cx) * CELL + (CELL if corridor else CELL * 0.5);
                    y = float(cy) * CELL + (CELL if corridor else CELL * 0.5);
                    panel_low = Vec3(x=x - 12.0, y=y - 12.0, z=top - 6.0);
                    panel_high = Vec3(x=x + 12.0, y=y + 12.0, z=top);
                    made.brushes.append(
                        box_brush(
                            panel_low,
                            panel_high,
                            [kit.trim, kit.trim, kit.trim, kit.trim, kit.trim, kit.light],
                            kit.scale,
                            [5],
                        ),
                    );
                    made.add_lamp(
                        space,
                        Lamp3(
                            x=x,
                            y=y,
                            z=top - 28.0,
                            level=int(
                                float(lamp_strength(kit, space)) * (0.8 if corridor else 1.0)
                            ),
                            color=kit.lamp_color,
                        ),
                    );
                }
            }
        }
    }
}

impl dark_rooms(mass: Massing, by_id: dict[int, Space], made: Dressing) {
    for space in by_id.values() {
        if space.role in ["corridor", "window"] or made.lit.get(space.id, 0) > 0 {
            continue;
        }
        kit = kit_of(space.district);
        for level in space.levels {
            x = space.middle_x() * CELL;
            y = space.middle_y() * CELL;
            if space.stage and level == space.levels[0] {
                x = (float(space.stage[0]) + 0.5) * CELL;
                y = (float(space.stage[1]) + 0.5) * CELL;
            }
            made.add_lamp(
                space,
                Lamp3(
                    x=x,
                    y=y,
                    z=float(level) * LIFT + 96.0,
                    level=lamp_strength(kit, space),
                    color=kit.lamp_color,
                ),
            );
        }
    }
}

impl window_bars(by_id: dict[int, Space], made: Dressing) {
    for space in by_id.values() {
        if space.role != "window" {
            continue;
        }
        kit = kit_of(space.district);
        low = float(space.z) * LIFT;
        high = float(space.z + space.h) * LIFT;
        along_x = space.kind == "window_x";
        if along_x {
            middle = (float(space.x) + float(space.w) * 0.5) * CELL;
            start = float(space.y) * CELL;
            finish = float(space.y + space.d) * CELL;
            at = start + 12.0;
            while at < finish - 4.0 {
                made.brushes.append(
                    plain_box(
                        Vec3(x=middle - 3.0, y=at - 3.0, z=low),
                        Vec3(x=middle + 3.0, y=at + 3.0, z=high),
                        kit.support,
                        kit.scale,
                    ),
                );
                at += 22.0;
            }
            made.brushes.append(
                plain_box(
                    Vec3(x=middle - 4.0, y=start, z=low),
                    Vec3(x=middle + 4.0, y=finish, z=low + 6.0),
                    kit.trim,
                    kit.scale,
                ),
            );
        } else {
            middle = (float(space.y) + float(space.d) * 0.5) * CELL;
            start = float(space.x) * CELL;
            finish = float(space.x + space.w) * CELL;
            at = start + 12.0;
            while at < finish - 4.0 {
                made.brushes.append(
                    plain_box(
                        Vec3(x=at - 3.0, y=middle - 3.0, z=low),
                        Vec3(x=at + 3.0, y=middle + 3.0, z=high),
                        kit.support,
                        kit.scale,
                    ),
                );
                at += 22.0;
            }
            made.brushes.append(
                plain_box(
                    Vec3(x=start, y=middle - 4.0, z=low),
                    Vec3(x=finish, y=middle + 4.0, z=low + 6.0),
                    kit.trim,
                    kit.scale,
                ),
            );
        }
    }
}

impl kept_cell(space: Space, x: int, y: int, z: int) -> bool {
    for cell in space.kept {
        if abs(cell[0] - x) <= 1 and abs(cell[1] - y) <= 1 and abs(cell[2] - z) <= 1 {
            return True;
        }
    }
    return False;
}

impl court_lamps(by_id: dict[int, Space], made: Dressing) {
    for space in by_id.values() {
        if not space.sky {
            continue;
        }
        kit = kit_of(space.district);
        for (fx, fy) in [(0.35, 0.35), (0.65, 0.65), (0.35, 0.65), (0.65, 0.35)] {
            made.add_lamp(
                space,
                Lamp3(
                    x=(float(space.x) + float(space.w) * fx) * CELL,
                    y=(float(space.y) + float(space.d) * fy) * CELL,
                    z=float(space.z) * LIFT + 160.0,
                    level=lamp_strength(kit, space) + 40,
                    color="255 250 235",
                ),
            );
        }
    }
}

impl dark_floor_lamps(
    mass: Massing,
    spaces: list[Space],
    made: Dressing,
    sources: list[list[float]],
    wet: dict[int, int],
) {
    by_id = {space.id: space for space in spaces};
    shining: dict[int, list[list[float]]] = {};
    for lamp in [[lamp.x, lamp.y, lamp.z, float(lamp.level)] for lamp in made.lamps] + sources {
        shining.setdefault(
            int(lamp[0] / CELL) // 16 * 65536 + int(lamp[1] / CELL) // 16, []
        ).append(lamp);
    }
    for cz in range(1, mass.nz - 1) {
        for cy in range(1, mass.ny - 1, 3) {
            for cx in range(1, mass.nx - 1, 3) {
                owner = mass.at(cx, cy, cz);
                if owner <= 0
                    or mass.air(cx, cy, cz - 1)
                    or not mass.air(cx, cy, cz + 2)
                    or not mass.air(cx, cy, cz + 3)
                {
                    continue;
                }
                if (cz * mass.ny + cy) * mass.nx + cx in wet {
                    continue;
                }
                space = by_id.get(owner - 1, None);
                if space is None or space.role == "window" {
                    continue;
                }
                x = (float(cx) + 0.5) * CELL;
                y = (float(cy) + 0.5) * CELL;
                z = float(cz) * LIFT + 32.0;
                lit = False;
                block_x = cx // 16;
                block_y = cy // 16;
                for bx in [block_x - 1, block_x, block_x + 1] {
                    for by_y in [block_y - 1, block_y, block_y + 1] {
                        for lamp in shining.get(bx * 65536 + by_y, []) {
                            reach = lamp[3] - DARK_FLOOR_SHINE;
                            near = (lamp[0] - x) * (lamp[0] - x)
                                + (lamp[1] - y) * (lamp[1] - y)
                                + (lamp[2] - z) * (lamp[2] - z);
                            if near <= reach * reach and clear_line(mass, lamp, x, y, z) {
                                lit = True;
                                break;
                            }
                        }
                        if lit {
                            break;
                        }
                    }
                    if lit {
                        break;
                    }
                }
                if lit {
                    continue;
                }
                top = cz + 3;
                while top < cz + 9 and mass.air(cx, cy, top + 1) {
                    top += 1;
                }
                kit = kit_of(space.district);
                level = max(lamp_strength(kit, space), 280);
                hung = float(top) * LIFT + 4.0;
                made.add_lamp(space, Lamp3(x=x, y=y, z=hung, level=level, color=kit.lamp_color));
                shining.setdefault(block_x * 65536 + block_y, []).append([
                    x,
                    y,
                    hung,
                    float(level),
                ]);
            }
        }
    }
}

impl clear_line(mass: Massing, lamp: list[float], x: float, y: float, z: float) -> bool {
    span = max(abs(lamp[0] - x) / CELL, abs(lamp[1] - y) / CELL, abs(lamp[2] - z) / LIFT);
    steps = int(span * 2.0) + 1;
    for step in range(1, steps) {
        part = float(step) / float(steps);
        if not mass.air(
            int((x + (lamp[0] - x) * part) / CELL),
            int((y + (lamp[1] - y) * part) / CELL),
            int((z + (lamp[2] - z) * part) / LIFT),
        ) {
            return False;
        }
    }
    return True;
}

impl hanging_lamps(mass: Massing, by_id: dict[int, Space], made: Dressing) {
    for space in by_id.values() {
        if space.role in ["corridor", "window"] or space.sky or space.w * space.d < 110 {
            continue;
        }
        kit = kit_of(space.district);
        owner = space.id + 1;
        for level in space.levels {
            for cy in range(space.y + 3, space.y + space.d - 2, 6) {
                for cx in range(space.x + 3, space.x + space.w - 2, 6) {
                    if mass.at(cx, cy, level) != owner
                        or not mass.standing(cx, cy, level)
                        or mass.headroom(cx, cy, level) < 10
                    {
                        continue;
                    }
                    made.add_lamp(
                        space,
                        Lamp3(
                            x=(float(cx) + 0.5) * CELL,
                            y=(float(cy) + 0.5) * CELL,
                            z=float(level) * LIFT + 136.0,
                            level=int(float(lamp_strength(kit, space)) * 0.9),
                            color=kit.lamp_color,
                        ),
                    );
                }
            }
        }
    }
}

impl glowing_pits(by_id: dict[int, Space], made: Dressing) {
    for space in by_id.values() {
        if not space.deadly or space.flood <= 0 {
            continue;
        }
        kit = kit_of(space.district);
        hot = "lava" in kit.liquid.lower();
        color = "255 140 60" if hot else "150 255 120";
        for (fx, fy) in [(0.3, 0.3), (0.7, 0.7), (0.3, 0.7), (0.7, 0.3)] {
            made.add_lamp(
                space,
                Lamp3(
                    x=(float(space.x) + float(space.w) * fx) * CELL,
                    y=(float(space.y) + float(space.d) * fy) * CELL,
                    z=float(space.z + space.flood) * LIFT + 40.0,
                    level=160,
                    color=color,
                ),
            );
        }
    }
}

impl railings(mass: Massing, by_id: dict[int, Space], made: Dressing) {
    for label in railing_steps(mass, by_id, made) {
        continue;
    }
}

impl railing_steps(mass: Massing, by_id: dict[int, Space], made: Dressing) -> Iterator[str] {
    for direction in range(4) {
        step = direction_step(direction);
        lines = mass.nx if direction < 2 else mass.ny;
        length = mass.ny if direction < 2 else mass.nx;
        for z in range(1, mass.nz) {
            if z % 4 == 0 {
                yield "railing";
            }
            for line in range(lines) {
                run_start = -1;
                run_owner = 0;
                for along in range(length + 1) {
                    owner = 0;
                    if along < length {
                        cell = run_cell(direction, line, along);
                        cx = cell[0];
                        cy = cell[1];
                        cell_owner = mass.at(cx, cy, z);
                        space = owner_space(by_id, cell_owner);
                        if space is not None
                            and space.role not in ["corridor", "window"]
                            and mass.standing(cx, cy, z)
                            and mass.standing(cx - step[0], cy - step[1], z)
                            and not kept_cell(space, cx, cy, z)
                        {
                            nx_ = cx + step[0];
                            ny_ = cy + step[1];
                            if mass.air(nx_, ny_, z)
                                and mass.air(nx_, ny_, z - 1)
                                and mass.air(nx_, ny_, z - 2)
                                and mass.air(nx_, ny_, z - 3)
                                and mass.headroom(cx, cy, z) >= 4
                            {
                                owner = cell_owner;
                            }
                        }
                    }
                    if owner != run_owner {
                        if run_owner > 0 and run_start >= 0 {
                            space = owner_space(by_id, run_owner);
                            if space is not None {
                                kit = kit_of(space.district);
                                corners = wall_strip(
                                    direction,
                                    line,
                                    run_start,
                                    along - 1,
                                    float(z) * LIFT,
                                    float(z) * LIFT + RAIL_HIGH,
                                    RAIL_DEPTH,
                                );
                                made.brushes.append(
                                    plain_box(corners[0], corners[1], kit.trim, kit.scale)
                                );
                            }
                        }
                        run_owner = owner;
                        run_start = along;
                    }
                }
            }
        }
    }
}
