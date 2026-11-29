impl planes_meet(first: Plane3, second: Plane3) -> bool {
    lean = first.normal.dot(second.normal);
    if abs(lean) < 0.9999 {
        return False;
    }
    return abs(first.dist - (second.dist if lean > 0.0 else -second.dist)) < 0.05;
}

impl Item.classname -> str {
    return self.fields.get("classname", "");
}

impl Item.origin -> Vec3 | None {
    return read_vector(self.fields.get("origin", ""));
}

impl Item.model -> int {
    name = self.fields.get("model", "");
    if len(name) > 1 and name[0] == "*" and name[1:].isdigit() {
        return int(name[1:]);
    }
    return -1;
}

impl Item.title -> str {
    name = self.fields.get("targetname", "");
    group = self.fields.get("_group_name", "");
    if group and not name and self.classname() == "func_group" {
        return group;
    }
    return self.classname() + (" (" + name + ")" if name else "");
}

impl Solid.outlines -> list[list[Vec3]] {
    return brush_windings(self.sides);
}

impl Solid.bounds -> list[Vec3] | None {
    return windings_bounds(self.outlines());
}

impl item_veil(item: Item) -> str {
    how = item.fields.get(VIEW_KEY, "");
    return how if how in ["grey", "hidden"] else "";
}

impl item_switched(item: Item, key: str) -> bool {
    return item.fields.get(key, "0").strip() == "1";
}

impl side_loose(after: Side, before: Side) -> Side {
    return Side(
        plane=after.plane,
        points=after.points,
        material=after.material,
        mapping=before.mapping,
        contents=after.contents,
        flags=after.flags,
        value=after.value,
    );
}

impl side_moved(side: Side, delta: Vec3) -> Side {
    mapping = side.mapping;
    return Side(
        plane=side.plane.moved(delta),
        points=[point.add(delta) for point in side.points],
        material=side.material,
        mapping=Mapping(
            s_axis=mapping.s_axis,
            t_axis=mapping.t_axis,
            s_shift=mapping.s_shift - delta.dot(mapping.s_axis) / mapping.s_scale,
            t_shift=mapping.t_shift - delta.dot(mapping.t_axis) / mapping.t_scale,
            s_scale=mapping.s_scale,
            t_scale=mapping.t_scale,
            rotation=mapping.rotation,
        ),
        contents=side.contents,
        flags=side.flags,
        value=side.value,
    );
}

impl sides_enclose(sides: list[Side]) -> bool {
    kept = 0;
    for outline in brush_windings(sides) {
        if len(outline) >= 3 {
            kept += 1;
        }
    }
    return kept >= 4;
}

impl read_vector(text: str) -> Vec3 | None {
    parts = text.split();
    if len(parts) != 3 {
        return None;
    }
    try {
        return Vec3(x=float(parts[0]), y=float(parts[1]), z=float(parts[2]));
    } except ValueError {
        return None;
    }
}

impl field_number(value: float) -> str {
    rounded = round(value);
    if abs(value - float(rounded)) < 0.0005 {
        return str(int(rounded));
    }
    text = str(round(value, 3));
    return text;
}

impl write_vector(value: Vec3) -> str {
    return field_number(value.x) + " " + field_number(value.y) + " " + field_number(value.z);
}

impl built_from(item: Item) -> bool {
    name = item.classname();
    return name == "misc_prefab" or name == "func_group" or name.startswith("light");
}

impl FieldChange.put(value: str | None) {
    if value is None {
        self.item.fields.pop(self.key, None);
    } else {
        self.item.fields[self.key] = value;
    }
}

impl FieldChange.undo {
    self.put(self.before);
}

impl FieldChange.redo {
    self.put(self.after);
}

impl FieldChange.reshapes -> bool {
    return built_from(self.item);
}

impl HoldChange.undo {
    self.item.held = not self.held;
}

impl HoldChange.redo {
    self.item.held = self.held;
}

impl HoldChange.reshapes -> bool {
    return bool([self.item ->:Owns:->]) or built_from(self.item);
}

impl SolidHold.undo {
    self.solid.held = not self.held;
}

impl SolidHold.redo {
    self.solid.held = self.held;
}

impl SolidHold.reshapes -> bool {
    return True;
}

impl SidesChange.undo {
    self.solid.sides = self.before;
}

impl SidesChange.redo {
    self.solid.sides = self.after;
}

impl SidesChange.reshapes -> bool {
    return True;
}

impl OwnChange.hand(giver: Item, taker: Item) {
    if self.solid in [giver ->:Owns:->][?:Solid] {
        giver del ->:Owns:-> self.solid;
    }
    taker +>:Owns:+> self.solid;
}

impl OwnChange.undo {
    self.hand(self.after, self.before);
}

impl OwnChange.redo {
    self.hand(self.before, self.after);
}

impl OwnChange.reshapes -> bool {
    return True;
}

impl Step.reshapes -> bool {
    for change in self.changes {
        if change.reshapes() {
            return True;
        }
    }
    return False;
}

impl SetField.start with Scene entry {
    visit [here ->:Selected:->];
}

impl SetField.apply with Item entry {
    before: str | None = here.fields.get(self.key);
    if before == self.value {
        return;
    }
    change = FieldChange(item=here, key=self.key, before=before, after=self.value);
    change.redo();
    self.step.changes.append(change);
}

impl Remove.start with Scene entry {
    visit [here ->:Selected:->];
}

impl Remove.apply with Item entry {
    if not here.held or here.classname() == "worldspawn" {
        return;
    }
    change = HoldChange(item=here, held=False);
    change.redo();
    self.step.changes.append(change);
}

impl Remove.cut with Solid entry {
    if not here.held {
        return;
    }
    change = SolidHold(solid=here, held=False);
    change.redo();
    self.step.changes.append(change);
}

impl Shift.start with Scene entry {
    visit [here ->:Selected:->];
}

impl Shift.apply with Item entry {
    at = here.origin();
    if at is None {
        bent = here.fields.get("_points");
        if bent is not None {
            carried = FieldChange(
                item=here, key="_points", before=bent, after=points_shifted(bent, self.delta)
            );
            carried.redo();
            self.step.changes.append(carried);
        }
        hub = here.fields.get(PIVOT_KEY);
        if hub is not None {
            kept = FieldChange(
                item=here, key=PIVOT_KEY, before=hub, after=points_shifted(hub, self.delta)
            );
            kept.redo();
            self.step.changes.append(kept);
        }
        visit [here ->:Owns:->];
        return;
    }
    change = FieldChange(
        item=here,
        key="origin",
        before=here.fields.get("origin"),
        after=write_vector(at.add(self.delta)),
    );
    change.redo();
    self.step.changes.append(change);
}

impl Shift.slide with Solid entry {
    if not here.held or here in self.slid {
        return;
    }
    self.slid.append(here);
    change = SidesChange(
        solid=here,
        before=here.sides,
        after=[
            (
                side_moved(side, self.delta)
                    if self.locked
                    else side_loose(side_moved(side, self.delta), side)
            )
            for side in here.sides
        ],
    );
    change.redo();
    self.step.changes.append(change);
}

impl Clone.start with Scene entry {
    self.scene = here;
    visit [here ->:Selected:->];
}

impl Clone.apply with Item entry {
    scene = self.scene;
    if scene is None or here.model() >= 0 or here.classname() == "worldspawn" {
        return;
    }
    owned = [solid for solid in [here ->:Owns:->][?:Solid] if solid.held];
    if here.origin() is None and len(owned) == 0 {
        return;
    }
    copy = scene.add_item(dict(here.fields));
    at = copy.origin();
    if at is not None {
        copy.fields["origin"] = write_vector(at.add(self.offset));
    }
    self.step.changes.append(HoldChange(item=copy, held=True));
    self.made.append(copy);
    for solid in owned {
        twin = scene.add_solid(copy, [side_moved(side, self.offset) for side in solid.sides]);
        self.step.changes.append(SolidHold(solid=twin, held=True));
        self.copied.append(solid);
    }
}

impl Clone.copy_solid with Solid entry {
    scene = self.scene;
    if scene is None or not here.held or here in self.copied {
        return;
    }
    owners = [here <-:Owns:<-][?:Item];
    if not owners {
        return;
    }
    copy = scene.add_solid(owners[0], [side_moved(side, self.offset) for side in here.sides]);
    self.step.changes.append(SolidHold(solid=copy, held=True));
    self.made_solids.append(copy);
}

impl Paint.start with Scene entry {
    visit [here ->:Selected:->];
}

impl Paint.paint with Solid entry {
    changed = False;
    after: list[Side] = [];
    for (index, old) in enumerate(here.sides) {
        if (self.side < 0 or index == self.side) and old.material != self.material {
            after.append(
                Side(
                    plane=old.plane,
                    points=old.points,
                    material=self.material,
                    mapping=old.mapping,
                    contents=old.contents,
                    flags=old.flags,
                    value=old.value,
                ),
            );
            changed = True;
        } else {
            after.append(old);
        }
    }
    if changed {
        change = SidesChange(solid=here, before=here.sides, after=after);
        change.redo();
        self.step.changes.append(change);
    }
}

impl Clip.start with Scene entry {
    self.scene = here;
    visit [here ->:Selected:->];
}

impl Clip.cut with Solid entry {
    scene = self.scene;
    if scene is None or not here.held {
        return;
    }
    parts = clip_sides(here.sides, self.plane, self.material);
    back = pruned_sides(parts[0]);
    front = pruned_sides(parts[1]);
    kept = front if self.keep == "front" else back;
    if not kept {
        if self.keep != "both" {
            gone = SolidHold(solid=here, held=False);
            gone.redo();
            self.step.changes.append(gone);
        }
        return;
    }
    if not back or not front {
        return;
    }
    change = SidesChange(solid=here, before=here.sides, after=kept);
    change.redo();
    self.step.changes.append(change);
    if self.keep == "both" {
        owners = [here <-:Owns:<-][?:Item];
        if owners {
            other = scene.add_solid(owners[0], front);
            self.step.changes.append(SolidHold(solid=other, held=True));
            self.made.append(other);
        }
    }
}

impl Turn.start with Scene entry {
    visit [here ->:Selected:->];
}

impl Turn.swing with Item entry {
    at = here.origin();
    if at is None {
        about = axis_vector(self.axis);
        for key in ["_points", PIVOT_KEY] {
            held = here.fields.get(key);
            if held is not None {
                carried = FieldChange(
                    item=here,
                    key=key,
                    before=held,
                    after=points_carried(
                        held,
                        self.pivot,
                        spun_about(Vec3(x=1.0), about, self.angle),
                        spun_about(Vec3(y=1.0), about, self.angle),
                        spun_about(Vec3(z=1.0), about, self.angle),
                    ),
                );
                carried.redo();
                self.step.changes.append(carried);
            }
        }
        visit [here ->:Owns:->];
        return;
    }
    moved = self.pivot.add(spun_about(at.sub(self.pivot), axis_vector(self.axis), self.angle));
    change = FieldChange(
        item=here, key="origin", before=here.fields.get("origin"), after=write_vector(moved)
    );
    change.redo();
    self.step.changes.append(change);
    facing = here.fields.get("angle");
    if facing is not None and self.axis == 2 {
        try {
            if float(facing) >= 0.0 {
                face = FieldChange(
                    item=here,
                    key="angle",
                    before=facing,
                    after=field_number((float(facing) + math.degrees(self.angle)) % 360.0),
                );
                face.redo();
                self.step.changes.append(face);
            }
        } except ValueError {
            return;
        }
    }
}

impl Turn.spin with Solid entry {
    if not here.held or here in self.turned {
        return;
    }
    self.turned.append(here);
    spun = [
        (
            side_turned(side, self.pivot, self.angle)
                if self.axis == 2
                else side_spun(side, self.pivot, self.axis, self.angle)
        )
        for side in here.sides
    ];
    if not self.locked {
        spun = [side_loose(spun[index], here.sides[index]) for index in range(len(spun))];
    }
    change = SidesChange(solid=here, before=here.sides, after=spun);
    change.redo();
    self.step.changes.append(change);
}

impl FaceEdit.apply(side: Side, outline: list[Vec3]) -> Side {
    if self.how == "material" {
        return side if side.material == self.material else side_like(side, self.material);
    }
    given = self.source;
    if (self.how == "wrap" or self.how == "project") and given is not None {
        carried = given.mapping;
        if self.how == "wrap" {
            round_edge = mapping_wrapped(given.mapping, given.plane, side.plane);
            if round_edge is None {
                return side;
            }
            carried = round_edge;
        }
        if side.material == given.material and mapping_same(side.mapping, carried) {
            return side;
        }
        return side_like(side, given.material, carried);
    }
    old = side.mapping;
    fresh = old;
    if self.how == "shift" {
        fresh = mapping_slid(old, self.s, self.t);
    } elif self.how == "shift_to" {
        fresh = mapping_slid(old, self.s - old.s_shift, self.t - old.t_shift);
    } elif self.how == "turn_to" {
        fresh = mapping_spun(old, self.s - old.rotation);
    } elif self.how == "scale" {
        fresh = mapping_sized(old, self.s, self.t);
    } elif self.how == "turn" {
        fresh = mapping_spun(old, self.s);
    } elif self.how == "reset" {
        fresh = mapping_plain(side.plane.normal);
    } elif self.how == "flat" {
        fresh = mapping_flat(side.plane.normal);
    } elif self.how == "minfit" {
        least = self.sizes.get(side.material, [64, 64]);
        fresh = mapping_min_fitted(old, outline, least[0], least[1]);
    } elif self.how == "fit" {
        size = self.sizes.get(side.material, [64, 64]);
        fresh = mapping_fitted(
            old,
            outline,
            size[0],
            size[1],
            self.s if self.s > 0.0 else 1.0,
            self.t if self.t > 0.0 else 1.0,
        );
    }
    if mapping_same(old, fresh) and abs(old.rotation - fresh.rotation) < 0.000001 {
        return side;
    }
    return side_like(side, None, fresh);
}

impl Reface.start with Scene entry {
    self.scene = here;
    visit [here ->:Faced:->];
    visit [here ->:Selected:->];
}

impl Reface.descend with Item entry {
    visit [here ->:Owns:->];
}

impl Reface.remap with Solid entry {
    scene = self.scene;
    if scene is None or not here.held or here in self.seen {
        return;
    }
    self.seen.append(here);
    picked = scene.face_sides(here);
    outlines = here.outlines();
    after: list[Side] = [];
    touched = False;
    for index in range(len(here.sides)) {
        old = here.sides[index];
        if len(picked) > 0 and index not in picked {
            after.append(old);
            continue;
        }
        fresh = self.change.apply(old, outlines[index]);
        if fresh is not old {
            touched = True;
        }
        after.append(fresh);
    }
    if touched {
        swap = SidesChange(solid=here, before=here.sides, after=after);
        swap.redo();
        self.step.changes.append(swap);
    }
}

impl Stretch.start with Scene entry {
    visit [here ->:Selected:->];
}

impl Stretch.place with Item entry {
    at = here.origin();
    if at is None {
        for key in ["_points", PIVOT_KEY] {
            held = here.fields.get(key);
            if held is not None {
                stretched = points_carried(
                    held,
                    self.pivot,
                    Vec3(x=self.factors.x),
                    Vec3(y=self.factors.y),
                    Vec3(z=self.factors.z),
                );
                lay = here.fields.get("_patch", "").split();
                if key == "_points"
                    and self.factors.x * self.factors.y * self.factors.z < 0.0
                    and len(lay) > 0
                    and lay[0].isdigit()
                {
                    stretched = points_reversed(stretched, int(lay[0]));
                }
                carried = FieldChange(item=here, key=key, before=held, after=stretched);
                carried.redo();
                self.step.changes.append(carried);
            }
        }
        visit [here ->:Owns:->];
        return;
    }
    away = at.sub(self.pivot);
    moved = self.pivot.add(
        Vec3(x=away.x * self.factors.x, y=away.y * self.factors.y, z=away.z * self.factors.z)
    );
    change = FieldChange(
        item=here, key="origin", before=here.fields.get("origin"), after=write_vector(moved)
    );
    change.redo();
    self.step.changes.append(change);
    facing = here.fields.get("angle");
    if facing is None or (self.factors.x > 0.0 and self.factors.y > 0.0) {
        return;
    }
    try {
        way = float(facing);
        if way >= 0.0 {
            if self.factors.x < 0.0 {
                way = 180.0 - way;
            }
            if self.factors.y < 0.0 {
                way = -way;
            }
            face = FieldChange(
                item=here, key="angle", before=facing, after=field_number(way % 360.0)
            );
            face.redo();
            self.step.changes.append(face);
        }
    } except ValueError {
        return;
    }
}

impl Stretch.reshape with Solid entry {
    if not here.held or here in self.seen {
        return;
    }
    self.seen.append(here);
    after = [side_stretched(side, self.pivot, self.factors) for side in here.sides];
    if not sides_enclose(after) {
        return;
    }
    if not self.locked {
        after = [side_loose(after[index], here.sides[index]) for index in range(len(after))];
    }
    change = SidesChange(solid=here, before=here.sides, after=after);
    change.redo();
    self.step.changes.append(change);
}

impl Remap.start with Scene entry {
    visit [here ->:Selected:->];
}

impl Remap.place with Item entry {
    at = here.origin();
    if at is None {
        for key in ["_points", PIVOT_KEY] {
            held = here.fields.get(key);
            if held is not None {
                remade = points_carried(
                    held, self.pivot, self.change.x, self.change.y, self.change.z
                );
                lay = here.fields.get("_patch", "").split();
                if key == "_points"
                    and self.change.volume() < 0.0
                    and len(lay) > 0
                    and lay[0].isdigit()
                {
                    remade = points_reversed(remade, int(lay[0]));
                }
                carried = FieldChange(item=here, key=key, before=held, after=remade);
                carried.redo();
                self.step.changes.append(carried);
            }
        }
        visit [here ->:Owns:->];
        return;
    }
    put = FieldChange(
        item=here,
        key="origin",
        before=here.fields.get("origin"),
        after=write_vector(point_remapped(at, self.pivot, self.change)),
    );
    put.redo();
    self.step.changes.append(put);
    facing = here.fields.get("angle");
    if facing is None {
        return;
    }
    try {
        way = float(facing);
        if way < 0.0 {
            return;
        }
        ahead = self.change.carry(
            Vec3(x=math.cos(math.radians(way)), y=math.sin(math.radians(way)))
        );
        if abs(ahead.x) + abs(ahead.y) < 0.0001 {
            return;
        }
        faced = round(math.degrees(math.atan2(ahead.y, ahead.x)) % 360.0, 3) % 360.0;
        if abs(faced - way) > 0.001 {
            face = FieldChange(item=here, key="angle", before=facing, after=field_number(faced));
            face.redo();
            self.step.changes.append(face);
        }
    } except ValueError {
        return;
    }
}

impl Remap.reshape with Solid entry {
    if not here.held or here in self.seen {
        return;
    }
    self.seen.append(here);
    after = sides_remapped(here.sides, self.pivot, self.change);
    if len(after) != len(here.sides) or not sides_enclose(after) {
        return;
    }
    if not self.locked {
        after = [side_loose(after[index], here.sides[index]) for index in range(len(after))];
    }
    reshaped = SidesChange(solid=here, before=here.sides, after=after);
    reshaped.redo();
    self.step.changes.append(reshaped);
}

impl Carve.start with Scene entry {
    self.scene = here;
    visit [here ->:Holds:->];
}

impl Carve.descend with Item entry {
    if here.held {
        visit [here ->:Owns:->];
    }
}

impl Carve.cut with Solid entry {
    scene = self.scene;
    if scene is None or not here.held or here in self.cutters or here in self.made {
        return;
    }
    pieces: list[list[Side]] = [here.sides];
    touched = False;
    for cutter in self.cutters {
        left: list[list[Side]] = [];
        for piece in pieces {
            parts = carve_sides(piece, cutter.sides, self.lined);
            if parts is None {
                left.append(piece);
            } else {
                touched = True;
                left.extend(parts);
            }
        }
        pieces = left;
    }
    if not touched {
        return;
    }
    pieces = joined_pieces(pieces);
    if len(pieces) == 0 {
        gone = SolidHold(solid=here, held=False);
        gone.redo();
        self.step.changes.append(gone);
        return;
    }
    change = SidesChange(solid=here, before=here.sides, after=pieces[0]);
    change.redo();
    self.step.changes.append(change);
    owners = [here <-:Owns:<-][?:Item];
    if not owners {
        return;
    }
    for piece in pieces[1:] {
        other = scene.add_solid(owners[0], piece);
        self.step.changes.append(SolidHold(solid=other, held=True));
        self.made.append(other);
    }
}

impl Hollow.start with Scene entry {
    self.scene = here;
    visit [here ->:Selected:->];
}

impl Hollow.shell with Solid entry {
    scene = self.scene;
    if scene is None or not here.held or here in self.made {
        return;
    }
    walls = hollow_sides(here.sides, self.thickness);
    owners = [here <-:Owns:<-][?:Item];
    if len(walls) == 0 or not owners {
        return;
    }
    change = SidesChange(solid=here, before=here.sides, after=walls[0]);
    change.redo();
    self.step.changes.append(change);
    for wall in walls[1:] {
        other = scene.add_solid(owners[0], wall);
        self.step.changes.append(SolidHold(solid=other, held=True));
        self.made.append(other);
    }
}

impl Inspect.start with Scene entry {
    visit [here ->:Holds:->];
}

impl Inspect.look with Item entry {
    if not here.held {
        return;
    }
    classname = here.classname();
    if not classname {
        self.findings.append(Finding(words="An entity has no classname", item=here, grave=True));
    }
    if classname == "worldspawn" {
        self.worlds += 1;
    }
    if classname.startswith("info_player_") {
        self.starts += 1;
    }
    name = here.fields.get("targetname", "");
    if name {
        self.names.append(name);
    }
    for key in ["target", "killtarget"] {
        aim = here.fields.get(key, "");
        if aim {
            self.aims.append((here, key, aim));
        }
    }
    if "origin" in here.fields and here.origin() is None {
        self.findings.append(
            Finding(
                words=here.title() + " has an origin that is not three numbers",
                item=here,
                grave=True,
            ),
        );
    }
    owned = [solid for solid in [here ->:Owns:->][?:Solid] if solid.held];
    if len(owned) == 0
        and here.model() < 0
        and classname != "worldspawn"
        and (classname.startswith("func_") or classname.startswith("trigger_"))
        and "origin" not in here.fields
    {
        self.findings.append(Finding(words=here.title() + " has no brushes", item=here));
    }
    visit [here ->:Owns:->];
}

impl Inspect.measure with Solid entry {
    if not here.held {
        return;
    }
    outlines = here.outlines();
    kept = 0;
    for outline in outlines {
        if len(outline) >= 3 {
            kept += 1;
        }
    }
    label = "Brush #" + str(here.serial);
    if kept < 4 {
        self.findings.append(Finding(words=label + " encloses nothing", solid=here, grave=True));
        return;
    }
    if kept < len(here.sides) {
        self.findings.append(
            Finding(
                words=label + " has " + str(len(here.sides) - kept) + " sides that make no face",
                solid=here,
            ),
        );
    }
    box = windings_bounds(outlines);
    if box is not None {
        size = box[1].sub(box[0]);
        if min(size.x, min(size.y, size.z)) < 1.0 {
            self.findings.append(Finding(words=label + " is thinner than a unit", solid=here));
        } else {
            slivers = 0;
            for outline in outlines {
                if len(outline) >= 3 and outline_width(outline) < 1.0 {
                    slivers += 1;
                }
            }
            if slivers > 0 {
                self.findings.append(
                    Finding(
                        words=label + " has " + str(slivers) + " faces thinner than a unit",
                        solid=here,
                    ),
                );
            }
        }
    }
    whole = True;
    for outline in outlines {
        for point in outline {
            if abs(point.x - float(round(point.x))) > 0.01
                or abs(point.y - float(round(point.y))) > 0.01
                or abs(point.z - float(round(point.z))) > 0.01
            {
                whole = False;
            }
        }
    }
    if not whole {
        self.findings.append(Finding(words=label + " has corners off the unit grid", solid=here));
    }
    smeared = 0;
    for side in here.sides {
        if mapping_bad(side.mapping) {
            smeared += 1;
        }
    }
    if smeared > 0 {
        self.findings.append(
            Finding(
                words=label
                    + " has "
                    + str(smeared)
                    + " sides whose material is smeared into a line",
                solid=here,
            ),
        );
    }
}

impl Reach.follow with Item entry {
    if here in self.seen or not here.held {
        return;
    }
    self.seen.append(here);
    visit [here ->:Fires:->];
}

impl Wake.follow with Item entry {
    if here in self.woken or not here.held {
        return;
    }
    self.woken.append(here);
    visit [here ->:Fires:key == "target":->];
}

impl Nested.gather with Item entry {
    if self.top is None {
        self.top = here;
    } elif here is self.top or here in self.found or not here.held {
        return;
    } else {
        self.found.append(here);
    }
    visit [here <-:Within:<-];
}

impl FindSolid.start with Scene entry {
    visit [here ->:Holds:->];
}

impl FindSolid.descend with Item entry {
    if here.held {
        visit [here ->:Owns:->];
    }
}

impl FindSolid.check with Solid entry {
    if here.serial == self.serial {
        self.found = here;
        disengage;
    }
}

impl FindItem.start with Scene entry {
    visit [here ->:Holds:->];
}

impl FindItem.check with Item entry {
    if here.serial == self.serial {
        self.found = here;
        disengage;
    }
}

impl Scene.items -> list[Item] {
    return [item for item in [self ->:Holds:->][?:Item] if item.held];
}

impl Scene.selection -> list[Item] {
    return [item for item in [self ->:Selected:->][?:Item] if item.held];
}

impl Scene.selected_solids -> list[Solid] {
    return [solid for solid in [self ->:Selected:->][?:Solid] if solid.held];
}

impl Scene.solids_of(item: Item) -> list[Solid] {
    return [solid for solid in [item ->:Owns:->][?:Solid] if solid.held];
}

impl Scene.solids -> list[Solid] {
    found: list[Solid] = [];
    for item in self.items() {
        found.extend(self.solids_of(item));
    }
    return found;
}

impl Scene.owner_of(solid: Solid) -> Item | None {
    owners = [solid <-:Owns:<-][?:Item];
    return owners[0] if owners else None;
}

impl Scene.world -> Item {
    for item in self.items() {
        if item.classname() == "worldspawn" {
            return item;
        }
    }
    return self.add_item({"classname": "worldspawn"});
}

impl Scene.find_solid(serial: int) -> Solid | None {
    search = self spawn FindSolid(serial=serial);
    found = search.found;
    return found if found is not None and found.held else None;
}

impl Scene.add_solid(owner: Item, sides: list[Side]) -> Solid {
    solid = Solid(serial=self.next_serial, sides=sides);
    self.next_serial += 1;
    owner +>:Owns:+> solid;
    return solid;
}

impl Scene.create_solid(sides: list[Side], owner: Item | None = None) -> Solid | None {
    if not sides_enclose(sides) {
        return None;
    }
    solid = self.add_solid(owner if owner is not None else self.world(), sides);
    self.commit(Step(label="New brush", changes=[SolidHold(solid=solid, held=True)]));
    self.clear_selection();
    self +>:Selected:+> solid;
    self.picks += 1;
    return solid;
}

impl Scene.is_solid_selected(solid: Solid) -> bool {
    return solid in [self ->:Selected:->][?:Solid];
}

impl Scene.select_solid(solid: Solid | None, add: bool = False) {
    if not add {
        self.clear_selection();
    }
    if solid is not None {
        if self.is_solid_selected(solid) {
            if add {
                self del ->:Selected:-> solid;
            }
        } else {
            self +>:Selected:+> solid;
        }
    }
    self.picks += 1;
}

impl Scene.reshape(solid: Solid, sides: list[Side], label: str = "Reshape") -> bool {
    if not sides_enclose(sides) {
        return False;
    }
    change = SidesChange(solid=solid, before=solid.sides, after=sides);
    change.redo();
    return self.commit(Step(label=label, changes=[change]));
}

impl Scene.push_side(solid: Solid, index: int, distance: float) -> bool {
    if index < 0 or index >= len(solid.sides) or distance == 0.0 {
        return False;
    }
    delta = solid.sides[index].plane.normal.scale(distance);
    tied = self.linked_sides(solid, index);
    if len(tied) == 0 {
        after = list(solid.sides);
        after[index] = side_moved(solid.sides[index], delta);
        return self.reshape(solid, after, "Resize");
    }
    step = Step(label="Resize");
    for pick in [FacePick(solid=solid, side=index)] + tied {
        moved = list(pick.solid.sides);
        moved[pick.side] = side_moved(pick.solid.sides[pick.side], delta);
        if not sides_enclose(moved) {
            for earlier in step.changes {
                earlier.undo();
            }
            return False;
        }
        change = SidesChange(solid=pick.solid, before=pick.solid.sides, after=moved);
        change.redo();
        step.changes.append(change);
    }
    return self.commit(step);
}

impl Scene.clip_selection(plane: Plane3, keep: str = "both", material: str = "") -> bool {
    step = Step(label="Clip");
    cutter = self spawn Clip(plane=plane, keep=keep, step=step, material=material);
    if not self.commit(step) {
        return False;
    }
    for half in cutter.made {
        self +>:Selected:+> half;
    }
    self.picks += 1;
    return True;
}

impl Scene.selection_middle -> Vec3 | None {
    low = Vec3(x=1000000.0, y=1000000.0, z=1000000.0);
    high = Vec3(x=-1000000.0, y=-1000000.0, z=-1000000.0);
    seen = False;
    spots: list[Vec3] = [];
    for solid in self.selected_solids() {
        box = solid.bounds();
        if box is not None {
            spots.append(box[0]);
            spots.append(box[1]);
        }
    }
    for item in self.selection() {
        at = item.origin();
        if at is not None {
            spots.append(at);
        } else {
            for solid in self.solids_of(item) {
                box = solid.bounds();
                if box is not None {
                    spots.append(box[0]);
                    spots.append(box[1]);
                }
            }
        }
    }
    for spot in spots {
        low = Vec3(x=min(low.x, spot.x), y=min(low.y, spot.y), z=min(low.z, spot.z));
        high = Vec3(x=max(high.x, spot.x), y=max(high.y, spot.y), z=max(high.z, spot.z));
        seen = True;
    }
    return low.add(high).scale(0.5) if seen else None;
}

impl Scene.turn_selection(
    degrees: float, grid: float = 8.0, axis: int = 2, about: Vec3 | None = None, locked: bool = True
) -> bool {
    middle = self.selection_middle();
    if middle is None or degrees == 0.0 {
        return False;
    }
    step_size = grid if grid > 0.0 else 1.0;
    pivot = Vec3(
        x=float(round(middle.x / step_size)) * step_size,
        y=float(round(middle.y / step_size)) * step_size,
        z=middle.z if axis == 2 else float(round(middle.z / step_size)) * step_size,
    );
    if about is not None {
        pivot = about;
    }
    step = Step(label="Turn");
    self spawn Turn(pivot=pivot, angle=math.radians(degrees), step=step, axis=axis, locked=locked);
    return self.commit(step);
}

impl Scene.tie_selection(classname: str) -> Item | None {
    chosen = self.selected_solids();
    if not chosen {
        return None;
    }
    step = Step(label="Tie to " + classname if classname else "Move to world");
    taker = self.world();
    if classname and classname != "worldspawn" {
        taker = self.add_item({"classname": classname});
        step.changes.append(HoldChange(item=taker, held=True));
    }
    for solid in chosen {
        giver = self.owner_of(solid);
        if giver is None or giver is taker {
            continue;
        }
        change = OwnChange(solid=solid, before=giver, after=taker);
        change.redo();
        step.changes.append(change);
    }
    if not self.commit(step) {
        return None;
    }
    return taker;
}

impl Scene.paint_selection(material: str, side: int = -1) -> bool {
    step = Step(label="Set material");
    self spawn Paint(material=material, step=step, side=side);
    return self.commit(step);
}

impl Scene.find(serial: int) -> Item | None {
    search = self spawn FindItem(serial=serial);
    found = search.found;
    return found if found is not None and found.held else None;
}

impl Scene.add_item(fields: dict[str, str]) -> Item {
    item = Item(serial=self.next_serial, fields=fields);
    self.next_serial += 1;
    self +>:Holds:+> item;
    return item;
}

impl Scene.is_selected(item: Item) -> bool {
    return item in [self ->:Selected:->][?:Item];
}

impl Scene.select(item: Item | None, add: bool = False) {
    if not add {
        self.clear_selection();
    }
    if item is not None {
        inside = self.all_nested(item) if item.classname() == "func_group" else [];
        if self.is_selected(item) {
            if add {
                self del ->:Selected:-> item;
                for each in inside {
                    if self.is_selected(each) {
                        self del ->:Selected:-> each;
                    }
                }
            }
        } else {
            self +>:Selected:+> item;
            for each in inside {
                if not self.is_selected(each) {
                    self +>:Selected:+> each;
                }
            }
        }
    }
    self.picks += 1;
}

impl Scene.clear_selection {
    for item in [self ->:Selected:->][?:Item] {
        self del ->:Selected:-> item;
    }
    for solid in [self ->:Selected:->][?:Solid] {
        self del ->:Selected:-> solid;
    }
    for solid in [self ->:Faced:->] {
        self del ->:Faced:-> solid;
    }
    self.picks += 1;
}

impl Scene.commit(step: Step) -> bool {
    if not step.changes {
        return False;
    }
    journal = self.journal;
    journal.done.append(step);
    if len(journal.done) > journal.limit {
        journal.done.pop(0);
    }
    journal.undone = [];
    if step.reshapes() {
        self.geometry += 1;
    }
    self.changed();
    return True;
}

impl Scene.changed {
    self.revision += 1;
    self.dirty = True;
    for item in [self ->:Selected:->][?:Item] {
        if not item.held {
            self del ->:Selected:-> item;
            self.picks += 1;
        }
    }
    for solid in [self ->:Selected:->][?:Solid] {
        if not solid.held {
            self del ->:Selected:-> solid;
            self.picks += 1;
        }
    }
    for solid in [self ->:Faced:->] {
        if not solid.held {
            self del ->:Faced:-> solid;
            self.picks += 1;
        } else {
            limit = len(solid.sides);
            if solid in [self ->:Faced:side >= limit:->] {
                self del ->:Faced:side >= limit:-> solid;
                self.picks += 1;
            }
        }
    }
}

impl Scene.refuses(key: str, value: str) -> str {
    if not key.strip() {
        return "A field needs a name";
    }
    if key == "origin" and read_vector(value) is None {
        return "origin takes three numbers";
    }
    if key == "classname" and not value.strip() {
        return "classname cannot be empty";
    }
    return "";
}

impl Scene.set_field(key: str, value: str) -> bool {
    if self.refuses(key, value) {
        return False;
    }
    step = Step(label="Set " + key);
    self spawn SetField(key=key, value=value, step=step);
    return self.commit(step);
}

impl Scene.unset_field(key: str) -> bool {
    if key == "classname" {
        return False;
    }
    step = Step(label="Remove " + key);
    self spawn SetField(key=key, value=None, step=step);
    return self.commit(step);
}

impl Scene.remove_selection -> bool {
    step = Step(label="Delete");
    self spawn Remove(step=step);
    return self.commit(step);
}

impl Scene.shift_selection(delta: Vec3, locked: bool = True) -> bool {
    step = Step(label="Move");
    self spawn Shift(delta=delta, step=step, locked=locked);
    return self.commit(step);
}

impl Scene.clone_selection(offset: Vec3) -> bool {
    step = Step(label="Duplicate");
    copier = self spawn Clone(offset=offset, step=step);
    self.regroup(copier.made);
    if not self.commit(step) {
        return False;
    }
    self.clear_selection();
    for copy in copier.made {
        self +>:Selected:+> copy;
    }
    for solid_copy in copier.made_solids {
        self +>:Selected:+> solid_copy;
    }
    return True;
}

impl Scene.create(classname: str, at: Vec3 | None = None) -> Item {
    fields: dict[str, str] = {"classname": classname};
    if at is not None {
        fields["origin"] = write_vector(at);
    }
    item = self.add_item(fields);
    self.commit(Step(label="New " + classname, changes=[HoldChange(item=item, held=True)]));
    self.select(item);
    return item;
}

impl Scene.undo -> str {
    journal = self.journal;
    if not journal.done {
        return "";
    }
    step = journal.done.pop();
    for i in range(len(step.changes) - 1, -1, -1) {
        step.changes[i].undo();
    }
    journal.undone.append(step);
    if step.reshapes() {
        self.geometry += 1;
    }
    self.changed();
    return step.label;
}

impl Scene.redo -> str {
    journal = self.journal;
    if not journal.undone {
        return "";
    }
    step = journal.undone.pop();
    for change in step.changes {
        change.redo();
    }
    journal.done.append(step);
    if step.reshapes() {
        self.geometry += 1;
    }
    self.changed();
    return step.label;
}

impl Scene.entities -> list[MapEntity] {
    return [MapEntity(fields=dict(item.fields)) for item in self.items()];
}

impl Scene.text -> str {
    return entity_text(self.entities());
}

impl scene_map(scene: Scene) -> list[MapItem] {
    written = [
        MapItem(fields=dict(item.fields), brushes=[solid.sides for solid in scene.solids_of(item)])
        for item in scene.items()
    ];
    if len(written) > 0 {
        for name in scene.set_names {
            words = scene.set_words(name);
            if words {
                written[0].fields[SET_PREFIX + name] = words;
            }
        }
        if len(scene.layers_off) > 0 {
            written[0].fields[LAYERS_KEY] = " ".join(sorted(scene.layers_off));
        }
        linked = scene.links_words();
        if linked {
            written[0].fields[LINKS_KEY] = linked;
        }
    }
    return written;
}

impl scene_from_map(game: str, name: str, found: MapFile) -> Scene {
    scene = Scene(game=game, name=name);
    placed: list[Item] = [];
    for read in found.items {
        item = scene.add_item(dict(read.fields));
        placed.append(item);
        for sides in read.brushes {
            scene.add_solid(item, sides);
        }
        for bent in read.patches {
            said = len(bent.places) == bent.width * bent.height * 2;
            prisms = patch_brushes(
                bent.points,
                bent.width,
                bent.height,
                4,
                8.0,
                bent.material,
                [],
                bent.places if said else [],
            );
            if len(prisms) == 0 {
                continue;
            }
            kept_fields = {
                "classname": "func_group",
                "_group_name": "patch",
                "_patch": str(bent.width) + " " + str(bent.height) + " 4 8",
                "_points": points_text(bent.points),
            };
            if said {
                kept_fields["_st"] = places_text(bent.places);
            }
            group = scene.add_item(kept_fields);
            for sides in prisms {
                scene.add_solid(group, sides);
            }
        }
    }
    if len(placed) > 0 {
        first = placed[0];
        for key in [key for key in first.fields.keys() if key.startswith(SET_PREFIX)] {
            scene.restore_set(key[len(SET_PREFIX):], first.fields[key], placed);
            first.fields.pop(key, None);
        }
        for name in first.fields.get(LAYERS_KEY, "").split() {
            scene.show_layer(name, False);
        }
        first.fields.pop(LAYERS_KEY, None);
        scene.restore_links(first.fields.get(LINKS_KEY, ""), placed);
        first.fields.pop(LINKS_KEY, None);
        scene.dirty = False;
    }
    return scene;
}

impl scene_of(game: str, name: str, entities: list[MapEntity]) -> Scene {
    scene = Scene(game=game, name=name);
    for entity in entities {
        scene.add_item(dict(entity.fields));
    }
    return scene;
}
