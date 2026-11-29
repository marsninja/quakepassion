impl tanks_along(
    build: Raising, side: int, xs: list[int], floor: int, deep: int, high: int
) -> list[list[list[float]]] {
    panes: list[list[float]] = [];
    inside: list[list[float]] = [];
    for at in xs {
        tank = build.room(at, side + 1, floor, at + 3, side + 1 + deep, floor + high);
        build.widen(tank, at, side, floor, at + 3, side + 1, floor + high - 1);
        panes.append([
            float(at),
            float(side),
            float(floor),
            float(at + 3),
            float(side + 1),
            float(floor + high - 1),
        ]);
        inside.append([float(at) + 1.5, float(side) + 1.0 + float(deep) * 0.5, float(floor)]);
    }
    return [panes, inside];
}

impl Decontamination.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Decontamination";
    self.source = LAB;
    self.district = level_district(LAB);
    self.long = dice.between(34, 36);
    self.side = dice.between(14, 16);
    self.wide = self.side + 5;
    self.deck_z = 7;
    self.tall = self.deck_z + 8;
    self.lock_x = dice.between(16, 17);
    self.sunken = dice.chance(0.5);
    self.low = -9;
    self.high = self.tall + 1;
    middle = float(self.side // 2 + 1);
    self.enter = Port(face=2, along=middle, floor=0);
    self.leaves = [
        Port(face=0, along=middle, floor=-3 if self.sunken else 0),
        Port(face=3, along=float(self.lock_x + 8), floor=0),
        Port(face=1, along=5.5, floor=self.deck_z),
    ];
    visitor.place(self);
}

impl Decontamination.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    side = self.side;
    middle = side // 2 + 1;
    lx = self.lock_x;
    hall = build.room(1, 1, 0, lx, side, self.tall, variant=dice.below(3));
    chamber = build.room(lx + 1, 1, 0, lx + 5, side, self.tall, variant=dice.below(3));
    beyond = build.room(lx + 6, 1, 0, self.long - 1, side, self.tall, variant=dice.below(3));
    build.level(hall, self.deck_z);
    deck(build, 3, 1, 8, side, self.deck_z);
    stair(build, 8 + self.deck_z - 1, 1, 0, 2, self.deck_z, 3);
    keep_box(build, hall, 7, 1, 8, 4, self.deck_z);
    build.widen(hall, 4, side, self.deck_z, 8, self.wide - 2, self.deck_z + 8);
    build.widen(chamber, lx, middle - 2, 0, lx + 1, middle + 2, 8);
    build.rising_door(
        float(lx), float(middle - 2), 0.0, float(lx + 1), float(middle + 2), 8.0, {"wait": "-1"}
    );
    build.widen(beyond, lx + 5, middle - 2, 0, lx + 6, middle + 2, 8);
    far_door = build.opened(
        float(lx + 5), float(middle - 2), 0.0, float(lx + 6), float(middle + 2), 8.0
    );
    cycle = build.push(float(lx + 3), float(side), 2.5, 3);
    build.touch(
        float(lx + 1),
        1.0,
        0.0,
        float(lx + 3),
        float(side),
        6.0,
        True,
        "Press the panel to run the decontamination cycle",
    );
    cycle +>:Fires:+> build.objective("Decontamination cycle engaged", False);
    sparking(build, float(lx) + 1.5, 1.2, 9.0, 1, 2.0);
    cycle +>:Fires:+> build.sparks(float(lx) + 3.0, 2.0, 8.0, 1);
    cycle +>:Fires:+> build.sparks(float(lx) + 3.0, float(side) - 1.0, 8.0, 3);
    done = build.delay(2.5);
    cycle +>:Fires:+> done;
    done +>:Fires:+> far_door;
    held = tanks_along(build, side, [9, 13], 0, 3, 6);
    shatter_row(
        build,
        cycle,
        held[0],
        held[1],
        ["monster_parasite", LAB_FOES.pick(dice, self.danger)],
        270.0,
        0.6,
    );
    px = lx + 11;
    if self.sunken {
        low_floor = build.room(px, 1, -3, self.long - 1, side, 0);
        build.level(beyond, -3);
        stair(build, px + 2, middle - 1, -3, 2, 3, 3);
        keep_box(build, beyond, px - 1, middle - 1, px, middle + 2, 0);
        for port in self.taken {
            if port.floor < 0 {
                build.doorway(low_floor, port);
            }
        }
    }
    out_tank = tanks_along(build, side, [lx + 7], 0, 3, 6);
    shatter_row(
        build, done, out_tank[0], out_tank[1], [LAB_FOES.pick(dice, self.danger, True)], 270.0, 0.4
    );
    beamed(
        build,
        done,
        2,
        2,
        -8,
        LAB_FOES.pick(dice, self.danger),
        float(self.long) - 4.5,
        float(middle) + 0.5,
        -3 if self.sunken else 0,
        180.0,
    );
    build.doorway(hall, self.enter);
    deck_press = build.push(5.5, 1.0, float(self.deck_z) + 1.5, 1);
    for port in self.taken {
        if port.floor == self.deck_z {
            build.doorway(hall, port);
            held_door(build, self, port, deck_press, "The deck's door is worked from its panel");
        } elif port.floor == 0 {
            build.doorway(beyond, port);
        }
    }
    build.start(1.5, float(middle) + 0.5, 0, 0.0);
    build.supply(2.5, float(middle) - 1.5, 0, "ammo_shells", "q2");
    build.touch(1.0, 1.0, 0.0, 3.0, float(side), 6.0) +>:Fires:+> build.objective(
        "Locate the repair facility. Steal the commander's head"
    );
    rounds(
        build, LAB_FOES.pick(dice, self.danger), [[5.5, 6.0], [5.5, float(side) - 2.0]], self.deck_z
    );
    build.foe(12.5, float(middle) + 2.5, 0, LAB_FOES.pick(dice, self.danger), 180.0);
    for index in range(dice.between(1, 2)) {
        build.foe(
            float(self.long) - 3.5,
            3.5 + float(index) * 5.0,
            0,
            LAB_FOES.pick(dice, self.danger),
            180.0,
        );
    }
    sparking(build, float(self.long) - 1.2, float(side) - 2.5, 3.0, 2, 4.5);
    sparking(build, float(lx) - 0.2, 2.5, 4.0, 2, 6.0);
    build.supply(float(lx) + 8.5, 2.5, 0, Q2_HEALTH, "q2");
    build.supply(4.5, float(side) - 2.0, self.deck_z, "ammo_bullets", "q2");
}

impl SpecimenRow.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Specimen row";
    self.source = LAB;
    self.district = level_district(LAB);
    self.long = dice.between(28, 31);
    self.side = dice.between(14, 16);
    self.wide = self.side + 5;
    self.gal = dice.between(6, 7);
    self.tall = self.gal + 9;
    self.far_stair = dice.chance(0.5);
    self.ledge = dice.chance(0.5);
    self.walk_x = dice.between(12, self.long - 12);
    self.from_far = dice.chance(0.5);
    self.low = -9;
    self.high = self.tall + 1;
    g0 = 3 if self.far_stair else 4 + self.gal;
    g1 = self.long - 1 - self.gal if self.far_stair else self.long - 1;
    self.enter = Port(face=2, along=float(self.side // 2 + 2), floor=0);
    self.leaves = [
        Port(face=0, along=float(self.side // 2 + 2), floor=0),
        Port(face=3, along=float((g0 + g1) // 2), floor=self.gal),
    ];
    if self.ledge {
        self.leaves.append(Port(face=1, along=float(self.walk_x + 2), floor=self.gal));
    }
    visitor.place(self);
}

impl SpecimenRow.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    side = self.side;
    hall = build.room(1, 1, 0, self.long - 1, side, self.tall, variant=dice.below(3));
    build.level(hall, self.gal);
    g0 = 3 if self.far_stair else 4 + self.gal;
    g1 = self.long - 1 - self.gal if self.far_stair else self.long - 1;
    deck(build, g0, 1, g1, 5, self.gal);
    if self.far_stair {
        stair(build, self.long - 2, 1, 0, 2, self.gal, 3);
        keep_box(build, hall, g1 - 1, 1, g1, 4, self.gal);
    } else {
        stair(build, 4, 1, 0, 0, self.gal, 3);
        keep_box(build, hall, g0, 1, g0 + 1, 4, self.gal);
    }
    wx = self.walk_x;
    if self.ledge {
        deck(build, 5, side - 3, self.long - 5, side, self.gal);
        deck(build, wx, 5, wx + 4, side - 3, self.gal);
        keep_box(build, hall, wx, 4, wx + 4, 5, self.gal);
        keep_box(build, hall, wx, side - 3, wx + 4, side - 2, self.gal);
        build.widen(hall, wx, side, self.gal, wx + 4, self.wide - 2, self.gal + 8);
    }
    xs: list[int] = [];
    for at in range(6, self.long - 4, 4) {
        if not self.ledge or at + 3 < wx - 1 or at > wx + 5 {
            xs.append(at);
        }
    }
    if self.from_far {
        xs.reverse();
    }
    held = tanks_along(build, side, xs, 0, 3, 6);
    start_x = float(self.long - 6) if self.from_far else 2.0;
    burst = build.touch(start_x, 6.0, 0.0, start_x + 3.0, float(side), 8.0);
    destroyed = build.tally(len(xs), "Specimens destroyed");
    shatter_row(
        build,
        burst,
        held[0],
        held[1],
        ["monster_parasite", "monster_parasite", LAB_FOES.pick(dice, self.danger, True)],
        270.0,
        0.6,
        destroyed,
    );
    for jar_y in [side - 7, side - 10] {
        burst +>:Fires:+> build.breakable(
            float(self.long // 2 - 3),
            float(jar_y),
            0.0,
            float(self.long // 2 - 2),
            float(jar_y + 1),
            2.0,
            10,
        );
    }
    beamed(
        build,
        burst,
        2,
        2,
        -8,
        LAB_FOES.pick(dice, self.danger),
        float(self.long // 2) + 0.5,
        7.5,
        0,
        90.0,
    );
    lx0 = 4 if self.far_stair else self.long - 5;
    build.solid(lx0, 1, 0, lx0 + 4, 5, self.gal - 1);
    locker = build.room(lx0 + 1, 1, 0, lx0 + 3, 4, 5);
    build.widen(locker, lx0 + 1, 4, 0, lx0 + 3, 5, 5);
    shutter = build.opened(float(lx0 + 1), 4.0, 0.0, float(lx0 + 3), 5.0, 5.0);
    build.push(float(lx0) + 3.5, 5.0, 1.5, 1) +>:Fires:+> shutter;
    destroyed +>:Fires:+> shutter;
    sparking(build, float(self.long) - 1.2, float(side) - 3.5, 4.0, 2, 6.0);
    build.supply(float(lx0) + 2.0, 2.0, 0, Q2_ARMOR, "q2");
    sparking(build, float(lx0) + 0.5, 5.2, 3.0, 1, 5.0);
    build.doorway(hall, self.enter);
    for port in self.taken {
        build.doorway(hall, port);
    }
    top_x = g1 - 2 if self.far_stair else g0;
    up = build.touch(
        float(top_x), 1.0, float(self.gal), float(top_x + 2), 5.0, float(self.gal + 6)
    );
    laser_burst(build, up, float((g0 + g1) // 2) + 0.5, 1.1, float(self.gal) + 1.5, 1, 4.0);
    squad(
        build,
        up,
        [[float((g0 + g1) // 2) + 4.5, 3.0, float(self.gal)]],
        [LAB_FOES.pick(dice, self.danger, True)],
        180.0,
    );
    rail = float(self.gal + 4);
    build.train(
        [2.0, 2.0, 2.0],
        [[6.0, float(side) - 7.0, rail], [float(self.long) - 8.0, float(side) - 7.0, rail]],
        50.0,
        3.0,
    );
    rounds(
        build,
        LAB_FOES.pick(dice, self.danger),
        [[float(g0) + 1.5, 3.0], [float(g1) - 1.5, 3.0]],
        self.gal,
    );
    for index in range(dice.between(1, 2)) {
        build.foe(
            float(self.long // 2 + index * 5) + 0.5,
            float(side) - 5.5,
            0,
            LAB_FOES.pick(dice, self.danger),
            180.0,
        );
    }
    sparking(build, float(self.long) - 1.2, 8.5, 3.0, 2, 3.5);
    build.supply(2.5, float(side) - 2.5, 0, Q2_HEALTH, "q2");
    build.supply(float(g1) - 2.5, 3.0, self.gal, "ammo_cells", "q2");
}

impl ForcefieldHall.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Forcefield hall";
    self.source = LAB;
    self.district = level_district(LAB);
    self.long = dice.between(28, 30);
    self.wide = dice.between(22, 24);
    self.deck_z = 8;
    self.tall = 18;
    self.divide = self.long - 10;
    self.pit = dice.chance(0.6);
    self.by_lift = dice.chance(0.5);
    self.low = -9;
    self.high = self.tall + 1;
    middle = float(self.wide // 2);
    d0 = 4 if self.by_lift else 12;
    self.enter = Port(face=2, along=middle, floor=0);
    self.leaves = [
        Port(face=0, along=middle, floor=0),
        Port(face=1, along=float(self.divide + 5), floor=0),
        Port(face=3, along=float(self.divide + 5), floor=0),
        Port(face=3, along=float((d0 + self.divide) // 2), floor=self.deck_z),
    ];
    visitor.place(self);
}

impl ForcefieldHall.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    middle = self.wide // 2;
    dv = self.divide;
    near = build.room(1, 1, 0, dv, self.wide - 1, self.tall, variant=dice.below(3));
    bay = build.room(dv + 1, 1, 0, self.long - 1, self.wide - 1, self.tall, variant=dice.below(3));
    build.level(near, self.deck_z);
    d0 = 4 if self.by_lift else 12;
    deck(build, d0, 1, dv, 6, self.deck_z);
    if self.by_lift {
        lift(build, 4, 6, 7, 9, 0, self.deck_z);
        keep_box(build, near, 4, 5, 7, 6, self.deck_z);
    } else {
        stair(build, 4, 1, 0, 0, self.deck_z, 3);
        keep_box(build, near, 12, 1, 13, 4, self.deck_z);
    }
    count = build.tally(2, "Forcefields deactivated");
    build.push(float(dv), 3.5, float(self.deck_z) + 1.5, 2) +>:Fires:+> count;
    if self.pit {
        build.room(8, self.wide - 9, -4, 14, self.wide - 3, 0);
        stair(build, 11, self.wide - 9, -4, 2, 4, 2);
        build.push(14.0, float(self.wide) - 5.0, -2.5, 2) +>:Fires:+> count;
    } else {
        build.push(float(dv), float(self.wide) - 3.5, 10.0, 2, True) +>:Fires:+> count;
    }
    build.widen(bay, dv, middle - 2, 0, dv + 1, middle + 2, 8);
    count +>:Fires:+> build.opened(
        float(dv), float(middle - 2), 0.0, float(dv + 1), float(middle + 2), 8.0
    );
    for at in [middle + 4, middle - 5] {
        build.widen(bay, dv, at, 5, dv + 1, at + 3, 9);
        build.breakable(float(dv), float(at), 5.0, float(dv + 1), float(at + 3), 9.0, 15);
    }
    count +>:Fires:+> build.objective("Forcefields down. Find the commander's head");
    for at_y in [middle - 3, middle + 2] {
        count +>:Fires:+> build.breakable(
            float(dv - 1), float(at_y), 0.0, float(dv), float(at_y + 1), 3.0, 20
        );
    }
    build.touch(
        float(dv - 3),
        float(middle - 2),
        0.0,
        float(dv - 1),
        float(middle + 2),
        6.0,
        False,
        "The forcefield is held by two switches",
    );
    sparking(build, float(self.long) - 1.2, float(middle) - 4.0, 3.0, 2, 5.5);
    blast_chain(
        build,
        count,
        [
            [float(dv) - 1.0, float(middle) - 3.0, 4.0],
            [float(dv) - 1.0, float(middle) + 3.0, 4.0],
            [float(dv) + 2.0, float(middle), 7.0],
        ],
        0.3,
    );
    squad(
        build,
        count,
        [
            [float(self.long) - 3.5, 3.5, 0.0],
            [float(self.long) - 3.5, float(self.wide) - 3.5, 0.0],
            [float(dv) + 4.5, float(middle) + 4.5, 0.0],
        ],
        ["monster_parasite", LAB_FOES.pick(dice, self.danger), "monster_parasite"],
        180.0,
    );
    beamed(
        build,
        count,
        2,
        2,
        -8,
        LAB_FOES.pick(dice, self.danger, True),
        4.5,
        float(middle) + 0.5,
        0,
        0.0,
    );
    sy0 = middle + 3;
    build.solid(self.long - 5, sy0, 0, self.long - 1, sy0 + 4, 8);
    store = build.room(self.long - 4, sy0 + 1, 0, self.long - 1, sy0 + 3, 6);
    build.widen(store, self.long - 5, sy0 + 1, 0, self.long - 4, sy0 + 3, 6);
    access = build.push(float(self.long - 5), float(sy0) + 3.5, 1.5, 2);
    access +>:Fires:+> build.opened(
        float(self.long - 5), float(sy0 + 1), 0.0, float(self.long - 4), float(sy0 + 3), 6.0
    );
    access +>:Fires:+> build.objective("Access granted to the research store", False);
    squad(
        build,
        access,
        [[float(self.long) - 2.5, float(sy0) + 2.0, 0.0]],
        ["monster_parasite"],
        180.0,
    );
    build.train(
        [2.0, 2.0, 1.0],
        [[6.0, float(middle + 4), 12.0], [float(dv - 4), float(middle + 4), 12.0]],
        40.0,
        2.0,
    );
    build.doorway(near, self.enter);
    for port in self.taken {
        if port.floor == self.deck_z {
            build.doorway(near, port);
        } else {
            build.doorway(bay, port);
        }
    }
    up = build.touch(
        float(d0), 1.0, float(self.deck_z), float(d0 + 3), 6.0, float(self.deck_z + 6)
    );
    squad(
        build,
        up,
        [[float(dv) - 3.5, 3.5, float(self.deck_z)]],
        [LAB_FOES.pick(dice, self.danger, True)],
        180.0,
    );
    rounds(
        build,
        LAB_FOES.pick(dice, self.danger),
        [[5.5, float(middle) + 1.5], [float(dv) - 2.5, float(middle) + 1.5]],
        0,
    );
    for index in range(dice.between(1, 2)) {
        build.foe(
            float(dv) - 3.5,
            float(middle) + 5.5 - float(index) * 8.0,
            0,
            LAB_FOES.pick(dice, self.danger),
            180.0,
        );
    }
    sparking(build, float(dv) - 0.2, float(middle) + 3.0, 6.0, 2, 3.0);
    sparking(build, float(dv) + 1.2, float(middle) - 3.0, 6.0, 0, 4.0);
    build.supply(2.5, 2.5, 0, Q2_HEALTH, "q2");
    build.supply(float(dv) - 2.5, 3.0, self.deck_z, "ammo_cells", "q2");
    build.supply(float(self.long) - 2.5, float(middle) + 0.5, 0, Q2_ARMOR, "q2");
}

impl MaintenanceBridge.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Maintenance bridge";
    self.source = LAB;
    self.district = level_district(LAB);
    self.near = dice.between(7, 8);
    self.span = dice.between(6, 8);
    self.long = 1 + self.near + self.span + dice.between(9, 10) + 1;
    self.wide = dice.between(16, 18);
    self.depth = dice.between(8, 10);
    self.booth = dice.chance(0.6);
    self.slime = dice.chance(0.35);
    self.tall = 16;
    self.low = -2 * self.depth - 3;
    self.high = self.tall + 1;
    self.enter = Port(face=2, along=float(self.wide - 4), floor=0);
    self.leaves = [
        Port(face=0, along=float(self.wide - 4), floor=0),
        Port(face=1, along=float(self.long - 5), floor=0),
        Port(face=3, along=float(self.long - 5), floor=0),
    ];
    visitor.place(self);
}

impl MaintenanceBridge.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    cut = 1 + self.near;
    far = cut + self.span;
    lane = self.wide - 5;
    room = build.room(1, 1, 0, self.long - 1, self.wide - 1, self.tall, variant=dice.below(3));
    build.room(cut, 1, -self.depth + 3, far, self.wide - 1, 0);
    build.pool(
        cut,
        1,
        -self.depth,
        far,
        self.wide - 1,
        -self.depth + 3,
        3 if self.slime else 2,
        steps=False,
    );
    stair(build, cut, 1, -self.depth, 1, self.depth, 2);
    keep_box(build, room, cut - 1, self.depth - 1, cut, self.depth + 1, 0);
    bridge = build.drawn(float(cut), float(lane), float(far), float(lane + 3), 0, self.depth + 1);
    keep_box(build, room, cut - 1, lane, cut, lane + 3, 0);
    keep_box(build, room, far, lane, far + 1, lane + 3, 0);
    if self.booth {
        build.level(room, 6);
        deck(build, 1, 1, cut - 1, 5, 6);
        stair(build, 3, 10, 0, 3, 6, 3);
        keep_box(build, room, 3, 4, 6, 5, 6);
        press = build.push(1.0, 3.0, 7.5, 0);
    } else {
        press = build.push(float(self.long - 1), 3.5, 6.0, 2, True);
        build.touch(
            float(cut - 3),
            float(lane),
            0.0,
            float(cut - 1),
            float(lane + 3),
            6.0,
            True,
            "Shoot the switch on the far wall",
        );
    }
    press +>:Fires:+> bridge;
    beamed(
        build,
        press,
        2,
        2,
        -8,
        LAB_FOES.pick(dice, self.danger, True),
        float(far) + 4.5,
        float(self.wide // 2) - 1.0,
        0,
        180.0,
    );
    stash(build, 2, 1, 0, 0, "ammo_cells", 5) +>:Fires:+> build.sparks(5.2, 3.0, 2.0, 0);
    late = build.delay(1.2);
    press +>:Fires:+> late;
    late +>:Fires:+> build.breakable(
        float(self.long - 4), 6.0, 0.0, float(self.long - 3), 7.0, 2.0, 15
    );
    sparking(build, float(far) + 0.2, 2.5, -2.0, 0, 4.5);
    press +>:Fires:+> build.objective("Maintenance bridge activated", False);
    squad(
        build,
        press,
        [[float(self.long) - 3.5, 3.5, 0.0], [float(self.long) - 3.5, float(self.wide) - 6.5, 0.0]],
        [LAB_FOES.pick(dice, self.danger), LAB_FOES.pick(dice, self.danger, True)],
        180.0,
    );
    crossing = build.touch(float(cut + 2), float(lane), 0.0, float(far - 2), float(lane + 3), 6.0);
    laser_burst(
        build, crossing, float(cut) + float(self.span) * 0.5, float(self.wide) - 1.1, 1.5, 3, 3.0
    );
    crossing +>:Fires:+> build.sparks(float(far) + 0.5, float(lane) - 0.5, 2.0, 2);
    build.train(
        [2.0, 2.0, 1.0],
        [[float(far) - 2.0, 2.0, -5.0], [float(far) - 2.0, float(lane) - 3.0, -5.0]],
        40.0,
        2.0,
    );
    build.doorway(room, self.enter);
    for port in self.taken {
        build.doorway(room, port);
    }
    for index in range(dice.between(1, 2)) {
        build.foe(
            float(far) + 3.5, 3.5 + float(index) * 4.0, 0, LAB_FOES.pick(dice, self.danger), 180.0
        );
    }
    rounds(
        build,
        LAB_FOES.pick(dice, self.danger),
        [
            [float(far) + 2.5, float(self.wide) - 3.0],
            [float(self.long) - 3.0, float(self.wide) - 3.0],
            [float(self.long) - 3.0, 3.0],
        ],
        0,
    );
    build.foe(float(cut) + 1.0, 3.5, -self.depth, "monster_parasite", 90.0);
    sparking(build, float(cut) - 0.2, float(lane) - 2.0, -3.0, 0, 3.5);
    build.supply(2.5, 2.5, 0, Q2_HEALTH, "q2");
    build.supply(float(self.long) - 2.5, float(self.wide // 2), 0, "ammo_grenades", "q2");
}

impl LabStack.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Lab stack";
    self.source = LAB;
    self.district = level_district(LAB);
    self.long = dice.between(22, 24);
    self.wide = dice.between(18, 20);
    self.mid = 9;
    self.top = 18;
    self.tall = 27;
    self.atrium = dice.chance(0.5);
    self.low = -9;
    self.high = self.tall + 1;
    middle = self.wide // 2;
    self.enter = Port(face=2, along=float(middle), floor=0);
    self.leaves = [
        Port(face=0, along=float(middle - 3), floor=0),
        Port(face=1, along=5.0, floor=0),
        Port(face=0, along=float(middle + 3), floor=self.mid),
        Port(face=3, along=5.0, floor=self.top),
    ];
    visitor.place(self);
}

impl LabStack.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    middle = self.wide // 2;
    m = self.mid;
    t = self.top;
    room = build.room(1, 1, 0, self.long - 1, self.wide - 1, self.tall, variant=dice.below(3));
    build.level(room, m);
    build.level(room, t);
    deck(build, 10, 1, self.long - 5, self.wide - 1, m);
    deck(build, self.long - 5, 4, self.long - 1, self.wide - 1, m);
    deck(build, self.long - 2, 1, self.long - 1, 4, m);
    lift(build, self.long - 5, 1, self.long - 2, 4, 0, m);
    keep_box(build, room, self.long - 6, 1, self.long - 5, 4, m);
    keep_box(build, room, self.long - 5, 4, self.long - 2, 5, m);
    stair(build, 1, 1, 0, 0, m, 3);
    keep_box(build, room, 10, 1, 11, 4, m);
    stair(build, self.long - 2, self.wide - 4, m, 2, t - m, 3);
    t1 = self.long - 10;
    if self.atrium {
        deck(build, 1, 1, t1, 5, t);
        deck(build, 1, self.wide - 5, t1, self.wide - 1, t);
        deck(build, 3, 5, 6, self.wide - 5, t);
        build.train(
            [3.0, 3.0, 1.0],
            [[9.0, 6.0, float(t - 1)], [9.0, float(self.wide - 9), float(t - 1)]],
            50.0,
            2.0,
        );
    } else {
        deck(build, 1, 1, t1, self.wide - 1, t);
    }
    keep_box(build, room, t1 - 1, self.wide - 4, t1, self.wide - 1, t);
    build.doorway(room, self.enter);
    for port in self.taken {
        build.doorway(room, port);
    }
    second = build.touch(10.0, 1.0, float(m), 12.0, 4.0, float(m + 6));
    squad(
        build,
        second,
        [
            [float(self.long) - 4.5, float(middle) + 2.5, float(m)],
            [14.5, float(self.wide) - 3.5, float(m)],
        ],
        [LAB_FOES.pick(dice, self.danger), "monster_parasite"],
        180.0,
    );
    third = build.touch(
        float(t1 - 2), float(self.wide - 4), float(t), float(t1), float(self.wide - 1), float(t + 6)
    );
    squad(
        build,
        third,
        [[3.5, 3.0, float(t)], [3.5, float(self.wide) - 3.0, float(t)]],
        [LAB_FOES.pick(dice, self.danger, True), "monster_chick"],
        0.0,
    );
    laser_burst(build, second, 13.5, float(self.wide) - 1.1, float(m) + 1.5, 3, 3.5);
    beamed(
        build,
        third,
        2,
        2,
        -8,
        LAB_FOES.pick(dice, self.danger),
        float(self.long) - 8.5,
        float(middle) + 3.5,
        m,
        180.0,
    );
    steps = build.rising_steps(2, middle + 2, 0, 0, m - 1, 3);
    keep_box(build, room, 10, middle + 2, 11, middle + 5, m);
    build.push(1.0, float(middle) + 6.5, 1.5, 0) +>:Fires:+> steps;
    build.touch(
        1.0,
        float(middle - 2),
        0.0,
        3.0,
        float(middle + 2),
        6.0,
        True,
        "Research levels two and three above",
    );
    broken = stash(build, self.long - 6, self.wide - 6, 0, 2, Q2_ARMOR, m - 1);
    broken +>:Fires:+> build.sparks(float(self.long) - 6.2, float(self.wide) - 4.0, 3.0, 2);
    rounds(
        build,
        LAB_FOES.pick(dice, self.danger),
        [[12.5, float(middle) - 1.5], [float(self.long) - 7.5, float(middle) - 1.5]],
        m,
    );
    for index in range(dice.between(1, 2)) {
        build.foe(
            6.5 + float(index) * 5.0, float(middle) + 3.5, 0, LAB_FOES.pick(dice, self.danger), 0.0
        );
    }
    sparking(build, 1.2, float(middle) + 3.0, float(t) + 2.0, 0, 4.0);
    sparking(build, float(self.long) - 1.2, float(middle), 3.0, 2, 5.0);
    build.supply(2.5, float(self.wide) - 2.5, 0, Q2_HEALTH, "q2");
    build.supply(float(self.long) - 3.5, float(self.wide) - 6.5, m, "ammo_shells", "q2");
    build.supply(5.5, 3.0, t, Q2_HEALTH, "q2");
}

impl OperatingTheatre.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Operating theatre (" + ("gold" if self.key == "key_gold" else "silver") + ")";
    self.source = LAB;
    self.district = level_district(LAB);
    self.long = dice.between(23, 25);
    self.hall_wide = dice.between(16, 18);
    self.wide = self.hall_wide + 4;
    self.gal = 6;
    self.by_lift = dice.chance(0.5);
    self.tall = 14;
    self.low = -9;
    self.high = self.tall + 1;
    self.enter = Port(face=2, along=float(self.hall_wide // 2), floor=0);
    self.leaves = [];
    visitor.place(self);
}

impl OperatingTheatre.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    side = self.hall_wide - 1;
    cy = side // 2;
    room = build.room(1, 1, 0, self.long - 1, side, self.tall, variant=dice.below(3));
    build.level(room, self.gal);
    build.doorway(room, self.enter);
    theatre = build.room(7, 3, -3, self.long - 4, side - 3, 0);
    build.level(theatre, -3);
    stair(build, 9, cy - 1, -3, 2, 3, 3);
    keep_box(build, room, 6, cy - 1, 7, cy + 2, 0);
    tx = (7 + self.long - 4) // 2 + 1;
    build.solid(tx - 2, cy - 1, -3, tx + 2, cy + 1, -2);
    taken = key_taken(build, self.key, float(tx), float(cy), -2);
    deck(build, 7, 1, self.long - 1, 4, self.gal);
    if self.by_lift {
        lift(build, 3, 1, 6, 4, 0, self.gal);
        keep_box(build, room, 7, 1, 8, 4, self.gal);
    } else {
        stair(build, 1, 1, 0, 0, self.gal, 3);
        keep_box(build, room, 7, 1, 8, 4, self.gal);
    }
    closets(
        build,
        taken,
        side,
        0,
        [3, self.long - 7],
        [LAB_FOES.pick(dice, self.danger, True), LAB_FOES.pick(dice, self.danger)],
    );
    held = tanks_along(build, side, [8, 12], 0, 3, 6);
    shatter_row(build, taken, held[0], held[1], ["monster_parasite", "monster_chick"], 270.0, 0.5);
    squad(
        build,
        taken,
        [[float(self.long) - 4.5, 2.5, float(self.gal)], [10.5, 2.5, float(self.gal)]],
        ["monster_medic", LAB_FOES.pick(dice, self.danger)],
        270.0,
    );
    taken +>:Fires:+> build.explosion(float(tx), float(cy) + 3.0, 1.0);
    beamed(
        build,
        taken,
        2,
        2,
        -8,
        LAB_FOES.pick(dice, self.danger, True),
        float(tx) - 3.5,
        float(cy) + 0.5,
        -3,
        0.0,
    );
    build.train(
        [2.0, 2.0, 1.0],
        [[float(tx - 3), float(cy - 1), 7.0], [float(tx + 1), float(cy - 1), 7.0]],
        30.0,
        1.0,
    );
    steps = build.rising_steps(self.long - 7, cy - 1, -3, 0, 3, 3);
    keep_box(build, room, self.long - 4, cy - 1, self.long - 3, cy + 2, 0);
    build.push(float(self.long - 1), 2.5, float(self.gal) + 1.5, 2) +>:Fires:+> steps;
    build.touch(
        1.0, 5.0, 0.0, 3.0, float(side - 1), 6.0, True, "The commander lies on the table below"
    );
    sparking(build, 1.2, float(side) - 2.5, 3.0, 0, 4.0);
    build.foe(
        float(self.long) - 3.5, float(side) - 3.5, 0, LAB_FOES.pick(dice, self.danger), 180.0
    );
    rounds(
        build,
        LAB_FOES.pick(dice, self.danger),
        [[9.5, 2.5], [float(self.long) - 3.5, 2.5]],
        self.gal,
    );
    sparking(build, float(self.long) - 1.2, float(cy) + 0.5, 2.0, 2, 3.0);
    sparking(build, float(tx) + 2.2, float(cy), -2.0, 0, 5.0);
    build.supply(2.5, float(side) - 2.5, 0, Q2_HEALTH, "q2");
}

impl LabExit.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Lab exit" + (" (" + self.key[4:] + " door)" if self.key else "");
    self.source = LAB;
    self.district = level_district(LAB);
    self.long = dice.between(30, 32);
    self.wide = dice.between(16, 18);
    self.well = dice.chance(0.45);
    self.drop = dice.between(7, 9);
    self.tall = 16;
    self.low = -2 * self.drop - 1 if self.well else -1;
    self.high = self.tall + 1;
    self.enter = Port(face=2, along=float(self.wide // 2), floor=0);
    self.leaves = [];
    visitor.place(self);
}

impl LabExit.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    middle = self.wide // 2;
    wall = 8;
    inner = gate_into(build, dice, self.enter, self.long, self.wide, wall, 0, self.tall, self.key);
    build.touch(1.0, 1.0, 0.0, 4.0, float(self.wide - 1), 8.0) +>:Fires:+> build.objective(
        "Return to the hangar"
    );
    sx = 17;
    build.solid(sx, 1, 0, sx + 1, self.wide - 1, self.tall);
    build.widen(inner, sx, middle - 2, 0, sx + 1, middle + 2, 8);
    opened = build.opened(float(sx), float(middle - 2), 0.0, float(sx + 1), float(middle + 2), 8.0);
    granted = build.push(float(sx), float(middle) + 3.5, 1.5, 2);
    granted +>:Fires:+> opened;
    granted +>:Fires:+> build.objective("Access granted to the hangar lifts", False);
    build.solid(9, self.wide - 4, 0, 17, self.wide - 1, self.tall);
    held = tanks_along(build, self.wide - 4, [10, 13], 0, 2, 6);
    near = build.touch(12.0, 1.0, 0.0, 15.0, float(self.wide - 4), 8.0);
    shatter_row(
        build,
        near,
        held[0],
        held[1],
        ["monster_parasite", LAB_FOES.pick(dice, self.danger)],
        270.0,
        0.5,
    );
    ex = self.long - 6;
    if self.well {
        build.room(ex - 2, middle - 3, -self.drop, self.long - 1, middle + 3, 0);
        build.way_out(float(self.long) - 4.0, float(middle), -self.drop);
        sunk = build.sinking(
            float(ex - 2), float(middle - 3), float(self.long - 1), float(middle + 3), 0, self.drop
        );
        build.push(float(self.long - 1), float(middle) + 2.0, 2.5, 2) +>:Fires:+> sunk;
        build.touch(
            float(ex - 4),
            float(middle - 3),
            0.0,
            float(ex - 2),
            float(middle + 3),
            6.0,
            True,
            "The lift down is worked from its far wall",
        );
    } else {
        build.solid(ex, 2, 0, self.long - 1, self.wide - 2, 4);
        steps = build.rising_steps(ex - 4, middle - 1, 0, 0, 4, 3);
        build.push(float(ex), float(middle) + 3.5, 1.5, 2) +>:Fires:+> steps;
        build.way_out(float(ex) + 3.0, float(middle), 4);
    }
    for index in range(dice.between(2, 3)) {
        build.foe(
            float(wall) - 3.5,
            2.5 + float(index) * 4.0,
            0,
            LAB_FOES.pick(dice, self.danger, index == 0),
            180.0,
        );
    }
    build.foe(float(ex) - 5.5, 3.5, 0, LAB_FOES.pick(dice, self.danger, True), 180.0);
    build.foe(float(ex) - 5.5, float(self.wide) - 3.5, 0, LAB_FOES.pick(dice, self.danger), 180.0);
    sparking(build, float(sx) + 1.2, 2.5, 4.0, 0, 3.0);
    sparking(build, float(self.long) - 1.2, 2.5, 5.0, 2, 5.0);
    build.supply(2.5, 2.5, 0, Q2_HEALTH, "q2");
    build.supply(float(sx) + 3.0, float(middle) + 0.5, 0, "ammo_cells", "q2");
}

impl make_lab(name: str, key: str) -> Prefab {
    if name == "decon" {
        return Decontamination();
    }
    if name == "specimens" {
        return SpecimenRow();
    }
    if name == "bridge" {
        return MaintenanceBridge();
    }
    if name == "stack" {
        return LabStack();
    }
    if name == "forcefield" {
        return ForcefieldHall();
    }
    if name == "theatre" {
        return OperatingTheatre(key=key or "key_silver");
    }
    return LabExit(key=key);
}
