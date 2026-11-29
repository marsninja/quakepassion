impl hurt(
    build: Raising, x0: float, y0: float, z0: float, x1: float, y1: float, z1: float, damage: int
) {
    build.put_box(
        {"classname": "trigger_hurt", "dmg": str(damage)}, x0, y0, z0, x1, y1, z1, "trigger"
    );
}

impl wall_spikes(build: Raising, cell: list[int], z: float, cue: Cue) {
    face = cell[4];
    cx = float(cell[0] + cell[2]) * 0.5;
    cy = float(cell[1] + cell[3]) * 0.5;
    if face == 3 {
        cue +>:Fires:+> build.spikes(cx, float(cell[1]) + 0.1, z, 1);
    } elif face == 1 {
        cue +>:Fires:+> build.spikes(cx, float(cell[3]) - 0.1, z, 3);
    } elif face == 0 {
        cue +>:Fires:+> build.spikes(float(cell[2]) - 0.1, cy, z, 2);
    } else {
        cue +>:Fires:+> build.spikes(float(cell[0]) + 0.1, cy, z, 0);
    }
}

impl PitApproach.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Pit approach";
    self.source = END;
    self.district = level_district(END);
    self.long = dice.between(30, 34);
    self.wide = dice.between(18, 22);
    self.tall = dice.between(27, 32);
    self.deep = dice.between(11, 13);
    self.causeway = dice.chance(0.6);
    self.low = -self.deep - 1;
    self.high = self.tall + 1;
    middle = float(self.wide // 2);
    self.enter = Port(face=2, along=middle, floor=0);
    self.leaves = [
        Port(face=0, along=middle, floor=0),
        Port(face=1, along=float(self.long - 3), floor=0),
        Port(face=3, along=float(self.long - 3), floor=0),
    ];
    visitor.place(self);
}

impl PitApproach.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    middle = self.wide // 2;
    hall = build.room(1, 1, 0, self.long - 1, self.wide - 1, self.tall, variant=dice.below(3));
    x0 = 7;
    x1 = self.long - 7;
    build.pool(x0, 1, -self.deep, x1, self.wide - 1, 0, 2, False, False);
    pool_steps(build, x0, 1, self.deep, 2);
    pool_steps(build, x0, self.wide - 3, self.deep, 2);
    if self.causeway {
        build.solid(x0, middle - 1, -1, x1, middle + 2, 0);
        for x in range(x0 + 3, x1 - 1, 5) {
            build.solid(x, middle - 1, -self.deep, x + 1, middle + 2, -1);
        }
        for y in range(middle - 1, middle + 2) {
            build.keep(hall, x0 - 1, y, 0);
            build.keep(hall, x1, y, 0);
        }
        crossing = build.touch(
            float((x0 + x1) // 2 - 1),
            float(middle - 1),
            0.0,
            float((x0 + x1) // 2 + 1),
            float(middle + 2),
            6.0,
        );
    } else {
        build.teleporter(4.0, float(middle) + 0.5, 0, float(x1) + 3.0, float(middle) + 0.5, 0, 0.0);
        build.teleporter(float(x1) + 3.0, 3.0, 0, 3.0, 3.0, 0, 180.0);
        crossing = build.touch(
            float(x1), float(middle - 3), 0.0, float(x1 + 6), float(middle + 3), 6.0
        );
    }
    ay = 2 if dice.chance(0.5) else self.wide - 5;
    build.room(x1, ay, -self.deep, x1 + 3, ay + 3, 4 - self.deep);
    flood(build, x1, ay, -self.deep, x1 + 3, ay + 3, 4 - self.deep);
    build.secret(
        float(x1), float(ay), float(-self.deep), float(x1 + 3), float(ay + 3), float(4 - self.deep)
    );
    build.supply(float(x1) + 2.0, float(ay) + 1.5, -self.deep, "item_artifact_super_damage");
    build.doorway(hall, self.enter);
    for port in self.taken {
        build.doorway(hall, port);
    }
    build.start(2.5, float(middle) + 0.5, 0, 0.0);
    build.supply(2.5, 2.5, 0, "item_shells");
    build.touch(
        1.0, float(middle - 2), 0.0, 4.0, float(middle + 2), 6.0, True, "Shub-Niggurath's Pit"
    );
    risen = build.waiting();
    rising = build.delay(0.8);
    crossing +>:Fires:+> rising;
    rising +>:Fires:+> risen;
    for index in range(dice.between(2, 3)) {
        build.foe(
            float(x0 + 4 + index * 5) + 0.5,
            float(middle) + (4.5 if index % 2 == 0 else -3.5),
            9,
            "monster_wizard",
            180.0,
            waits=risen,
        );
    }
    for index in range(2) {
        build.foe(
            float(x0 + 3 + index * 6) + 0.5, float(middle) + 3.5, 2 - self.deep, "monster_fish", 0.0
        );
    }
    build.foe(
        float(x1) + 3.5,
        2.5,
        0,
        "monster_demon1" if self.danger > 0.2 else "monster_wizard",
        90.0,
        patrol=[[float(x1) + 3.5, 2.5], [float(x1) + 3.5, float(self.wide) - 2.5]],
    );
    build.foe(
        float(x1) + 2.5, float(middle) + 3.5, 0, END_FOES.pick(dice, self.danger, True), 180.0
    );
    build.supply(float(self.long) - 2.5, 2.5, 0, "item_health");
}

impl TeleportIslands.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Teleport islands";
    self.source = END;
    self.district = level_district(END);
    self.two = dice.chance(0.5);
    self.long = dice.between(30, 32) if self.two else dice.between(26, 28);
    self.wide = dice.between(18, 20);
    self.tall = dice.between(27, 32);
    self.low = -7;
    self.high = self.tall + 8;
    middle = float(self.wide // 2);
    self.enter = Port(face=2, along=middle, floor=0);
    self.leaves = [
        Port(face=0, along=middle, floor=0),
        Port(face=1, along=float(self.long - 3), floor=0),
        Port(face=3, along=float(self.long - 3), floor=0),
    ];
    visitor.place(self);
}

impl TeleportIslands.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    middle = self.wide // 2;
    hall = build.room(1, 1, 0, self.long - 1, self.wide - 1, self.tall, variant=dice.below(3));
    build.level(hall, 7);
    x0 = 7;
    x1 = self.long - 6;
    build.pool(x0, 1, -6, x1, self.wide - 1, 0, 4, False, False);
    hurt(build, float(x0), 1.0, -6.0, float(x1), float(self.wide - 1), -1.0, 20);
    islands: list[list[int]] = [];
    if self.two {
        islands = [[x0 + (x1 - x0) // 3, middle - 4], [x0 + 2 * (x1 - x0) // 3, middle + 3]];
    } else {
        islands = [[(x0 + x1) // 2, middle]];
    }
    for at in islands {
        build.solid(at[0] - 3, at[1] - 2, -6, at[0] + 3, at[1] + 2, 1);
    }
    first = islands[0];
    build.teleporter(
        4.0, float(middle) + 0.5, 0, float(first[0]) - 1.5, float(first[1]) - 0.5, 1, 0.0
    );
    if self.two {
        second = islands[1];
        build.teleporter(
            float(first[0]) + 1.5,
            float(first[1]) + 0.5,
            1,
            float(second[0]) - 1.5,
            float(second[1]) - 0.5,
            1,
            0.0,
        );
        last = second;
    } else {
        last = first;
    }
    build.teleporter(
        float(last[0]) + 1.5, float(last[1]) + 0.5, 1, float(x1) + 3.0, float(middle) + 0.5, 0, 0.0
    );
    build.teleporter(float(x1) + 2.5, 3.0, 0, 3.0, 3.0, 0, 180.0);
    ly0 = middle + 3;
    ly1 = self.wide - 3;
    build.solid(self.long - 4, ly0, 6, self.long - 1, ly1, 7);
    for y in range(ly0, ly1) {
        build.keep(hall, self.long - 4, y, 7);
    }
    for x in range(self.long - 4, self.long - 1) {
        build.keep(hall, x, ly0, 7);
        build.keep(hall, x, ly1 - 1, 7);
    }
    build.teleporter(
        float(last[0]) - 1.5,
        float(last[1]) + 1.0,
        1,
        float(self.long) - 2.5,
        float(ly0) + 1.5,
        7,
        180.0,
    );
    build.secret(float(self.long - 4), float(ly0), 7.0, float(self.long - 1), float(ly1), 10.0);
    build.supply(
        float(self.long) - 2.5,
        float(ly1) - 1.5,
        7,
        "item_artifact_super_damage" if dice.chance(0.4) else "item_armor2",
    );
    build.doorway(hall, self.enter);
    for port in self.taken {
        build.doorway(hall, port);
    }
    landed = build.touch(
        float(first[0] - 3), float(first[1] - 2), 1.0, float(first[0] + 3), float(first[1] + 2), 7.0
    );
    landed +>:Fires:+> build.summon(
        1, 1, self.tall + 1, "monster_demon1", 3.5, float(middle) + 3.5, 0, 0.0
    );
    scrags = build.waiting();
    landed +>:Fires:+> scrags;
    for index in range(dice.between(2, 3)) {
        build.foe(
            float(x0 + 3 + index * 4) + 0.5,
            2.5 + float(index % 2) * float(self.wide - 5),
            10,
            "monster_wizard",
            90.0,
            waits=scrags,
        );
    }
    build.foe(
        float(last[0]) + 1.5, float(last[1]) - 1.5, 1, END_FOES.pick(dice, self.danger), 180.0
    );
    for index in range(dice.between(1, 2)) {
        build.foe(
            float(x1) + 3.0,
            float(self.wide) - 8.0 - float(index) * 2.5,
            0,
            END_FOES.pick(dice, self.danger, index == 0),
            180.0,
        );
    }
    build.supply(2.5, float(self.wide) - 2.5, 0, "item_health");
    build.supply(float(self.long) - 2.5, float(middle) + 0.5, 0, "item_cells");
}

impl ShubHall.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Shub hall";
    self.source = END;
    self.district = level_district(END);
    self.long = dice.between(28, 30);
    self.wide = dice.between(24, 26);
    self.balcony = dice.between(11, 13);
    self.bridged = dice.chance(0.4);
    self.lava = dice.chance(0.35);
    self.tall = self.balcony + dice.between(15, 18);
    self.low = -8;
    self.high = self.tall + 1;
    middle = float(self.wide // 2);
    self.enter = Port(face=2, along=middle, floor=0);
    self.leaves = [
        Port(face=1, along=float(self.long // 2), floor=self.balcony),
        Port(face=0, along=middle, floor=0),
        Port(face=3, along=float(self.long // 2), floor=self.balcony),
        Port(face=1, along=4.0, floor=0),
    ];
    visitor.place(self);
}

impl ShubHall.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    cx = self.long // 2;
    cy = self.wide // 2;
    hall = build.room(1, 1, 0, self.long - 1, self.wide - 1, self.tall, variant=dice.below(3));
    build.level(hall, self.balcony);
    moat = 3 if self.lava else 7;
    build.pool(cx - 9, cy - 8, -moat, cx + 9, cy + 8, 0, 4 if self.lava else 2, False, True, True);
    build.solid(cx - 4, cy - 3, -moat, cx + 4, cy + 3, 1);
    under = self.balcony - 1;
    build.solid(cx - 6, self.wide - 4, under, cx + 6, self.wide - 1, self.balcony);
    build.solid(cx - 6, 1, under, cx + 6, 4, self.balcony);
    if self.bridged {
        build.solid(cx - 9, cy - 1, -1, cx - 4, cy + 2, 1);
        for y in range(cy - 1, cy + 2) {
            build.keep(hall, cx - 10, y, 0);
        }
    } else {
        build.teleporter(4.0, float(cy) + 0.5, 0, float(cx) - 2.5, float(cy) + 0.5, 1, 0.0);
    }
    build.teleporter(
        float(cx) + 1.5,
        float(cy) + 1.5,
        1,
        float(cx) + 0.5,
        float(self.wide) - 2.5,
        self.balcony,
        90.0,
    );
    build.teleporter(
        float(cx) + 1.5, float(cy) - 1.5, 1, float(cx) + 0.5, 2.5, self.balcony, 270.0
    );
    build.teleporter(
        float(cx) - 4.5, float(self.wide) - 2.5, self.balcony, 3.0, float(self.wide) - 3.0, 0, 0.0
    );
    build.teleporter(float(cx) - 4.5, 2.5, self.balcony, 3.0, 3.0, 0, 0.0);
    for x in range(cx - 5, cx + 5) {
        build.keep(hall, x, self.wide - 4, self.balcony);
        build.keep(hall, x, 3, self.balcony);
    }
    build.doorway(hall, self.enter);
    for port in self.taken {
        build.doorway(hall, port);
    }
    island = build.touch(float(cx - 4), float(cy - 3), 1.0, float(cx + 4), float(cy + 3), 7.0);
    above = build.waiting();
    island +>:Fires:+> above;
    build.foe(
        float(cx) + 4.5,
        float(self.wide) - 2.5,
        self.balcony,
        "monster_shalrath" if self.danger > 0.3 else "monster_wizard",
        270.0,
        waits=above,
    );
    build.foe(
        float(cx) + 4.5, 2.5, self.balcony, END_FOES.pick(dice, self.danger), 90.0, waits=above
    );
    for index in range(dice.between(2, 3)) {
        build.foe(
            float(cx + 9) + 0.5,
            3.5 + float(index) * 5.0,
            0,
            END_FOES.pick(dice, self.danger),
            180.0,
        );
    }
    build.foe(float(cx) - 1.5, float(cy) - 1.5, 1, END_FOES.pick(dice, self.danger, True), 180.0);
    build.foe(
        3.5,
        6.5,
        0,
        "monster_demon1" if self.danger > 0.2 else "monster_wizard",
        90.0,
        patrol=[[3.5, 6.5], [3.5, float(self.wide) - 6.5]],
    );
    build.supply(float(cx) - 2.5, 2.5, self.balcony, "item_health");
    build.supply(3.0, 3.0, 0, "item_rockets");
}

impl ShamblerGate.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Shambler gate";
    self.source = END;
    self.district = level_district(END);
    self.gallery = dice.between(8, 9);
    self.both = dice.chance(0.6);
    self.long = dice.between(38, 40);
    self.wide = dice.between(18, 22);
    self.tall = dice.between(27, 32);
    self.low = -8;
    self.high = self.tall + 1;
    middle = float(self.wide // 2);
    self.enter = Port(face=2, along=middle, floor=0);
    self.leaves = [
        Port(face=0, along=middle, floor=0),
        Port(face=1, along=float(self.long - 4), floor=0),
        Port(face=3, along=float(self.long - 4), floor=0),
    ];
    visitor.place(self);
}

impl ShamblerGate.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    middle = self.wide // 2;
    gx = self.long - 10;
    hall = build.room(1, 1, 0, gx, self.wide - 1, self.tall, variant=dice.below(3));
    beyond = build.room(gx + 1, 1, 0, self.long - 1, self.wide - 1, 24, variant=dice.below(3));
    build.level(hall, self.gallery);
    build.widen(beyond, gx, middle - 4, 0, gx + 1, middle + 4, 12);
    door = build.opened(float(gx), float(middle - 4), 0.0, float(gx + 1), float(middle + 4), 12.0);
    dx = gx - 6;
    build.solid(dx, 1, 0, gx, self.wide - 1, 1);
    build.solid(dx + 1, 1, 1, gx - 1, self.wide - 1, 2);
    mx = dx - 9;
    build.pool(mx, 1, -6, dx - 1, self.wide - 1, 0, 4, False, False);
    pool_steps(build, mx, 1, 5, 2);
    pool_steps(build, mx, self.wide - 3, 5, 2);
    hurt(build, float(mx), 1.0, -6.0, float(dx - 1), float(self.wide - 1), -1.0, 25);
    build.solid(mx, middle - 2, -1, dx - 1, middle + 2, 0);
    for y in range(middle - 2, middle + 2) {
        build.keep(hall, mx - 1, y, 0);
        build.keep(hall, dx - 1, y, 0);
    }
    sides = [0, 1] if self.both else [1];
    g = 4;
    for side in sides {
        y0 = 1 if side == 0 else self.wide - 1 - g;
        build.solid(2 + self.gallery, y0, self.gallery - 1, gx - 1, y0 + g, self.gallery);
        stair(build, 2, y0, 0, 0, self.gallery, g);
        for y in range(y0, y0 + g) {
            build.keep(hall, 2 + self.gallery, y, self.gallery);
            build.keep(hall, 1 + self.gallery, y, self.gallery);
        }
        build.foe(float(dx) + 2.5, float(y0) + 2.0, self.gallery, "monster_wizard", 180.0);
    }
    build.doorway(hall, self.enter);
    for port in self.taken {
        build.doorway(beyond, port);
    }
    slain = build.cue([], "slain");
    grinding = build.delay(1.0);
    slain +>:Fires:+> grinding;
    grinding +>:Fires:+> door;
    beyond_wake = build.waiting();
    slain +>:Fires:+> beyond_wake;
    guardian = "monster_shambler"
        if self.danger > 0.4
        else ("monster_ogre" if self.danger < 0.15 else "monster_demon1");
    counted_foe(build, float(gx) - 3.0, float(middle) + 0.5, 2, guardian, 180.0, slain);
    build.touch(
        1.0,
        float(middle - 2),
        0.0,
        4.0,
        float(middle + 2),
        6.0,
        True,
        "The great door opens only when its guardian is dead",
    );
    for index in range(dice.between(2, 3)) {
        build.foe(
            float(self.long) - 3.5,
            3.5 + float(index) * 4.0,
            0,
            END_FOES.pick(dice, self.danger),
            180.0,
            waits=beyond_wake,
        );
    }
    build.foe(
        4.5,
        float(middle) + 0.5,
        0,
        "monster_demon1" if self.danger > 0.2 else "monster_wizard",
        0.0,
        patrol=[[4.5, float(middle) + 0.5], [float(mx) - 2.5, float(middle) + 0.5]],
    );
    build.supply(2.5, 2.5, 0, "item_health");
    build.supply(float(dx) + 2.5, 2.5, 2, "item_rockets");
    build.supply(float(self.long) - 2.5, float(middle) + 0.5, 0, "item_health");
}

impl SpikeClimb.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Spike climb";
    self.source = END;
    self.district = level_district(END);
    self.long = dice.between(12, 14);
    self.wide = dice.between(12, 14);
    lap = len(ring_path(1, 1, self.long - 1, self.wide - 1, 3));
    fits: list[int] = [];
    for steps in range(lap + 2, lap + 14) {
        landing = ring_landing(1, 1, self.long - 1, self.wide - 1, 3, steps, 4);
        if landing and landing[0] != 2.0 {
            fits.append(steps);
        }
    }
    self.steps = fits[dice.below(len(fits))];
    self.tall = self.steps + 12;
    self.low = -7;
    self.high = self.tall + 1;
    top = ring_landing(1, 1, self.long - 1, self.wide - 1, 3, self.steps, 4);
    self.enter = Port(face=2, along=float(self.wide // 2), floor=0);
    self.leaves = [
        Port(face=int(top[0]), along=top[1], floor=self.steps),
        Port(face=0, along=float(self.wide // 2), floor=0),
    ];
    visitor.place(self);
}

impl SpikeClimb.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    shaft = build.room(1, 1, 0, self.long - 1, self.wide - 1, self.tall, variant=dice.below(3));
    build.level(shaft, self.steps // 2);
    build.level(shaft, self.steps);
    build.pool(4, 4, -6, self.long - 4, self.wide - 4, 0, 3, False, True, True);
    landing = spiral(build, 1, 1, self.long - 1, self.wide - 1, 0, self.steps, 3, 4);
    build.doorway(shaft, self.enter);
    for port in self.taken {
        build.doorway(shaft, port);
    }
    path = ring_path(1, 1, self.long - 1, self.wide - 1, 3);
    for quarter in range(1, 5) {
        at = quarter * self.steps // 5;
        cell = path[at % len(path)];
        z = at + 1;
        trap = build.touch(
            float(cell[0]),
            float(cell[1]),
            float(z),
            float(cell[2]),
            float(cell[3]),
            float(z + 5),
            False,
        );
        trap.items[0]["wait"] = "1";
        wall_spikes(build, cell, float(z) + 1.5, trap);
    }
    half = path[(self.steps // 2) % len(path)];
    roused = build.touch(
        float(half[0]),
        float(half[1]),
        float(self.steps // 2 + 1),
        float(half[2]),
        float(half[3]),
        float(self.steps // 2 + 7),
    );
    above = build.waiting();
    roused +>:Fires:+> above;
    top = landing[2];
    build.foe(
        float(top[0] + top[2]) * 0.5,
        float(top[1] + top[3]) * 0.5,
        self.steps,
        END_FOES.pick(dice, self.danger, True),
        180.0,
        waits=above,
    );
    for index in range(dice.between(2, 3)) {
        build.foe(
            float(self.long // 2) + 0.5,
            float(self.wide // 2) + 0.5,
            6 + index * 8,
            "monster_wizard",
            float(index * 120),
        );
    }
    build.supply(
        float(top[0] + top[2]) * 0.5, float(top[1] + top[3]) * 0.5 + 0.5, self.steps, "item_health"
    );
    mid = path[(self.steps // 3) % len(path)];
    build.supply(
        float(mid[0] + mid[2]) * 0.5,
        float(mid[1] + mid[3]) * 0.5,
        self.steps // 3 + 1,
        "item_rockets",
    );
}

impl PitKey.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Pit key (" + ("gold" if self.key == "key_gold" else "silver") + ")";
    self.source = END;
    self.district = level_district(END);
    self.spires = dice.between(2, 3);
    self.rung = dice.between(4, 6);
    self.long = 8 + 8 * self.spires + dice.between(2, 4);
    self.hall_wide = dice.between(18, 20);
    self.wide = self.hall_wide + 4;
    self.tall = dice.between(26, 30);
    self.low = -7;
    self.high = self.tall + 8;
    self.enter = Port(face=2, along=float(self.hall_wide // 2), floor=0);
    self.leaves = [];
    visitor.place(self);
}

impl PitKey.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    side = self.hall_wide - 1;
    cy = side // 2;
    hall = build.room(1, 1, 0, self.long - 1, side, self.tall, variant=dice.below(3));
    build.doorway(hall, self.enter);
    x0 = 6;
    build.pool(x0, 1, -6, self.long - 1, side, 0, 4, False, False);
    hurt(build, float(x0), 1.0, -6.0, float(self.long - 1), float(side), -1.0, 20);
    tops: list[list[int]] = [];
    for index in range(self.spires) {
        sx = x0 + 3 + index * 8;
        sy = cy + (4 if (index + dice.below(2)) % 2 == 0 else -4);
        z = self.rung * (index + 1);
        build.solid(sx - 2, sy - 2, -6, sx + 2, sy + 2, z);
        build.level(hall, z);
        tops.append([sx, sy, z]);
    }
    at = tops[0];
    build.teleporter(3.5, float(cy) + 0.5, 0, float(at[0]) - 1.0, float(at[1]), at[2], 0.0);
    for index in range(self.spires - 1) {
        here_top = tops[index];
        next_top = tops[index + 1];
        build.teleporter(
            float(here_top[0]) + 1.0,
            float(here_top[1]) + 1.0,
            here_top[2],
            float(next_top[0]) - 1.0,
            float(next_top[1]),
            next_top[2],
            0.0,
        );
        build.foe(
            float(here_top[0]) + 1.0,
            float(here_top[1]) - 1.0,
            here_top[2],
            END_FOES.pick(dice, self.danger),
            0.0,
        );
    }
    last = tops[-1];
    build.teleporter(float(last[0]) + 1.0, float(last[1]) + 1.0, last[2], 3.0, 3.0, 0, 180.0);
    key_ambush(
        build,
        self.key,
        float(last[0]) + 1.0,
        float(last[1]) - 1.0,
        last[2],
        side,
        0,
        [2],
        [END_FOES.pick(dice, self.danger, True)],
    );
    taken = build.touch(
        float(last[0]),
        float(last[1] - 2),
        float(last[2]),
        float(last[0] + 2),
        float(last[1]),
        float(last[2] + 6),
    );
    taken +>:Fires:+> build.summon(
        1,
        1,
        self.tall + 1,
        "monster_shalrath" if self.danger > 0.3 else "monster_wizard",
        4.0,
        float(side) - 4.0,
        0,
        0.0,
    );
    for index in range(dice.between(1, 2)) {
        build.foe(
            float(x0 + 5 + index * 6) + 0.5, float(cy) + 0.5, 8 + index * 4, "monster_wizard", 180.0
        );
    }
    build.foe(3.0, float(side) - 3.0, 0, END_FOES.pick(dice, self.danger), 0.0);
    build.supply(2.5, 2.5, 0, "item_health");
}

impl ShubPit.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Shub pit" + (" (" + self.key[4:] + " door)" if self.key else "");
    self.source = END;
    self.district = level_district(END);
    self.long = dice.between(22, 24);
    self.wide = dice.between(16, 18);
    self.deep = dice.between(14, 18);
    self.tall = dice.between(12, 16);
    self.low = -self.deep - 1;
    self.high = self.tall + 1;
    self.enter = Port(face=2, along=float(self.wide // 2), floor=0);
    self.leaves = [];
    visitor.place(self);
}

impl ShubPit.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    middle = self.wide // 2;
    low = -self.deep;
    wall = 7;
    hall = build.room(1, 1, 0, wall, self.wide - 1, 10, variant=dice.below(3));
    pit = build.room(
        wall + 1, 1, low, self.long - 1, self.wide - 1, self.tall, variant=dice.below(3)
    );
    build.level(pit, 0);
    build.level(pit, low);
    build.doorway(hall, self.enter);
    build.widen(pit, wall, middle - 2, 0, wall + 1, middle + 2, 8);
    if self.key {
        build.rising_door(
            float(wall),
            float(middle - 2),
            0.0,
            float(wall + 1),
            float(middle + 2),
            8.0,
            {"key": self.key, "wait": "-1"},
        );
    }
    build.solid(wall + 1, 1, low, wall + 4, self.wide - 1, 0);
    path = ring_path(wall + 1, 1, self.long - 1, self.wide - 1, 2);
    top = 0;
    for (index, cell) in enumerate(path) {
        if cell[4] == 1 and cell[0] == wall + 4 {
            top = index;
        }
    }
    start = top - self.deep + 1 + len(path);
    spiral(build, wall + 1, 1, self.long - 1, self.wide - 1, low, self.deep, 2, 0, start);
    build.keep(pit, wall + 3, self.wide - 2, 0);
    build.keep(pit, wall + 3, self.wide - 3, 0);
    build.way_out(float(self.long + wall) * 0.5 + 1.0, float(middle), low);
    half = path[(start + self.deep // 2) % len(path)];
    z = low + self.deep // 2 + 1;
    halfway = build.touch(
        float(half[0]), float(half[1]), float(z), float(half[2]), float(half[3]), float(z + 6)
    );
    wall_spikes(build, half, float(z) + 1.5, halfway);
    guards = build.waiting();
    later = build.delay(2.0);
    halfway +>:Fires:+> later;
    later +>:Fires:+> guards;
    for index in range(dice.between(1, 2)) {
        build.foe(
            float(self.long) - 4.5,
            float(middle) + 2.5 - float(index) * 5.0,
            low,
            END_FOES.pick(dice, self.danger, True),
            180.0,
            waits=guards,
        );
    }
    for index in range(dice.between(2, 3)) {
        build.foe(
            float(wall) - 3.5,
            2.5 + float(index) * 4.0,
            0,
            END_FOES.pick(dice, self.danger, index == 0),
            180.0,
        );
    }
    build.foe(float(self.long + wall) * 0.5, float(middle) + 0.5, low + 4, "monster_wizard", 0.0);
    build.supply(2.5, 2.5, 0, "item_health");
}

impl make_end(name: str, key: str) -> Prefab {
    if name == "approach" {
        return PitApproach();
    }
    if name == "islands" {
        return TeleportIslands();
    }
    if name == "hall" {
        return ShubHall();
    }
    if name == "shambler" {
        return ShamblerGate();
    }
    if name == "climb" {
        return SpikeClimb();
    }
    if name == "key" {
        return PitKey(key=key or "key_gold");
    }
    return ShubPit(key=key);
}
