impl mintro_foe(dice: Stream, danger: float, heavy: bool = False, flying: bool = False) -> str {
    if flying {
        return "monster_hover" if dice.chance(0.3 + 0.4 * danger) else "monster_flyer";
    }
    return q1_foe(
        dice,
        q1_palette(
            ["monster_berserk", "monster_soldier_ss"]
                if heavy
                else ["monster_soldier_light", "monster_soldier_light", "monster_berserk"],
            ["monster_mutant"] if heavy else ["monster_berserk"],
            danger * 0.6 if heavy else danger,
        ),
    );
}

impl CliffRoad.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Cliff road";
    self.source = MINTRO;
    self.district = level_district(MINTRO);
    self.long = dice.between(32, 36);
    self.wide = dice.between(26, 29);
    self.deep = dice.between(7, 9);
    self.up = dice.between(6, 8);
    self.tall = self.up + dice.between(30, 38);
    self.by_lift = dice.chance(0.4);
    self.stream = True;
    steps = self.up + self.deep;
    west_most = self.long - 9 - steps;
    east_least = self.long + 3 - self.deep - self.up;
    if west_most >= 6 and dice.chance(0.5) {
        self.arch_x = dice.between(6, west_most);
    } else {
        self.arch_x = dice.between(east_least, self.long - 10);
    }
    self.low = -self.deep - 7;
    self.high = self.tall + 1;
    brink_y = 1 + self.road;
    rim = self.wide - 1 - self.shelf;
    self.enter = Port(face=2, along=float(1 + self.road // 2) + 0.5, floor=0);
    self.leaves = [
        Port(face=0, along=float((brink_y + rim) // 2), floor=-self.deep),
        Port(face=3, along=float(self.arch_x + 2), floor=self.up),
        Port(face=1, along=float(dice.between(5, self.long // 2)), floor=self.up),
    ];
    visitor.place(self);
}

impl CliffRoad.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    kit = kit_of(build.district);
    brink_y = 1 + self.road;
    rim = self.wide - 1 - self.shelf;
    low = -self.deep;
    steps = self.up + self.deep;
    ravine = build.room(
        1, 1, low, self.long - 1, self.wide - 1, self.tall, variant=dice.below(3), sky=True
    );
    build.level(ravine, 0);
    build.level(ravine, self.up);
    build.solid(1, 1, low, self.long - 1, brink_y, 0);
    build.solid(1, rim, low, self.long - 1, self.wide - 1, self.up);
    slab(build, self.arch_x, 1, self.arch_x + 4, rim, self.up, 1);
    build.solid(self.long - 3, 1, 0, self.long - 1, brink_y, self.tall);
    build.put_box(
        {"classname": "func_wall"},
        float(self.long) - 3.25,
        2.0,
        0.0,
        float(self.long) - 3.0,
        float(brink_y - 1),
        9.0,
        kit.door,
    );
    if self.by_lift {
        lift(build, self.long - 5, brink_y, self.long - 2, brink_y + 3, low, 0);
        for x in range(self.long - 5, self.long - 2) {
            build.keep(ravine, x, brink_y - 1, 0);
        }
    } else {
        stair(build, self.long - 5, brink_y, low, 2, self.deep, 3);
        top = self.long - 4 - self.deep;
        for x in range(top - 1, top + 2) {
            build.keep(ravine, x, brink_y - 1, 0);
        }
    }
    stair(build, self.long - 5, rim - 3, low, 2, steps, 3);
    ramp_top = self.long - 4 - steps;
    for x in range(ramp_top - 1, ramp_top + 2) {
        build.keep(ravine, x, rim, self.up);
    }
    build.doorway(ravine, self.enter);
    for port in self.taken {
        build.doorway(ravine, port);
    }
    if self.stream {
        build.pool(3, brink_y + 3, low - 5, self.long - 9 - self.deep, rim - 3, low, 2);
    }
    sx = dice.between(3, 8);
    stash(build, sx, brink_y - 3, low, 1, Q2_ARMOR);
    middle = (brink_y + rim) // 2;
    clear = [
        [sx - 1, brink_y, sx + 3, brink_y + 3],
        [self.long - 7 - self.deep, brink_y, self.long - 1, brink_y + 4],
        [ramp_top - 1, rim - 4, self.long - 1, rim],
        [self.long - 5, middle - 3, self.long, middle + 3],
    ];
    boulders(build, dice, 1, brink_y, self.long - 1, rim, low, dice.between(4, 7), clear);
    mid = float(1 + self.road // 2) + 0.5;
    build.start(2.5, mid, 0, 0.0);
    build.supply(2.5, mid - 2.0, 0, "ammo_shells", "q2");
    build.touch(1.0, 1.0, 0.0, 5.0, float(brink_y), 8.0) +>:Fires:+> build.objective(
        "Navigate the mines. Find the mine entrance."
    );
    barred = build.touch(
        float(self.long - 8),
        1.0,
        0.0,
        float(self.long - 3),
        float(brink_y),
        8.0,
        True,
        "Main factory door impassable.",
    );
    flyers = build.waiting();
    barred +>:Fires:+> flyers;
    for index in range(dice.between(2, 3)) {
        build.foe(
            float(self.long - 10 - index * 5) + 0.5,
            float(middle) + 0.5,
            self.up + 3,
            mintro_foe(dice, self.danger, False, True),
            180.0,
            waits=flyers,
        );
    }
    sparking(build, float(self.long) - 3.1, float(brink_y) - 1.5, 6.0, 2, 5.0);
    down = build.touch(
        float(self.long - 5),
        float(brink_y),
        float(low),
        float(self.long - 1),
        float(rim),
        float(low + 6),
    );
    pack = build.waiting();
    down +>:Fires:+> pack;
    for index in range(dice.between(1, 2)) {
        build.foe(
            float(10 + index * 4) + 0.5,
            float(middle) + 0.5,
            low,
            mintro_foe(dice, self.danger),
            0.0,
            waits=pack,
        );
    }
    for index in range(dice.between(1, 2)) {
        build.foe(
            float(self.long // 2 + index * 3) + 0.5,
            float(brink_y) + 4.5,
            low,
            mintro_foe(dice, self.danger, index == 0),
            180.0,
        );
    }
    shelf_y = float(rim) + float(self.shelf) * 0.5;
    build.foe(
        4.5,
        shelf_y,
        self.up,
        "monster_soldier_light",
        0.0,
        patrol=[[4.5, shelf_y], [float(self.long) - 4.5, shelf_y]],
    );
    build.foe(float(self.long // 2) + 0.5, mid, 0, mintro_foe(dice, self.danger), 180.0);
    build.supply(float(self.long) - 6.5, shelf_y, self.up, Q2_HEALTH, "q2");
    build.supply(float(self.long) - 2.5, float(middle) + 0.5, low, "ammo_bullets", "q2");
}

impl PipeYard.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Pipe yard";
    self.source = MINTRO;
    self.district = level_district(MINTRO);
    self.long = dice.between(26, 30);
    self.wide = dice.between(22, 24);
    self.dock = dice.between(6, 7);
    self.up = 9;
    self.walk = 4;
    self.tall = self.up + dice.between(26, 34);
    self.stair_west = dice.chance(0.5);
    self.vent = dice.chance(0.6);
    self.house_x = dice.between(self.long // 2 - 4, self.long // 2);
    self.low = -6;
    self.high = self.tall + 1;
    rim = self.wide - 1 - self.walk;
    front = self.long - 1 - self.dock;
    self.enter = Port(
        face=2,
        along=float(dice.between(3, rim - self.up - 3))
            if self.stair_west
            else float(dice.between(4, rim - 4)),
        floor=0,
    );
    self.leaves = [
        Port(face=0, along=float(dice.between(4, self.wide - 5)), floor=self.up),
        Port(face=3, along=float(dice.between(5, front - 5)), floor=0),
        Port(face=1, along=float(dice.between(4, front - 4)), floor=self.up),
        Port(face=3, along=float(front + self.dock // 2), floor=self.up),
    ];
    visitor.place(self);
}

impl PipeYard.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    rim = self.wide - 1 - self.walk;
    front = self.long - 1 - self.dock;
    yard = build.room(
        1, 1, 0, self.long - 1, self.wide - 1, self.tall, variant=dice.below(3), sky=True
    );
    build.level(yard, self.up);
    build.pool(6, 4, -4, front - 4, rim - 4, 0, 2);
    slab(build, front, 1, self.long - 1, self.wide - 1, self.up, 1);
    slab(build, 1, rim, front, self.wide - 1, self.up, 1);
    stair_band = [2, self.up + 2] if not self.stair_west else [0, 0];
    for y in range(4, rim - 1, 4) {
        if y + 1 < stair_band[0] or y > stair_band[1] {
            build.solid(front, y, 0, front + 1, y + 1, self.up - 1);
        }
    }
    if self.stair_west {
        stair(build, 1, rim - self.up, 0, 1, self.up, 3);
    } else {
        stair(build, front - 3, 2, 0, 1, self.up, 3);
        for y in range(self.up - 1, self.up + 3) {
            build.keep(yard, front, y, self.up);
        }
    }
    hx = self.house_x;
    build.solid(hx, rim, 0, hx + 4, self.wide - 1, self.up - 1);
    panel = stash(build, hx + 1, rim + 1, 0, 3, "ammo_grenades");
    sparking(build, float(hx) + 3.5, float(rim) - 0.1, 5.0, 3, 4.0);
    panel +>:Fires:+> build.sparks(float(hx) + 1.5, float(rim) - 0.1, 3.0, 3);
    if self.vent {
        vx = hx - 4;
        build.jump_pad(
            float(vx) + 0.5, float(rim) - 2.5, 0, float(vx) + 0.5, float(rim) + 2.0, self.up
        );
        for x in range(vx - 1, vx + 2) {
            build.keep(yard, x, rim, self.up);
        }
        sparking(build, float(vx) + 0.5, float(rim) - 2.5, 0.5, 1, 3.0);
    }
    build.doorway(yard, self.enter);
    for port in self.taken {
        build.doorway(yard, port);
    }
    walk_in = build.touch(2.0, 2.0, 0.0, 6.0, float(rim - 1), 8.0);
    bay = build.waiting();
    walk_in +>:Fires:+> bay;
    for index in range(dice.between(2, 3)) {
        build.foe(
            float(front) + 2.5,
            float(5 + index * 4) + 0.5,
            0,
            "monster_berserk" if index == 0 else mintro_foe(dice, self.danger),
            180.0,
            waits=bay,
        );
    }
    walk_y = float(rim) + 2.0;
    build.foe(
        3.5,
        walk_y,
        self.up,
        "monster_soldier_light",
        0.0,
        patrol=[
            [3.5, walk_y],
            [float(front) - 1.5, walk_y],
            [float(front) + 2.5, float(rim) - 3.0],
        ],
    );
    for index in range(dice.between(1, 2)) {
        build.foe(
            float(self.long) - 3.5,
            float(4 + index * 6) + 0.5,
            self.up,
            mintro_foe(dice, self.danger, index == 1),
            180.0,
        );
    }
    build.foe(
        float(self.long // 2) + 0.5, float(rim // 2) + 0.5, 0, mintro_foe(dice, self.danger), 90.0
    );
    if dice.chance(0.5) {
        build.foe(
            float(self.long // 2) + 0.5,
            float(rim // 2) + 0.5,
            self.up + 4,
            mintro_foe(dice, self.danger, False, True),
            180.0,
        );
    }
    build.supply(float(self.long) - 3.5, float(self.wide) - 3.5, self.up, Q2_ARMOR, "q2");
    build.supply(float(front) + 3.5, float(rim) - 2.5, 0, Q2_HEALTH, "q2");
    build.supply(2.5, 2.5, 0, "ammo_shells", "q2");
}

impl QuarryPit.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Quarry pit";
    self.source = MINTRO;
    self.district = level_district(MINTRO);
    self.long = dice.between(28, 32);
    self.wide = dice.between(26, 30);
    self.deep = dice.between(10, 12);
    self.tall = dice.between(26, 32);
    self.by_lift = dice.chance(0.35);
    seg = (self.long - 10) - 3;
    self.spiral_start = dice.between(0, max(0, seg - self.deep - 4));
    self.bridge_y = dice.between(self.wide // 2 - 2, self.wide // 2 + 1);
    self.pond = True;
    self.low = -self.deep - 7;
    self.high = self.tall + 1;
    cy = self.wide // 2;
    self.enter = Port(face=2, along=float(dice.between(6, self.wide - 7)), floor=0);
    self.leaves = [
        Port(face=1, along=float(self.long // 2), floor=0),
        Port(face=0, along=float(cy), floor=-self.deep),
        Port(face=3, along=float(dice.between(6, self.long - 7)), floor=0),
        Port(face=0, along=float(self.wide - 3), floor=0),
    ];
    visitor.place(self);
}

impl QuarryPit.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    low = -self.deep;
    px0 = 5;
    py0 = 5;
    px1 = self.long - 5;
    py1 = self.wide - 5;
    cy = self.wide // 2;
    quarry = build.room(
        1, 1, low, self.long - 1, self.wide - 1, self.tall, variant=dice.below(3), sky=True
    );
    build.level(quarry, 0);
    build.solid(1, 1, low, self.long - 1, py0, 0);
    build.solid(1, py1, low, self.long - 1, self.wide - 1, 0);
    build.solid(1, py0, low, px0, py1, 0);
    build.solid(px1, py0, low, self.long - 1, py1, 0);
    span_y = self.bridge_y;
    slab(build, px0, span_y, px1, span_y + 4, 0, 2);
    if self.by_lift {
        lift(build, px1 - 3, py0, px1, py0 + 3, low, 0);
        for x in range(px1 - 3, px1) {
            build.keep(quarry, x, py0 - 1, 0);
        }
        stair(build, px0, py0 + self.deep - 1, low, 3, self.deep, 3);
        for x in range(px0, px0 + 3) {
            build.keep(quarry, x, py0 - 1, 0);
        }
    } else {
        spiral(build, px0, py0, px1, py1, low, self.deep, 3, 3, self.spiral_start);
        for x in range(
            px0 + self.spiral_start + self.deep - 2, px0 + self.spiral_start + self.deep + 3
        ) {
            build.keep(quarry, x, py0 - 1, 0);
        }
    }
    if self.pond {
        build.pool(self.long // 2 - 6, py0 + 5, low - 5, self.long // 2 + 6, py1 - 3, low, 2);
    }
    build.widen(quarry, px1, cy - 2, low, self.long - 1, cy + 2, low + 8);
    build.doorway(quarry, self.enter);
    for port in self.taken {
        build.doorway(quarry, port);
    }
    ex = dice.between(px0 + 4, px1 - 8);
    store = build.room(ex, py1 + 1, low, ex + 4, py1 + 3, low + 5);
    build.widen(store, ex, py1, low, ex + 4, py1 + 1, low + 5);
    blast = build.breakable(
        float(ex), float(py1), float(low), float(ex + 4), float(py1 + 1), float(low + 5), 60
    );
    charges(
        build,
        blast,
        [
            [float(ex) + 1.0, float(py1) - 0.5, float(low + 2)],
            [float(ex) + 3.0, float(py1) - 1.5, float(low + 1)],
        ],
        0.25,
    );
    build.supply(float(ex) + 1.0, float(py1) + 2.0, low, "ammo_grenades", "q2");
    build.supply(float(ex) + 3.0, float(py1) + 2.0, low, Q2_HEALTH, "q2");
    ring = [
        [float(px0) + 4.5, float(py0) + 4.5],
        [float(px1) - 4.5, float(py0) + 4.5],
        [float(px1) - 4.5, float(py1) - 2.5],
        [float(px0) + 4.5, float(py1) - 2.5],
    ];
    build.foe(float(px0) + 4.5, float(py0) + 4.5, low, "monster_soldier_light", 0.0, patrol=ring);
    if dice.chance(0.6) {
        build.foe(
            float(px1) - 4.5,
            float(py1) - 2.5,
            low,
            "monster_soldier_light",
            180.0,
            patrol=[ring[2], ring[3], ring[0], ring[1]],
        );
    }
    crossing = build.touch(
        float(self.long // 2 - 1),
        float(span_y),
        0.0,
        float(self.long // 2 + 1),
        float(span_y + 4),
        6.0,
    );
    below = build.waiting();
    crossing +>:Fires:+> below;
    for index in range(dice.between(2, 3)) {
        build.foe(
            float(px0 + 3 + index * 4) + 0.5,
            float(py1) - 1.5,
            low,
            mintro_foe(dice, self.danger, index == 0),
            270.0,
            waits=below,
        );
    }
    build.foe(
        float(self.long) - 3.0,
        float(cy) + 0.5,
        low,
        mintro_foe(dice, self.danger, True),
        180.0,
        waits=below,
    );
    for index in range(dice.between(2, 3)) {
        build.foe(
            float(3 + index * 9) + 0.5,
            float(self.wide) - 3.0,
            0,
            mintro_foe(dice, self.danger),
            270.0,
        );
    }
    build.foe(
        float(self.long // 2) + 0.5,
        float(cy) + 0.5,
        6,
        mintro_foe(dice, self.danger, False, True),
        180.0,
    );
    sparking(build, 1.1, 2.5, 3.0, 0, 6.0);
    build.supply(2.5, 2.5, 0, Q2_HEALTH, "q2");
    build.supply(float(self.long // 2) + 0.5, float(span_y) + 2.0, 0, "ammo_bullets", "q2");
}

impl SlideBridge.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Slide bridge";
    self.source = MINTRO;
    self.district = level_district(MINTRO);
    self.spans = dice.between(3, 4);
    self.near = dice.between(7, 8);
    self.far = 3;
    self.long = 1 + self.near + self.spans * 3 + self.far + 1;
    self.wide = dice.between(14, 16);
    self.deep = dice.between(8, 10);
    self.gallery = dice.between(6, 7);
    self.lava = dice.chance(0.6);
    self.low_switch = dice.chance(0.5);
    self.tall = self.gallery + dice.between(22, 30);
    self.low = -2 * self.deep - 4;
    self.high = self.tall + 1;
    cy = self.wide // 2;
    self.enter = Port(face=2, along=float(dice.between(3, self.wide - 8)), floor=0);
    self.leaves = [Port(face=0, along=float(cy), floor=0)];
    if dice.chance(0.4) {
        self.leaves.append(Port(face=1, along=float(1 + self.near + 3), floor=self.gallery));
    }
    visitor.place(self);
}

impl SlideBridge.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    low = -self.deep;
    cy = self.wide // 2;
    x0 = 1 + self.near;
    x1 = self.long - 1 - self.far;
    chasm = build.room(
        1, 1, low, self.long - 1, self.wide - 1, self.tall, variant=dice.below(3), sky=True
    );
    build.level(chasm, 0);
    build.level(chasm, self.gallery);
    build.solid(1, 1, low, x0, self.wide - 1, 0);
    build.solid(x1, 1, low, self.long - 1, self.wide - 1, 0);
    burning(
        build, x0, 1, low, x1, self.wide - 1, low + 3, 4 if self.lava else 3, 20 if self.lava else 8
    );
    gy = self.wide - 4;
    slab(build, x0, gy, x1 - 4, self.wide - 1, self.gallery, 2);
    stair(build, x0 - self.gallery, gy, 0, 0, self.gallery, 3);
    for y in range(gy, self.wide - 1) {
        build.keep(chasm, x0 - 1, y, self.gallery);
    }
    build.doorway(chasm, self.enter);
    for port in self.taken {
        build.doorway(chasm, port);
    }
    for y in range(cy - 2, cy + 2) {
        build.keep(chasm, x0 - 1, y, 0);
        build.keep(chasm, x1, y, 0);
    }
    trip = build.push(
        float(self.long - 1), float(cy) + 3.5, 2.0 if self.low_switch else 9.0, 2, True
    );
    for index in range(self.spans) {
        late = build.delay(0.5 * float(index));
        trip +>:Fires:+> late;
        late +>:Fires:+> build.drawn(
            float(x0 + index * 3),
            float(cy - 2),
            float(x0 + index * 3 + 3),
            float(cy + 2),
            0,
            self.deep + 1,
        );
    }
    crate = build.breakable(float(x0 - 3), 1.0, 0.0, float(x0 - 1), 3.0, 2.0, 40);
    charges(build, crate, [[float(x0) - 2.0, 2.0, 1.0]], 0.0);
    brink = build.touch(float(x0 - 3), float(cy - 3), 0.0, float(x0), float(cy + 3), 6.0);
    far_side = build.waiting();
    brink +>:Fires:+> far_side;
    for index in range(dice.between(1, 2)) {
        build.foe(
            float(x1) + 1.5,
            float(cy) + (2.5 if index == 0 else -3.5),
            0,
            mintro_foe(dice, self.danger),
            180.0,
            waits=far_side,
        );
    }
    build.foe(
        float(x1) - 6.5,
        float(gy) + 1.5,
        self.gallery,
        mintro_foe(dice, self.danger, True),
        180.0,
        waits=far_side,
    );
    gallery_y = float(gy) + 1.5;
    build.foe(
        float(x0) + 1.5,
        gallery_y,
        self.gallery,
        "monster_soldier_light",
        0.0,
        patrol=[[float(x0) + 1.5, gallery_y], [float(x1) - 5.5, gallery_y]],
    );
    build.foe(
        float(x0 + x1) * 0.5, float(cy) + 0.5, 5, mintro_foe(dice, self.danger, False, True), 180.0
    );
    build.supply(2.5, float(self.wide) - 6.5, 0, Q2_HEALTH, "q2");
    build.supply(float(x1 - 5) + 0.5, float(gy) + 1.5, self.gallery, "ammo_bullets", "q2");
}

impl HoverCavern.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Hover cavern";
    self.source = MINTRO;
    self.district = level_district(MINTRO);
    self.drop = dice.between(14, 16);
    self.mid = self.drop // 2;
    self.long = dice.between(self.mid + 17, self.mid + 20);
    self.wide = dice.between(self.drop - self.mid + 15, self.drop - self.mid + 18);
    self.top = dice.between(16, 22);
    self.bridge = dice.chance(0.6);
    self.lake = True;
    self.low = -self.drop - 7;
    self.high = self.top + 26;
    cy = self.wide // 2;
    self.enter = Port(face=2, along=float(cy), floor=0);
    self.leaves = [
        Port(face=0, along=float(self.wide - 4), floor=-self.drop),
        Port(face=3, along=float(dice.between(9 + self.mid, self.long - 5)), floor=-self.mid),
        Port(face=1, along=float(dice.between(9, self.long - 6)), floor=-self.drop),
    ];
    if self.bridge {
        self.leaves.append(Port(face=0, along=float(self.wide - 4), floor=0));
    }
    visitor.place(self);
}

impl HoverCavern.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    low = -self.drop;
    cy = self.wide // 2;
    cave = build.room(1, 1, low, self.long - 1, self.wide - 1, self.top, variant=dice.below(3));
    build.level(cave, 0);
    build.level(cave, -self.mid);
    build.level(cave, low);
    slab(build, 1, 1, 7, self.wide - 1, 0, 2);
    stair(build, 6 + self.mid, 1, -self.mid, 2, self.mid, 3);
    slab(build, 7 + self.mid, 1, self.long - 1, 8, -self.mid, 2);
    stair(build, self.long - 4, 7 + self.drop - self.mid, low, 3, self.drop - self.mid, 3);
    if self.bridge {
        slab(build, 7, self.wide - 6, self.long - 1, self.wide - 2, 0, 2);
    }
    if self.lake {
        build.pool(9, 5, low - 5, self.long - 7, self.wide - 7, low, 2);
    }
    build.solid(1, self.wide - 5, low, 5, self.wide - 1, low + 8);
    for y in range(cy - 1, cy + 2) {
        build.keep(cave, 6, y, 0);
    }
    build.doorway(cave, self.enter);
    for port in self.taken {
        build.doorway(cave, port);
    }
    step_in = build.touch(1.0, float(cy - 2), 0.0, 4.0, float(cy + 2), 6.0);
    dark = build.waiting();
    step_in +>:Fires:+> dark;
    for index in range(dice.between(2, 3)) {
        build.foe(
            float(self.long // 2 + index * 3) + 0.5,
            float(cy + index * 2 - 2) + 0.5,
            -self.mid + 2,
            mintro_foe(dice, self.danger, False, True),
            180.0,
            waits=dark,
        );
    }
    foot = build.touch(
        float(self.long - 4),
        float(8 + self.drop - self.mid),
        float(low),
        float(self.long - 1),
        float(11 + self.drop - self.mid),
        float(low + 6),
    );
    foot +>:Fires:+> build.summon(
        1,
        self.wide - 4,
        low,
        "monster_mutant" if self.danger > 0.3 else "monster_berserk",
        float(self.long // 2) + 0.5,
        float(self.wide) - 4.5,
        low,
        0.0,
    );
    build.foe(
        9.5,
        float(self.wide) - 3.5,
        low,
        "monster_berserk",
        0.0,
        patrol=[[9.5, float(self.wide) - 3.5], [float(self.long) - 6.5, float(self.wide) - 3.5]],
    );
    build.foe(float(self.long) - 3.5, 4.5, -self.mid, mintro_foe(dice, self.danger), 180.0);
    if self.bridge {
        build.foe(
            float(self.long) - 3.5, float(self.wide) - 4.0, 0, mintro_foe(dice, self.danger), 180.0
        );
    }
    build.supply(float(self.long) - 6.5, 3.5, -self.mid, Q2_HEALTH, "q2");
    build.supply(9.5, 3.5, low, "ammo_bullets", "q2");
    build.supply(3.5, float(cy) + 3.5, 0, "ammo_shells", "q2");
}

impl ForemanShack.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Foreman shack (" + ("gold" if self.key == "key_gold" else "silver") + ")";
    self.source = MINTRO;
    self.district = level_district(MINTRO);
    self.long = dice.between(22, 24);
    self.hall_wide = dice.between(16, 18);
    self.wide = self.hall_wide + 4;
    self.ledge = dice.between(6, 7);
    self.way_up = dice.below(3);
    self.tall = self.ledge + 9;
    self.low = -self.ledge - 1;
    self.high = self.tall + 28;
    self.enter = Port(face=2, along=float(self.hall_wide // 2), floor=0);
    self.leaves = [];
    visitor.place(self);
}

impl ForemanShack.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    side = self.hall_wide - 1;
    cy = side // 2;
    cave = build.room(1, 1, 0, self.long - 1, side, self.tall, variant=dice.below(3));
    build.level(cave, self.ledge);
    build.doorway(cave, self.enter);
    lx = self.long - 7;
    build.solid(lx, 1, 0, self.long - 1, side, self.ledge);
    slab(build, 4, 1, lx, 4, self.ledge, 1);
    if self.way_up == 0 {
        stair(build, lx - self.ledge, cy, 0, 0, self.ledge, 3);
        for y in range(cy, cy + 3) {
            build.keep(cave, lx, y, self.ledge);
        }
    } elif self.way_up == 1 {
        lift(build, lx - 3, cy - 1, lx, cy + 2, 0, self.ledge);
        for y in range(cy - 1, cy + 2) {
            build.keep(cave, lx, y, self.ledge);
        }
    } else {
        press = build.push(2.5, 1.0, 1.0, 1);
        press +>:Fires:+> build.rising_steps(4, 4 + self.ledge - 1, 0, 3, self.ledge, 3);
        for x in range(4, 7) {
            build.keep(cave, x, 4, self.ledge);
        }
    }
    build.solid(lx + 2, cy - 4, self.ledge, lx + 3, cy - 1, self.ledge + 5);
    build.solid(lx + 2, cy + 2, self.ledge, lx + 3, cy + 5, self.ledge + 5);
    build.solid(lx + 2, cy - 4, self.ledge + 5, self.long - 1, cy + 5, self.ledge + 6);
    key_ambush(
        build,
        self.key,
        float(self.long) - 3.0,
        float(cy) + 0.5,
        self.ledge,
        side,
        0,
        [2, lx - 4],
        [mintro_foe(dice, self.danger, True), mintro_foe(dice, self.danger)],
    );
    sparking(build, float(lx) + 2.4, float(cy) - 2.5, float(self.ledge) + 3.0, 2, 5.0);
    guard = build.waiting();
    build.touch(
        float(lx),
        float(cy - 3),
        float(self.ledge),
        float(lx + 2),
        float(cy + 4),
        float(self.ledge + 6),
    ) +>:Fires:+> guard;
    build.foe(
        float(self.long) - 2.5,
        float(cy) - 3.0,
        self.ledge,
        mintro_foe(dice, self.danger),
        180.0,
        waits=guard,
    );
    build.foe(float(lx) + 1.0, 3.0, self.ledge, mintro_foe(dice, self.danger), 180.0);
    build.foe(
        5.5,
        2.5,
        self.ledge,
        "monster_soldier_light",
        0.0,
        patrol=[[5.5, 2.5], [float(lx) - 1.5, 2.5]],
    );
    build.supply(2.5, float(side) - 2.5, 0, Q2_HEALTH, "q2");
    build.supply(float(lx) - 2.5, 2.5, self.ledge, "ammo_bullets", "q2");
}

impl MineElevator.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Mine elevator" + (" (" + self.key[4:] + " door)" if self.key else "");
    self.source = MINTRO;
    self.district = level_district(MINTRO);
    self.long = dice.between(26, 28);
    self.wide = dice.between(16, 18);
    self.shaft = dice.between(9, 11);
    self.by_lift = dice.chance(0.5);
    self.tall = dice.between(13, 15);
    self.low = -self.shaft - 1;
    self.high = self.tall + 28;
    self.enter = Port(face=2, along=float(self.wide // 2), floor=0);
    self.leaves = [];
    visitor.place(self);
}

impl MineElevator.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    middle = self.wide // 2;
    wall = 8;
    low = -self.shaft;
    room = gate_into(build, dice, self.enter, self.long, self.wide, wall, low, self.tall, self.key);
    build.level(room, low);
    sx = wall + 6;
    build.solid(wall + 1, 1, low, sx, self.wide - 1, 0);
    if self.by_lift {
        build.solid(sx, 1, low, self.long - 1, middle - 3, 0);
        build.solid(sx, middle + 3, low, self.long - 1, self.wide - 1, 0);
        lift(build, sx, middle - 2, sx + 3, middle + 2, low, 0);
        for y in range(middle - 2, middle + 2) {
            build.keep(room, sx - 1, y, 0);
        }
        build.way_out(float(self.long) - 3.5, float(middle), low);
    } else {
        lap = len(ring_path(sx, 1, self.long - 1, self.wide - 1, 3));
        start = (lap - self.shaft - 3) % lap;
        spiral(build, sx, 1, self.long - 1, self.wide - 1, low, self.shaft, 3, 3, start);
        build.way_out(float(sx + self.long - 1) * 0.5, float(middle), low);
    }
    slab(build, self.long - 4, 1, self.long - 1, self.wide - 1, 6, 1);
    build.foe(float(self.long) - 2.5, float(middle) + 0.5, 6, mintro_foe(dice, self.danger), 180.0);
    build.touch(
        float(wall + 1), float(middle - 2), 0.0, float(wall + 3), float(middle + 2), 6.0
    ) +>:Fires:+> build.objective("Take the mine elevator down.");
    door_touch = build.touch(float(wall + 1), 1.0, 0.0, float(wall + 2), float(self.wide - 1), 6.0);
    floor_guard = build.waiting();
    door_touch +>:Fires:+> floor_guard;
    for index in range(dice.between(1, 2)) {
        build.foe(
            float(sx) - 2.0,
            2.5 + float(index) * (float(self.wide) - 5.0),
            0,
            mintro_foe(dice, self.danger),
            180.0,
            waits=floor_guard,
        );
    }
    start_down = build.touch(
        float(sx), 1.0, float(low), float(self.long - 1), float(self.wide - 1), float(low + 4)
    );
    charges(
        build,
        start_down,
        [
            [float(self.long) - 1.5, float(middle) - 4.0, 4.0],
            [float(self.long) - 1.5, float(middle) + 4.0, 3.0],
        ],
        0.4,
    );
    sparking(build, float(sx) + 0.5, 1.1, 3.0, 1, 4.0);
    for index in range(dice.between(2, 3)) {
        build.foe(
            float(wall) - 3.5,
            2.5 + float(index) * 4.0,
            0,
            mintro_foe(dice, self.danger, index == 0),
            180.0,
        );
    }
    build.foe(
        float(sx) + 3.5, float(middle) + 0.5, low, mintro_foe(dice, self.danger, True), 180.0
    );
    build.supply(2.5, 2.5, 0, Q2_HEALTH, "q2");
}

impl make_mintro(name: str, key: str) -> Prefab {
    if name == "road" {
        return CliffRoad();
    }
    if name == "yard" {
        return PipeYard();
    }
    if name == "bridge" {
        return SlideBridge();
    }
    if name == "cavern" {
        return HoverCavern();
    }
    if name == "quarry" {
        return QuarryPit();
    }
    if name == "shack" {
        return ForemanShack(key=key or "key_silver");
    }
    return MineElevator(key=key);
}
