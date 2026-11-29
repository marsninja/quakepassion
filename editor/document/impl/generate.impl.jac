impl mirror_axes(fields: dict[str, str]) -> list[str] {
    named = fields.get("_mirror", "");
    return [axis for axis in ["x", "y", "z"] if axis in named] if named.strip("xyz") == "" else [];
}

impl copies_asked(fields: dict[str, str]) -> int {
    words = fields.get("_copies", "0").strip();
    return min(256, int(words)) if words.isdigit() else 0;
}

impl duplicates(fields: dict[str, str]) -> bool {
    return copies_asked(fields) > 0
        or len(mirror_axes(fields)) > 0
        or bool(fields.get("_at", ""))
        or bool(fields.get("_path", ""));
}

impl brushes_middle(brushes: list[list[Side]]) -> Vec3 {
    far = 1000000.0;
    low = Vec3(x=far, y=far, z=far);
    high = Vec3(x=-far, y=-far, z=-far);
    for sides in brushes {
        box = windings_bounds(brush_windings(sides));
        if box is not None {
            low = Vec3(x=min(low.x, box[0].x), y=min(low.y, box[0].y), z=min(low.z, box[0].z));
            high = Vec3(x=max(high.x, box[1].x), y=max(high.y, box[1].y), z=max(high.z, box[1].z));
        }
    }
    if low.x > high.x {
        return Vec3();
    }
    return low.add(high).scale(0.5);
}

impl placed(brushes: list[list[Side]], pivot: Vec3, yaw: float, delta: Vec3) -> list[list[Side]] {
    result: list[list[Side]] = [];
    for sides in brushes {
        image = sides;
        if yaw != 0.0 {
            image = [side_turned(side, pivot, yaw) for side in image];
        }
        if delta.length() > 0.0 {
            image = [side_moved(side, delta) for side in image];
        }
        result.append(image);
    }
    return result;
}

impl path_spots(corners: list[Vec3], tile: float) -> list[list[float]] {
    found: list[list[float]] = [];
    if tile <= 0.0 or len(corners) < 2 {
        return found;
    }
    last = len(corners) - 1;
    for index in range(last) {
        leg = corners[index + 1].sub(corners[index]);
        long = leg.length();
        if long < 0.001 {
            continue;
        }
        way = leg.scale(1.0 / long);
        facing = math.atan2(way.y, way.x);
        before = tile * 0.5 if index > 0 else 0.0;
        after = tile * 0.5 if index + 1 < last else 0.0;
        fit = int((long - before - after + 0.001) / tile);
        slack = (long - before - after - float(fit) * tile) * 0.5;
        for place in range(fit) {
            at = corners[index].add(way.scale(before + slack + tile * (float(place) + 0.5)));
            found.append([at.x, at.y, at.z, facing]);
        }
        if index + 1 < last {
            onward = corners[index + 2].sub(corners[index + 1]);
            if onward.length() > 0.001 {
                both = way.add(onward.normalized());
                turned = math.atan2(both.y, both.x)
                    if both.length() > 0.001
                    else math.atan2(onward.y, onward.x);
                bend = corners[index + 1];
                found.append([bend.x, bend.y, bend.z, turned]);
            }
        }
    }
    return found;
}

impl named_items(others: list[MapItem], name: str) -> list[MapItem] {
    return [other for other in others if name and other.fields.get("targetname", "") == name];
}

impl image_sets(
    fields: dict[str, str], brushes: list[list[Side]], others: list[MapItem]
) -> list[list[list[Side]]] {
    made: list[list[list[Side]]] = [];
    if not duplicates(fields) or len(brushes) == 0 {
        return made;
    }
    offset = read_vector(fields.get("_offset", ""));
    step = offset if offset is not None else Vec3();
    turn = 0.0;
    try {
        turn = math.radians(float(fields.get("_turn", "0")));
    } except ValueError {
        turn = 0.0;
    }
    about = fields.get("_axis", "z");
    axis = 0 if about == "x" else (1 if about == "y" else 2);
    grown = read_vector(fields.get("_grow", ""));
    if grown is None {
        try {
            every = float(fields.get("_grow", "1"));
            grown = Vec3(x=every, y=every, z=every);
        } except ValueError {
            grown = Vec3(x=1.0, y=1.0, z=1.0);
        }
    }
    if grown.x <= 0.0 or grown.y <= 0.0 or grown.z <= 0.0 {
        grown = Vec3(x=1.0, y=1.0, z=1.0);
    }
    growing = grown.x != 1.0 or grown.y != 1.0 or grown.z != 1.0;
    named = read_vector(fields.get("_pivot", ""));
    pivot = named if named is not None else brushes_middle(brushes);
    for copy in range(1, copies_asked(fields) + 1) {
        image_set: list[list[Side]] = [];
        for sides in brushes {
            image = sides;
            if growing {
                factors = Vec3(
                    x=math.pow(grown.x, float(copy)),
                    y=math.pow(grown.y, float(copy)),
                    z=math.pow(grown.z, float(copy)),
                );
                image = [side_stretched(side, pivot, factors) for side in image];
            }
            if turn != 0.0 {
                image = [
                    (
                        side_turned(side, pivot, turn * float(copy))
                            if axis == 2
                            else side_spun(side, pivot, axis, turn * float(copy))
                    )
                    for side in image
                ];
            }
            if step.length() > 0.0 {
                image = [side_moved(side, step.scale(float(copy))) for side in image];
            }
            image_set.append(image);
        }
        made.append(image_set);
    }
    for spot in named_items(others, fields.get("_at", "")) {
        at = read_vector(spot.fields.get("origin", ""));
        if at is None {
            continue;
        }
        facing = 0.0;
        try {
            facing = math.radians(float(spot.fields.get("angle", "0")));
        } except ValueError {
            facing = 0.0;
        }
        made.append(placed(brushes, pivot, facing, at.sub(pivot)));
    }
    corners: list[Vec3] = [];
    seen: list[str] = [];
    name = fields.get("_path", "");
    while name and name not in seen and len(corners) < 64 {
        seen.append(name);
        found = named_items(others, name);
        if len(found) == 0 {
            break;
        }
        corner = read_vector(found[0].fields.get("origin", ""));
        if corner is None {
            break;
        }
        corners.append(corner);
        name = found[0].fields.get("target", "");
    }
    tile = 0.0;
    try {
        tile = float(fields.get("_tile", "0"));
    } except ValueError {
        tile = 0.0;
    }
    if tile > 0.0 {
        for laid in path_spots(corners, tile) {
            made.append(
                placed(brushes, pivot, laid[3], Vec3(x=laid[0], y=laid[1], z=laid[2]).sub(pivot))
            );
        }
    } else {
        for index in range(len(corners)) {
            ahead = corners[index + 1].sub(corners[index])
                if index + 1 < len(corners)
                else (corners[index].sub(corners[index - 1]) if index > 0 else Vec3(x=1.0));
            made.append(
                placed(brushes, pivot, math.atan2(ahead.y, ahead.x), corners[index].sub(pivot))
            );
        }
    }
    cycle = fields.get("_materials", "").split();
    if len(cycle) > 0 {
        for index in range(len(made)) {
            made[index] = [
                [side_like(side, cycle[index % len(cycle)]) for side in sides]
                for sides in made[index]
            ];
        }
    }
    axes = mirror_axes(fields);
    whole = [brushes] + list(made);
    for mask in range(1, 1 << len(axes)) {
        factors = Vec3(x=1.0, y=1.0, z=1.0);
        for bit in range(len(axes)) {
            if mask & (1 << bit) != 0 {
                factors = Vec3(
                    x=-1.0 if axes[bit] == "x" else factors.x,
                    y=-1.0 if axes[bit] == "y" else factors.y,
                    z=-1.0 if axes[bit] == "z" else factors.z,
                );
            }
        }
        for one in whole {
            made.append([
                [side_stretched(side, pivot, factors) for side in sides]
                for sides in one
            ]);
        }
    }
    return made;
}

impl image_brushes(fields: dict[str, str], brushes: list[list[Side]]) -> list[list[Side]] {
    flat: list[list[Side]] = [];
    for image_set in image_sets(fields, brushes, []) {
        for sides in image_set {
            flat.append(sides);
        }
    }
    return flat;
}

impl counted_name(name: str, more: int) -> str {
    stem = name.rstrip("0123456789");
    digits = name[len(stem):];
    return stem + str((int(digits) if digits else 1) + more);
}

impl with_images(
    items: list[MapItem], found: dict[int, list[list[list[Side]]]] = {}
) -> list[MapItem] {
    result: list[MapItem] = [];
    for (index, read) in enumerate(items) {
        if not duplicates(read.fields) or (len(read.brushes) == 0 and index not in found) {
            result.append(read);
            continue;
        }
        sets = found[index] if index in found else image_sets(read.fields, read.brushes, items);
        kind = read.fields.get("classname", "");
        if read.fields.get("_each", "0").strip() == "1"
            and kind != "worldspawn"
            and kind != "func_group"
        {
            result.append(read);
            for index in range(len(sets)) {
                fields: dict[str, str] = {};
                for (key, value) in read.fields.items() {
                    if key in DUPLICATOR_KEYS {
                        continue;
                    }
                    fields[key] = counted_name(value, index + 1)
                        if key in ["targetname", "target", "killtarget"]
                        else value;
                }
                result.append(MapItem(fields=fields, brushes=sets[index]));
            }
            continue;
        }
        flat = list(read.brushes);
        for image_set in sets {
            for sides in image_set {
                flat.append(sides);
            }
        }
        result.append(MapItem(fields=read.fields, brushes=flat));
    }
    return result;
}

impl digs(fields: dict[str, str]) -> bool {
    return fields.get(DIGGER_KEY, "0").strip() == "1";
}

impl with_holes(items: list[MapItem]) -> list[MapItem] {
    cutters: list[list[Side]] = [];
    for read in items {
        if digs(read.fields) {
            for brush in read.brushes {
                cutters.append(brush);
            }
        }
    }
    if len(cutters) == 0 {
        return items;
    }
    result: list[MapItem] = [];
    for read in items {
        if digs(read.fields) {
            continue;
        }
        left: list[list[Side]] = [];
        for brush in read.brushes {
            pieces: list[list[Side]] = [brush];
            cut = False;
            for cutter in cutters {
                after: list[list[Side]] = [];
                for piece in pieces {
                    carved = carve_sides(piece, cutter);
                    if carved is None {
                        after.append(piece);
                    } else {
                        cut = True;
                        for part in carved {
                            after.append(part);
                        }
                    }
                }
                pieces = after;
            }
            for piece in (joined_pieces(pieces) if cut else pieces) {
                left.append(piece);
            }
        }
        result.append(MapItem(fields=read.fields, brushes=left));
    }
    return result;
}

impl maker_numbers(fields: dict[str, str], key: str) -> list[float] {
    found: list[float] = [];
    for word in fields.get(key, "").split() {
        try {
            found.append(float(word));
        } except ValueError {
            return [];
        }
    }
    return found if len(found) > 0 and found[0] > 0.0 else [];
}

impl makes(fields: dict[str, str]) -> bool {
    for key in MAKER_KEYS {
        if len(maker_numbers(fields, key)) > 0 {
            return True;
        }
    }
    return False;
}

impl made_brushes(fields: dict[str, str], sides: list[Side]) -> list[list[Side]] {
    shell = maker_numbers(fields, "_hollow");
    if len(shell) > 0 {
        walls = hollow_sides(sides, shell[0]);
        return walls if len(walls) > 0 else [sides];
    }
    upright = maker_numbers(fields, "_walls");
    if len(upright) > 0 {
        inner: list[Side] = [];
        for side in sides {
            if abs(side.plane.normal.z) > 0.7 {
                inner.append(side);
            } else {
                inner.append(
                    Side(
                        plane=Plane3(normal=side.plane.normal, dist=side.plane.dist - upright[0]),
                        material=side.material,
                        mapping=side.mapping,
                    ),
                );
            }
        }
        stood = carve_sides(sides, inner);
        return stood if stood is not None and len(stood) > 0 else [sides];
    }
    curve = maker_numbers(fields, "_arch");
    box = windings_bounds(brush_windings(sides));
    if len(curve) > 0 and box is not None {
        return arch_brushes(
            box[0],
            box[1],
            int(curve[0]),
            curve[1] if len(curve) > 1 and curve[1] > 0.0 else 16.0,
            sides[0].material,
        );
    }
    return [sides];
}

impl with_makers(items: list[MapItem]) -> list[MapItem] {
    result: list[MapItem] = [];
    for read in items {
        if not makes(read.fields) {
            result.append(read);
            continue;
        }
        built: list[list[Side]] = [];
        for brush in read.brushes {
            for piece in made_brushes(read.fields, brush) {
                built.append(piece);
            }
        }
        plain = {key: value for (key, value) in read.fields.items() if key not in MAKER_KEYS};
        result.append(MapItem(fields=plain, brushes=built, patches=read.patches));
    }
    return result;
}

impl map_box(items: list[MapItem]) -> list[Vec3] | None {
    far = 1000000.0;
    low = Vec3(x=far, y=far, z=far);
    high = Vec3(x=-far, y=-far, z=-far);
    for item in items {
        for sides in item.brushes {
            box = windings_bounds(brush_windings(sides));
            if box is not None {
                low = Vec3(x=min(low.x, box[0].x), y=min(low.y, box[0].y), z=min(low.z, box[0].z));
                high = Vec3(
                    x=max(high.x, box[1].x), y=max(high.y, box[1].y), z=max(high.z, box[1].z)
                );
            }
        }
        stands = read_vector(item.fields.get("origin", ""));
        if stands is not None {
            low = Vec3(x=min(low.x, stands.x), y=min(low.y, stands.y), z=min(low.z, stands.z));
            high = Vec3(x=max(high.x, stands.x), y=max(high.y, stands.y), z=max(high.z, stands.z));
        }
    }
    return [low, high] if low.x <= high.x else None;
}

impl map_shifted(items: list[MapItem], delta: Vec3) -> list[MapItem] {
    made: list[MapItem] = [];
    for item in items {
        fields = dict(item.fields);
        stands = read_vector(fields.get("origin", ""));
        if stands is not None {
            fields["origin"] = write_vector(stands.add(delta));
        }
        made.append(MapItem(fields=fields, brushes=placed(item.brushes, Vec3(), 0.0, delta)));
    }
    return made;
}

impl prefab_overridden(items: list[MapItem], fields: dict[str, str]) -> list[MapItem] {
    pairs = fields.get("_swap", "").split();
    puts: list[list[str]] = [];
    for part in fields.get("_put", "").split(";") {
        words = part.split();
        if len(words) >= 3 {
            puts.append([words[0], words[1], " ".join(words[2:])]);
        }
    }
    suffix = fields.get("_names", "").strip();
    if len(pairs) < 2 and len(puts) == 0 and not suffix {
        return items;
    }
    made: list[MapItem] = [];
    for item in items {
        kept = dict(item.fields);
        for put in puts {
            if kept.get("classname", "") == put[0] or kept.get("targetname", "") == put[0] {
                kept[put[1]] = put[2];
            }
        }
        if suffix {
            for key in ["targetname", "target", "killtarget"] {
                if kept.get(key, "") {
                    kept[key] = kept[key] + suffix;
                }
            }
        }
        brushes: list[list[Side]] = [];
        for sides in item.brushes {
            if len(pairs) < 2 {
                brushes.append(sides);
                continue;
            }
            dressed: list[Side] = [];
            for side in sides {
                taken = side;
                for index in range(len(pairs) // 2) {
                    if side.material == pairs[index * 2] {
                        taken = side_like(side, pairs[index * 2 + 1]);
                    }
                }
                dressed.append(taken);
            }
            brushes.append(dressed);
        }
        made.append(MapItem(fields=kept, brushes=brushes));
    }
    return made;
}

impl with_prefabs(items: list[MapItem], inner: dict[str, list[MapItem]]) -> list[MapItem] {
    made: list[MapItem] = [];
    for item in items {
        if item.fields.get("classname", "") != "misc_prefab" {
            made.append(item);
            continue;
        }
        held = inner.get(item.fields.get("prefab", ""));
        at = read_vector(item.fields.get("origin", ""));
        if held is None or at is None {
            continue;
        }
        for each in prefab_placed(held, item.fields) {
            made.append(each);
        }
    }
    return made;
}

impl prefab_change(fields: dict[str, str]) -> Linear | None {
    factors = Vec3(x=1.0, y=1.0, z=1.0);
    numbers: list[float] = [];
    for word in fields.get("_scale", "").split() {
        try {
            numbers.append(float(word));
        } except ValueError {
            numbers = [];
            break;
        }
    }
    if len(numbers) == 1 {
        factors = Vec3(x=numbers[0], y=numbers[0], z=numbers[0]);
    } elif len(numbers) >= 3 {
        factors = Vec3(x=numbers[0], y=numbers[1], z=numbers[2]);
    }
    if abs(factors.x * factors.y * factors.z) < 0.000001 {
        return None;
    }
    turns = prefab_turns(fields);
    change = linear_size(factors).followed(linear_turn(1, 2, turns[2])).followed(
        linear_turn(0, 2, -turns[0])
    ).followed(linear_turn(0, 1, turns[1]));
    return None if change.idle() else change;
}

impl prefab_turns(fields: dict[str, str]) -> list[float] {
    words = fields.get("angles", "").split();
    if len(words) == 3 {
        said: list[float] = [];
        for word in words {
            try {
                said.append(float(word));
            } except ValueError {
                break;
            }
        }
        if len(said) == 3 {
            return said;
        }
    }
    try {
        turned = float(fields.get("angle", "0").strip());
    } except ValueError {
        return [0.0, 0.0, 0.0];
    }
    return [0.0, turned if turned >= 0.0 else 0.0, 0.0];
}

impl prefab_yaw(fields: dict[str, str]) -> float {
    return prefab_turns(fields)[1];
}

impl map_remapped(
    items: list[MapItem], pivot: Vec3, change: Linear, yaw: float = 0.0
) -> list[MapItem] {
    made: list[MapItem] = [];
    for item in items {
        fields = dict(item.fields);
        stands = read_vector(fields.get("origin", ""));
        if stands is not None {
            fields["origin"] = write_vector(point_remapped(stands, pivot, change));
        }
        if yaw != 0.0 and len(item.brushes) == 0 and fields.get("classname", "") != "worldspawn" {
            try {
                faced = float(fields.get("angle", "0").strip());
            } except ValueError {
                faced = 0.0;
            }
            if faced >= 0.0 {
                fields["angle"] = field_number((faced + yaw) % 360.0);
            }
        }
        brushes: list[list[Side]] = [];
        for sides in item.brushes {
            carried = sides_remapped(sides, pivot, change);
            if len(carried) >= 4 {
                brushes.append(carried);
            }
        }
        made.append(MapItem(fields=fields, brushes=brushes));
    }
    return made;
}

impl prefab_placed(held: list[MapItem], fields: dict[str, str]) -> list[MapItem] {
    at = read_vector(fields.get("origin", ""));
    box = map_box(held);
    if at is None or box is None {
        return [];
    }
    middle = box[0].add(box[1]).scale(0.5);
    moved = map_shifted(held, Vec3(x=at.x - middle.x, y=at.y - middle.y, z=at.z - box[0].z));
    change = prefab_change(fields);
    if change is not None {
        moved = map_remapped(moved, at, change, prefab_yaw(fields));
    }
    return prefab_overridden(moved, fields);
}

impl with_patches(items: list[MapItem]) -> list[MapItem] {
    made: list[MapItem] = [];
    bent: list[MapPatch] = [];
    for item in items {
        lay = item.fields.get("_patch", "").split();
        if item.fields.get("classname", "") != "func_group"
            or len(lay) < 2
            or not lay[0].isdigit()
            or not lay[1].isdigit()
        {
            made.append(
                MapItem(fields=dict(item.fields), brushes=item.brushes, patches=list(item.patches))
            );
            continue;
        }
        width = int(lay[0]);
        height = int(lay[1]);
        control = points_from(item.fields.get("_points", ""), width * height);
        if control is None {
            made.append(
                MapItem(fields=dict(item.fields), brushes=item.brushes, patches=list(item.patches))
            );
            continue;
        }
        material = "";
        if len(item.brushes) > 0 and len(item.brushes[0]) > 0 {
            material = item.brushes[0][0].material;
        }
        bent.append(
            MapPatch(
                width=width,
                height=height,
                points=control,
                material=material,
                places=places_from(item.fields.get("_st", ""), width * height),
            ),
        );
    }
    if len(bent) > 0 {
        if len(made) == 0 {
            made.append(MapItem(fields={"classname": "worldspawn"}));
        }
        made[0].patches.extend(bent);
    }
    return made;
}
