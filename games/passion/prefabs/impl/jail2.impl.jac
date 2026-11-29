impl Reception.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Reception";
    self.source = JAIL2;
    self.district = level_district(JAIL2);
    self.long = dice.between(26, 29);
    self.wide = dice.between(20, 23);
    self.post = dice.between(3, 4);
    self.climb = dice.chance(0.65);
    self.checkpoint = dice.chance(0.6);
    self.tall = self.gallery + 13;
    self.low = -1;
    self.high = self.tall + 1;
    middle = float(self.wide // 2);
    self.enter = Port(face=2, along=middle, floor=0);
    self.leaves = [
        Port(face=0, along=middle, floor=0),
        Port(face=1, along=float(self.long - 4), floor=0),
        Port(face=3, along=float(self.long - 4), floor=0),
    ];
    if self.climb {
        self.leaves.append(Port(face=0, along=float(self.wide - 3), floor=self.gallery));
    }
    visitor.place(self);
}

impl Reception.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    cx = self.long // 2 - 2;
    cy = self.wide // 2;
    hall = build.room(1, 1, 0, self.long - 1, self.wide - 1, self.tall, variant=dice.below(3));
    build.level(hall, self.post);
    build.level(hall, self.gallery);
    build.solid(cx - 3, cy - 3, 0, cx + 3, cy + 3, self.post);
    stair(build, cx - 3 - self.post, cy - 1, 0, 0, self.post, 3);
    keep_row(build, hall, cx - 3, cy - 1, self.post, 0, 3);
    for corner in [[cx - 3, cy - 3], [cx + 2, cy - 3], [cx - 3, cy + 2], [cx + 2, cy + 2]] {
        build.solid(corner[0], corner[1], self.post, corner[0] + 1, corner[1] + 1, self.post + 6);
    }
    build.solid(cx + 1, cy - 1, self.post, cx + 2, cy + 2, self.post + 2);
    gy = self.wide - 5;
    if self.climb {
        build.solid(
            2 + self.gallery, gy, self.gallery - 1, self.long - 1, self.wide - 1, self.gallery
        );
        stair(build, 2, self.wide - 4, 0, 0, self.gallery, 3);
    } else {
        build.solid(8, gy, self.gallery - 1, self.long - 1, self.wide - 1, self.gallery);
    }
    build.doorway(hall, self.enter);
    for port in self.taken {
        build.doorway(hall, port);
    }
    if self.checkpoint {
        beams = laser_grid(build, [float(self.long - 7) + 0.5], 1.2, 0, [1.0, 2.5, 4.0]);
        press = build.push(float(cx + 1), float(cy) + 0.5, float(self.post) + 0.6, 2);
        for beam in beams {
            press +>:Fires:+> beam;
        }
        press +>:Fires:+> build.objective("Checkpoint open. Find the keycards to the cell blocks");
        guards(
            build,
            press,
            [[float(self.long) - 3.5, 3.5], [float(self.long) - 3.5, float(cy) + 3.5]],
            0,
            JAIL2_FOES.squad(dice, self.danger, 2, True),
            180.0,
        );
        build.touch(
            float(self.long - 10),
            1.0,
            0.0,
            float(self.long - 9),
            float(gy),
            6.0,
            True,
            "The checkpoint's lasers are worked from the guard post",
        );
    }
    auto_shutters(build, dice, self, self.taken, 0.5);
    build.start(2.5, float(cy) + 0.5, 0, 0.0);
    build.supply(2.5, float(cy) - 1.5, 0, "ammo_shells", "q2");
    build.touch(1.0, 1.0, 0.0, 4.0, float(self.wide - 1), 8.0) +>:Fires:+> build.objective(
        "Find the keycards to the cell blocks"
    );
    leaving = build.touch(5.0, 1.0, 0.0, 7.0, float(gy), 8.0);
    guards(
        build,
        leaving,
        [
            [float(self.long) - 4.5, float(self.wide) - 3.0],
            [float(self.long) - 10.5, float(self.wide) - 3.0],
        ],
        self.gallery,
        JAIL2_FOES.squad(dice, self.danger, 2),
        270.0,
    );
    for index in range(dice.between(1, 2)) {
        build.foe(
            float(cx + 6) + 0.5,
            3.5 + float(index) * 5.0,
            0,
            JAIL2_FOES.pick(dice, self.danger),
            180.0,
        );
    }
    build.foe(
        float(cx) - 0.5, float(cy) + 0.5, self.post, JAIL2_FOES.pick(dice, self.danger, True), 180.0
    );
    build.foe(
        float(cx - 5) + 0.5,
        float(cy - 5) + 0.5,
        0,
        "monster_infantry",
        0.0,
        patrol=[
            [float(cx - 5) + 0.5, float(cy - 5) + 0.5],
            [float(cx + 5) + 0.5, float(cy - 5) + 0.5],
            [float(cx + 5) + 0.5, float(cy + 4) + 0.5],
            [float(cx - 5) + 0.5, float(cy + 4) + 0.5],
        ],
    );
    build.supply(float(self.long) - 2.5, 2.5, 0, Q2_HEALTH, "q2");
    sparking(build, float(cx) + 2.2, float(cy) + 0.5, float(self.post) + 1.0, 0, 5.0);
}

impl CellTiers.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Cell tiers";
    self.source = JAIL2;
    self.district = level_district(JAIL2);
    self.long = dice.between(28, 31);
    self.wide = dice.between(20, 22);
    self.at_far = dice.chance(0.6);
    self.bridge = dice.chance(0.55);
    self.tall = self.tier + 9;
    self.low = -1;
    self.high = self.tall + 1;
    middle = float(self.wide // 2);
    self.enter = Port(face=2, along=middle, floor=0);
    self.leaves = [
        Port(face=0, along=middle, floor=0),
        Port(face=1, along=float(self.long - 3), floor=self.tier),
        Port(face=3, along=float(self.long - 3), floor=self.tier),
    ];
    visitor.place(self);
}

impl CellTiers.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    middle = self.wide // 2;
    t = self.tier;
    atrium = build.room(1, 1, 0, self.long - 1, self.wide - 1, self.tall, variant=dice.below(3));
    build.level(atrium, t);
    build.solid(1, 1, t - 1, self.long - 1, 7, t);
    build.solid(1, self.wide - 7, t - 1, self.long - 1, self.wide - 1, t);
    cells: list[int] = [];
    for x in range(4, self.long - 6, 4) {
        build.solid(x, 1, 0, x + 1, 5, t - 1);
        build.solid(x, self.wide - 5, 0, x + 1, self.wide - 1, t - 1);
        build.solid(x, 1, t, x + 1, 3, t + 5);
        build.solid(x, self.wide - 3, t, x + 1, self.wide - 1, t + 5);
        cells.append(x);
    }
    if self.at_far {
        build.solid(self.long - 4, 7, t - 1, self.long - 1, self.wide - 7, t);
        stair(build, self.long - 4 - t, 7, 0, 0, t, 3);
        top = [float(self.long - 7), 7.0];
    } else {
        stair(build, 6, self.wide - 10, 0, 0, t, 3);
        keep_row(build, atrium, 4 + t, self.wide - 7, t, 1, 3);
        top = [float(4 + t), float(self.wide) - 4.0];
    }
    mid = self.long // 2 - 1;
    if self.bridge {
        build.solid(mid, 7, t - 1, mid + 3, self.wide - 7, t);
        keep_row(build, atrium, mid, 6, t, 1, 3);
        keep_row(build, atrium, mid, self.wide - 7, t, 1, 3);
    }
    for x in cells {
        build.solid(x - 3, 1, 0, x, 5, 1);
        build.solid(x - 3, self.wide - 5, 0, x, self.wide - 1, 1);
    }
    wx = self.long - 6 - t;
    partition(build, atrium, wx, 5, wx + 1, self.wide - 5, 0, t - 1, [[middle - 2, middle + 2]]);
    barred = [cells[index] for index in dice.order(len(cells))][:min(3, len(cells) - 1)]
        if len(cells) > 1
        else [];
    for (index, x) in enumerate(barred) {
        north = index % 2 == 1;
        y_bar = self.wide - 5 if north else 4;
        cell_bars = bars(build, float(x - 3), float(y_bar), 0.0, float(x), float(y_bar + 1), 5.0);
        press = build.push(
            float(x) + 0.5, float(self.wide - 5) if north else 5.0, 1.0, 3 if north else 1
        );
        press +>:Fires:+> cell_bars;
        inside_y = float(self.wide) - 3.0 if north else 2.5;
        if index == 0 {
            build.supply(float(x) - 1.5, inside_y, 1, Q2_ARMOR, "q2");
            build.secret(
                float(x - 3),
                float(self.wide - 4) if north else 1.0,
                0.0,
                float(x),
                float(self.wide - 1) if north else 4.0,
                3.0,
            );
        } else {
            build.foe(
                float(x) - 1.5,
                inside_y,
                1,
                JAIL2_FOES.pick(dice, self.danger),
                270.0 if north else 90.0,
            );
        }
    }
    build.doorway(atrium, self.enter);
    for port in self.taken {
        build.doorway(atrium, port);
    }
    auto_shutters(build, dice, self, self.taken, 0.5);
    reached = build.touch(top[0], top[1] - 3.0, float(t), top[0] + 3.0, top[1], float(t + 6));
    for (index, x) in enumerate(cells[1::2]) {
        door = build.opened(float(x - 3), 3.0, float(t), float(x), 4.0, float(t + 5));
        reached +>:Fires:+> door;
        build.foe(float(x) - 1.5, 1.5, t, JAIL2_FOES.pick(dice, self.danger, index == 0), 90.0);
    }
    guards(
        build,
        reached,
        [[float(mid) + 1.5, float(self.wide) - 4.5], [float(mid) + 6.5, float(self.wide) - 4.5]],
        t,
        JAIL2_FOES.squad(dice, self.danger, 2),
        270.0,
    );
    build.foe(3.5, 7.5, 0, "monster_infantry", 0.0, patrol=[[3.5, 7.5], [float(wx) - 1.5, 7.5]]);
    for index in range(dice.between(2, 3)) {
        build.foe(
            float(8 + index * 6) + 0.5,
            float(middle) + (2.5 if index % 2 == 0 else -2.5),
            0,
            JAIL2_FOES.pick(dice, self.danger, index == 0),
            180.0,
        );
    }
    build.supply(float(self.long) - 2.5, float(middle) + 0.5, 0, Q2_HEALTH, "q2");
    sparking(build, 1.2, float(middle) + 3.5, 5.0, 0, 6.0);
}

impl DrainHall.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Drain hall";
    self.source = JAIL2;
    self.district = level_district(JAIL2);
    self.long = dice.between(28, 30);
    self.wide = dice.between(24, 26);
    self.deep = dice.between(5, 7);
    self.rising = dice.chance(0.6);
    self.grate = dice.chance(0.6);
    self.tall = self.gallery + 16;
    self.low = -self.deep - 1;
    self.high = self.tall + 1;
    middle = float(self.wide // 2);
    self.enter = Port(face=2, along=middle - 2.0, floor=0);
    self.leaves = [
        Port(face=1, along=float(self.long // 2), floor=self.gallery),
        Port(face=0, along=middle - 2.0, floor=0),
        Port(face=3, along=float(self.long // 2), floor=0),
        Port(face=0, along=float(self.wide - 3), floor=self.gallery),
    ];
    visitor.place(self);
}

impl DrainHall.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    cx = self.long // 2;
    hall = build.room(1, 1, 0, self.long - 1, self.wide - 1, self.tall, variant=dice.below(3));
    build.level(hall, self.gallery);
    py1 = self.wide - 9;
    build.pool(6, 6, -self.deep, self.long - 6, py1, 0, 2, False, True, True);
    stair(build, self.long - 6 - self.deep, 6, -self.deep, 0, self.deep, 2);
    stair(build, self.long - 6 - self.deep, py1 - 2, -self.deep, 0, self.deep, 2);
    build.solid(cx - 1, 6, -1, cx + 2, py1, 0);
    build.room(self.long - 6, 10, -self.deep, self.long - 3, 13, -self.deep + 3);
    for z in range(-self.deep, -self.deep + 3) {
        for y in range(10, 13) {
            for x in range(self.long - 6, self.long - 3) {
                build.liquid(x, y, z, 2);
            }
        }
    }
    if self.grate {
        build.breakable(
            float(self.long - 6),
            10.0,
            float(-self.deep),
            float(self.long - 5),
            13.0,
            float(-self.deep + 3),
            15,
        );
    }
    build.secret(
        float(self.long - 5),
        10.0,
        float(-self.deep),
        float(self.long - 3),
        13.0,
        float(-self.deep + 2),
    );
    build.supply(float(self.long) - 3.5, 11.5, -self.deep, "ammo_rockets", "q2");
    gy = self.wide - 5;
    build.solid(1, gy, self.gallery - 1, self.long - 1, self.wide - 1, self.gallery);
    if self.rising {
        build.solid(1, gy, self.gallery - 1, 2 + self.gallery, self.wide - 1, self.gallery);
        steps = build.rising_steps(2, gy - 3, 0, 0, self.gallery, 3);
        build.push(
            float(self.long) - 8.5, float(self.wide - 1), float(self.gallery) + 3.0, 3, True
        ) +>:Fires:+> steps;
        build.touch(
            2.0,
            float(gy - 4),
            0.0,
            6.0,
            float(gy - 3),
            6.0,
            True,
            "Shoot the switch to raise the stair",
        );
        keep_row(build, hall, 2, gy, self.gallery, 1, self.gallery);
    } else {
        post_button(build, 6, gy - 3, 0, 0) +>:Fires:+> called_lift(
            build, 2, gy - 3, 5, gy, 0, self.gallery
        );
        keep_row(build, hall, 1, gy, self.gallery, 1, 5);
    }
    build.doorway(hall, self.enter);
    for port in self.taken {
        build.doorway(hall, port);
    }
    auto_shutters(build, dice, self, self.taken, 0.6);
    over = build.touch(float(cx - 1), 6.0, 0.0, float(cx + 2), float(py1), 6.0);
    guards(
        build,
        over,
        [
            [float(cx) + 4.5, float(self.wide) - 3.0],
            [float(self.long) - 4.5, float(self.wide) - 3.0],
        ],
        self.gallery,
        JAIL2_FOES.squad(dice, self.danger, 2, True),
        270.0,
    );
    for index in range(dice.between(2, 3)) {
        build.foe(
            3.5 + float(index) * 6.0, 3.0, 0, JAIL2_FOES.pick(dice, self.danger, index == 0), 0.0
        );
    }
    build.foe(
        float(self.long) - 3.5,
        3.5,
        0,
        "monster_parasite",
        90.0,
        patrol=[[float(self.long) - 3.5, 3.5], [float(self.long) - 3.5, float(py1) + 1.5]],
    );
    build.foe(
        8.5,
        float(self.wide) - 3.0,
        self.gallery,
        "monster_infantry",
        0.0,
        patrol=[[8.5, float(self.wide) - 3.0], [float(self.long) - 6.5, float(self.wide) - 3.0]],
    );
    build.supply(float(cx) + 0.5, float(self.wide) - 3.0, self.gallery, Q2_ARMOR, "q2");
    build.supply(2.5, 2.5, 0, Q2_HEALTH, "q2");
    sparking(build, float(cx) + 0.5, 1.2, 4.0, 1, 4.0);
}

impl LaserControl.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Laser control";
    self.source = JAIL2;
    self.district = level_district(JAIL2);
    self.long = dice.between(30, 33);
    self.wide = dice.between(16, 18);
    self.balcony = dice.between(10, 12);
    self.fences = dice.between(1, 2);
    self.called = dice.chance(0.5);
    self.tall = self.balcony + 12;
    self.low = -1;
    self.high = self.tall + 1;
    middle = float(self.wide // 2);
    self.enter = Port(face=2, along=middle, floor=0);
    self.leaves = [
        Port(face=0, along=middle, floor=0),
        Port(face=1, along=6.0, floor=self.balcony),
        Port(face=3, along=float(self.long - 5), floor=0),
    ];
    visitor.place(self);
}

impl LaserControl.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    middle = self.wide // 2;
    hall = build.room(1, 1, 0, self.long - 1, self.wide - 1, self.tall, variant=dice.below(3));
    build.level(hall, self.balcony);
    bx = 12;
    build.solid(1, 1, self.balcony - 1, bx, self.wide - 1, self.balcony);
    if self.called {
        post_button(build, bx + 3, 5, 0, 1) +>:Fires:+> called_lift(
            build, bx, 1, bx + 3, 5, 0, self.balcony
        );
    } else {
        build.push(float(bx) + 1.5, 1.0, 1.0, 1) +>:Fires:+> called_lift(
            build, bx, 2, bx + 3, 5, 0, self.balcony
        );
    }
    keep_row(build, hall, bx - 1, 1, self.balcony, 0, 6);
    build.solid(1, 3, self.balcony, 2, self.wide - 3, self.balcony + 2);
    xs: list[float] = [];
    for fence in range(self.fences) {
        at = bx + 6 + fence * 4;
        partition(build, hall, at, 1, at + 1, self.wide - 1, 0, 10, [[middle - 2, middle + 2]]);
        xs.append(float(at) + 0.5);
    }
    beams = laser_grid(build, xs, float(middle - 2) + 0.2, 0, [1.5, 3.0, 4.5]);
    for x in xs {
        build.touch(
            x - 2.5, 1.0, 0.0, x - 1.5, float(self.wide - 1), 6.0, True, "Find the laser control"
        );
    }
    press = build.push(2.0, float(middle) + 0.5, float(self.balcony) + 1.0, 0);
    for beam in beams {
        press +>:Fires:+> beam;
    }
    press +>:Fires:+> build.objective("Lasers down. Return to the security complex");
    guards(
        build,
        press,
        [
            [float(self.long) - 4.5, float(middle) - 2.5],
            [float(self.long) - 4.5, float(middle) + 2.5],
        ],
        0,
        JAIL2_FOES.squad(dice, self.danger, 2, True),
        180.0,
    );
    build.doorway(hall, self.enter);
    for port in self.taken {
        build.doorway(hall, port);
    }
    auto_shutters(build, dice, self, self.taken, 0.5);
    riding = build.touch(
        float(bx), 1.0, float(self.balcony), float(bx + 3), 5.0, float(self.balcony + 6)
    );
    guards(
        build,
        riding,
        [[5.5, float(self.wide) - 3.5]],
        self.balcony,
        JAIL2_FOES.squad(dice, self.danger, 1),
        0.0,
    );
    build.foe(float(bx) + 2.5, float(middle) + 3.5, 0, JAIL2_FOES.pick(dice, self.danger), 0.0);
    build.foe(
        float(self.long) - 6.5,
        3.5,
        0,
        "monster_infantry",
        90.0,
        patrol=[[float(self.long) - 6.5, 3.5], [float(self.long) - 6.5, float(self.wide) - 3.5]],
    );
    build.supply(4.5, float(self.wide) - 2.5, self.balcony, Q2_HEALTH, "q2");
    build.supply(2.5, 2.5, 0, "ammo_bullets", "q2");
    sparking(build, float(bx) + 0.2, float(self.wide) - 2.5, float(self.balcony) - 2.0, 0, 3.0);
}

impl SecurityComplex.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Security complex";
    self.source = JAIL2;
    self.district = level_district(JAIL2);
    self.long = dice.between(28, 31);
    self.wide = dice.between(24, 26);
    self.in_pit = dice.chance(0.6);
    self.tall = self.deck + 12;
    self.low = -5;
    self.high = self.tall + 1;
    middle = float(self.wide // 2 - 2);
    self.enter = Port(face=2, along=middle, floor=0);
    self.leaves = [
        Port(face=0, along=middle, floor=0),
        Port(face=1, along=float(self.long - 6), floor=self.deck),
        Port(face=3, along=float(self.long // 2), floor=0),
        Port(face=0, along=float(self.wide - 3), floor=self.deck),
    ];
    visitor.place(self);
}

impl SecurityComplex.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    cx = self.long // 2;
    cy = self.wide // 2 - 2;
    hall = build.room(1, 1, 0, self.long - 1, self.wide - 1, self.tall, variant=dice.below(3));
    build.level(hall, self.deck);
    px0 = cx - 6;
    px1 = cx + 6;
    py0 = cy - 4;
    py1 = cy + 4;
    pit = build.room(px0, py0, -4, px1, py1, 0);
    build.level(pit, -4);
    for step in range(3) {
        build.solid(px0 + step, py0, -4, px0 + step + 1, py0 + 3, -1 - step);
        build.solid(px1 - step - 1, py1 - 3, -4, px1 - step, py1, -1 - step);
    }
    build.solid(cx - 1, cy - 1, -4, cx + 2, cy + 2, -2);
    my = self.wide - 7;
    build.solid(2 + self.deck, my, self.deck - 1, self.long - 1, self.wide - 1, self.deck);
    stair(build, 2, self.wide - 4, 0, 0, self.deck, 3);
    for x in range(8 + self.deck, self.long - 4, 6) {
        build.solid(x, self.wide - 4, self.deck, x + 1, self.wide - 1, self.deck + 6);
    }
    partition(
        build, hall, px0 - 1, 1, px0, self.wide - 4, 0, self.deck - 1, [[2, 5], [py1 + 1, py1 + 4]]
    );
    partition(
        build, hall, px1, 1, px1 + 1, self.wide - 1, 0, self.deck - 1, [[2, 5], [py1 + 1, py1 + 4]]
    );
    build.doorway(hall, self.enter);
    for port in self.taken {
        build.doorway(hall, port);
    }
    low_ports = [port for port in self.taken if port.floor == 0];
    if self.in_pit {
        press = build.push(float(cx - 1), float(cy) + 0.5, -3.0, 2);
    } else {
        press = build.push(
            float(self.long - 3) + 0.5, float(self.wide - 1), float(self.deck) + 1.5, 3
        );
    }
    for port in low_ports {
        press +>:Fires:+> shutter(build, self, port);
    }
    if low_ports {
        build.touch(
            float(self.long - 4),
            1.0,
            0.0,
            float(self.long - 1),
            float(my),
            6.0,
            True,
            "This door is opened elsewhere",
        );
    }
    auto_shutters(build, dice, self, [port for port in self.taken if port.floor != 0], 0.6);
    down = build.touch(float(px0), float(py0), -4.0, float(px0 + 4), float(py0 + 3), 2.0);
    guards(
        build,
        down,
        [
            [float(self.long) - 6.5, float(self.wide) - 5.5],
            [float(self.deck) + 11.5, float(self.wide) - 5.5],
        ],
        self.deck,
        JAIL2_FOES.squad(dice, self.danger, 2, True),
        270.0,
    );
    build.foe(float(cx) + 3.5, float(cy) + 0.5, -4, JAIL2_FOES.pick(dice, self.danger), 180.0);
    build.foe(
        float(px1) + 2.5,
        2.5,
        0,
        "monster_infantry",
        0.0,
        patrol=[[float(px1) + 2.5, 2.5], [float(self.long) - 3.5, 2.5]],
    );
    for index in range(dice.between(2, 3)) {
        build.foe(
            float(px1) + 3.5,
            float(py0) + 1.5 + float(index) * 3.0,
            0,
            JAIL2_FOES.pick(dice, self.danger, index == 0),
            180.0,
        );
    }
    build.supply(float(cx) + 0.5, float(py0) + 1.5, -4, Q2_HEALTH, "q2");
    build.supply(float(self.long) - 2.5, float(self.wide) - 3.5, self.deck, Q2_ARMOR, "q2");
    sparking(build, float(cx) + 2.2, float(cy) + 0.5, -3.0, 0, 3.5);
}

impl Observation.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Observation (" + ("gold" if self.key == "key_gold" else "silver") + ")";
    self.source = JAIL2;
    self.district = level_district(JAIL2);
    self.long = dice.between(22, 25);
    self.wide = dice.between(22, 24);
    self.upper = dice.between(6, 7);
    self.by_lift = dice.chance(0.5);
    self.tall = self.upper + 8;
    self.low = -1;
    self.high = self.tall + 1;
    self.enter = Port(face=2, along=float((self.wide + 4) // 2 - 1), floor=0);
    self.leaves = [];
    visitor.place(self);
}

impl Observation.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    side = 4;
    middle = (self.wide + 4) // 2 - 1;
    u = self.upper;
    room = build.room(
        1, side + 1, 0, self.long - 1, self.wide - 1, self.tall, variant=dice.below(3)
    );
    build.level(room, u);
    build.doorway(room, self.enter);
    ox = self.long - 8;
    build.solid(ox, side + 1, u - 1, self.long - 1, self.wide - 1, u);
    build.solid(ox, side + 1, u, ox + 1, self.wide - 1, self.tall);
    build.widen(room, ox, self.wide - 4, u, ox + 1, self.wide - 1, u + 6);
    build.widen(room, ox, middle - 3, u + 2, ox + 1, middle + 3, u + 5);
    build.solid(ox, side + 1, 0, ox + 1, self.wide - 6, u - 1);
    cell_bars = bars(
        build,
        float(ox),
        float(self.wide - 6),
        0.0,
        float(ox + 1),
        float(self.wide - 1),
        float(u - 1),
    );
    if self.by_lift {
        post_button(build, ox - 5, self.wide - 6, 0, 1) +>:Fires:+> called_lift(
            build, ox - 4, self.wide - 4, ox - 1, self.wide - 1, 0, u
        );
        keep_row(build, room, ox, self.wide - 5, u, 0, 4);
    } else {
        stair(build, ox - u, self.wide - 4, 0, 0, u, 3);
    }
    build.solid(self.long - 3, middle - 2, u, self.long - 2, middle + 2, u + 2);
    taken = key_cue(build, self.key, float(self.long) - 4.5, float(middle) + 0.5, u);
    closets(
        build,
        taken,
        [3, 8, 13] if dice.chance(0.5) else [4, 11],
        side,
        -1,
        0,
        JAIL2_FOES.squad(dice, self.danger, 3, True),
        90.0,
    );
    taken +>:Fires:+> cell_bars;
    for x in [6.5, 12.5] {
        taken +>:Fires:+> laser(build, x, float(side) + 1.2, 2.0, 1, False);
    }
    taken +>:Fires:+> build.objective("Keycard taken. Get it to its door");
    build.foe(
        float(ox) + 3.5, float(self.wide) - 3.5, 0, JAIL2_FOES.pick(dice, self.danger, True), 180.0
    );
    build.foe(
        float(self.long) - 4.5, float(side) + 2.5, u, JAIL2_FOES.pick(dice, self.danger), 180.0
    );
    build.foe(
        4.5,
        float(middle) + 3.5,
        0,
        "monster_medic",
        0.0,
        patrol=[[4.5, float(middle) + 3.5], [float(ox) - 6.5, float(middle) + 3.5]],
    );
    build.supply(2.5, float(side) + 2.5, 0, Q2_HEALTH, "q2");
    sparking(build, float(self.long) - 1.2, float(middle) + 3.5, float(u) + 3.0, 2, 5.0);
}

impl Processing.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Processing" + (" (" + self.key[4:] + " door)" if self.key else "");
    self.source = JAIL2;
    self.district = level_district(JAIL2);
    self.long = dice.between(27, 30);
    self.wide = dice.between(18, 20);
    self.balcony = dice.between(6, 7);
    self.from_balcony = dice.chance(0.6);
    self.tall = self.balcony + 9;
    self.low = -1;
    self.high = self.tall + 1;
    self.enter = Port(face=2, along=float(self.wide // 2), floor=0);
    self.leaves = [];
    visitor.place(self);
}

impl Processing.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    middle = self.wide // 2;
    wall = 8;
    room = gate_pair(build, dice, self.enter, self.long, self.wide, wall, 0, self.tall, self.key);
    build.level(room, self.balcony);
    gx = self.long - 7;
    build.solid(gx, 1, 0, gx + 1, self.wide - 1, self.tall);
    build.widen(room, gx, middle - 4, 0, gx + 1, middle + 4, 8);
    gate = build.opened(float(gx), float(middle - 4), 0.0, float(gx + 1), float(middle + 4), 8.0);
    if self.from_balcony {
        build.solid(wall + 2 + self.balcony, 1, self.balcony - 1, gx, 4, self.balcony);
        stair(build, wall + 2, 1, 0, 0, self.balcony, 3);
        build.push(float(gx), 2.5, float(self.balcony) + 1.3, 2) +>:Fires:+> gate;
    } else {
        post_button(build, gx - 2, 2, 0, 2) +>:Fires:+> gate;
    }
    build.touch(
        float(gx - 3),
        float(middle - 4),
        0.0,
        float(gx),
        float(middle + 4),
        6.0,
        True,
        "The gate is worked from elsewhere",
    );
    build.way_out(float(self.long) - 3.0, float(middle), 0);
    for x in [wall + 4, wall + 8] {
        build.solid(x, self.wide - 5, 0, x + 2, self.wide - 3, 2);
    }
    come_in = build.touch(
        float(wall + 1), float(middle - 2), 0.0, float(wall + 3), float(middle + 2), 6.0
    );
    if self.from_balcony {
        guards(
            build,
            come_in,
            [[float(gx) - 3.5, 2.5], [float(gx) - 7.5, 2.5]],
            self.balcony,
            JAIL2_FOES.squad(dice, self.danger, 2, True),
            180.0,
        );
    } else {
        guards(
            build,
            come_in,
            [[float(gx) - 3.5, float(middle) + 3.5]],
            0,
            JAIL2_FOES.squad(dice, self.danger, 1, True),
            180.0,
        );
    }
    for index in range(dice.between(2, 3)) {
        build.foe(
            float(wall) - 3.5,
            2.5 + float(index) * 4.0,
            0,
            JAIL2_FOES.pick(dice, self.danger, index == 0),
            180.0,
        );
    }
    build.foe(float(self.long) - 3.5, 3.5, 0, JAIL2_FOES.pick(dice, self.danger, True), 180.0);
    build.foe(
        float(wall) + 3.5,
        float(middle) + 0.5,
        0,
        "monster_infantry",
        0.0,
        patrol=[[float(wall) + 3.5, float(middle) + 0.5], [float(gx) - 2.5, float(middle) + 0.5]],
    );
    build.supply(2.5, 2.5, 0, Q2_HEALTH, "q2");
    sparking(build, float(gx) - 0.2, float(middle) + 5.5, 3.0, 2, 4.0);
}

impl make_jail2(name: str, key: str) -> Prefab {
    if name == "reception" {
        return Reception();
    }
    if name == "tiers" {
        return CellTiers();
    }
    if name == "drain" {
        return DrainHall();
    }
    if name == "lasers" {
        return LaserControl();
    }
    if name == "complex" {
        return SecurityComplex();
    }
    if name == "observation" {
        return Observation(key=key or "key_silver");
    }
    return Processing(key=key);
}
