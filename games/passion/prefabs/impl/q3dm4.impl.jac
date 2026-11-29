impl ManyGate.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Many gate";
    self.source = Q3DM4;
    self.district = level_district(Q3DM4);
    self.long = dice.between(28, 30);
    self.wide = dice.between(18, 20);
    self.down = dice.below(3);
    self.pits = dice.between(1, 3);
    self.walk = self.down != 1 and dice.chance(0.6);
    self.tall = 32;
    self.low = -11;
    self.high = self.tall + 1;
    middle = float(self.wide // 2);
    self.enter = Port(face=2, along=middle, floor=0);
    self.leaves = [
        Port(face=0, along=middle, floor=-8),
        Port(face=3, along=float(self.long - 5), floor=-8),
        Port(face=1, along=5.0, floor=0),
    ];
    if self.walk {
        self.leaves.append(Port(face=0, along=float(self.wide) - 3.0, floor=0));
    }
    visitor.place(self);
}

impl ManyGate.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    middle = self.wide // 2;
    hall = build.room(
        1, 1, -10, self.long - 1, self.wide - 1, self.tall, variant=dice.below(3), sky=True
    );
    build.level(hall, 0);
    build.level(hall, -8);
    build.solid(1, 1, -10, 9, self.wide - 1, 0);
    build.solid(9, 1, -10, self.long - 1, self.wide - 1, -8);
    if self.down == 0 {
        stair(build, 16, middle - 3, -8, 2, 8, 6);
        keep_box(build, hall, 8, middle - 3, 9, middle + 3, 0);
    } elif self.down == 1 {
        stair(build, 16, 1, -8, 2, 8, 3);
        stair(build, 16, self.wide - 4, -8, 2, 8, 3);
        keep_box(build, hall, 8, 1, 9, 4, 0);
        keep_box(build, hall, 8, self.wide - 4, 9, self.wide - 1, 0);
    } else {
        lift(build, 9, middle - 1, 12, middle + 2, -8, 0);
        keep_box(build, hall, 8, middle - 1, 9, middle + 2, 0);
        keep_box(build, hall, 9, middle - 2, 13, middle + 3, -8);
    }
    keep_box(build, hall, 8, 4, 9, middle - 3, 0);
    if self.walk {
        slab(build, 9, self.wide - 5, self.long - 1, self.wide - 1, 0);
        keep_box(build, hall, 14, self.wide - 5, 17, self.wide - 4, 0);
        build.foe(
            float(self.long) - 4.0,
            float(self.wide) - 3.0,
            0,
            Q3DM4_FOES.pick(dice, self.danger),
            180.0,
        );
    }
    spots = [[18, 2], [18, self.wide - 7], [23, self.wide - 6]];
    for index in range(self.pits) {
        spot = spots[index];
        lava(build, spot[0], spot[1], -10, spot[0] + 4, spot[1] + 5, -8, 25, False);
    }
    build.doorway(hall, self.enter);
    for port in self.taken {
        build.doorway(hall, port);
    }
    build.start(2.5, float(middle) + 0.5, 0, 0.0);
    build.supply(2.5, float(middle) - 1.5, 0, "ammo_shells", "q2");
    hint(
        build,
        4.0,
        1.0,
        0.0,
        6.0,
        float(self.wide - 1),
        6.0,
        "The Place of Many Deaths",
        "Mind the lava",
        2.5,
    );
    rim = build.touch(7.0, 1.0, 0.0, 9.0, float(self.wide - 1), 6.0);
    below = wake_later(build, rim, 1.0);
    for index in range(dice.between(2, 3)) {
        build.foe(
            float(self.long) - 3.5 - float(index) * 2.0,
            3.0 + float(index) * 3.0,
            -8,
            Q3DM4_FOES.pick(dice, self.danger, index == 0),
            180.0,
            waits=below,
        );
    }
    build.foe(
        17.5,
        float(middle) + 0.5 + (3.0 if self.down == 0 else 0.0),
        -8,
        Q3DM4_FOES.pick(dice, self.danger),
        180.0,
    );
    build.supply(float(self.long) - 3.0, float(middle) + 0.5, -8, Q3_HEALTH, "q3");
    build.supply(3.0, float(self.wide) - 3.0, 0, Q3_ARMOR, "q3");
}

impl ManyDeathsPit.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Many deaths pit";
    self.source = Q3DM4;
    self.district = level_district(Q3DM4);
    self.long = dice.between(27, 29);
    self.wide = dice.between(18, 20);
    self.deep = dice.between(9, 11);
    self.channels = dice.between(1, 2);
    self.teleport = dice.chance(0.6);
    self.tall = dice.between(30, 33);
    self.low = -self.deep - 3;
    self.high = self.tall + 1;
    middle = float(self.wide // 2);
    self.enter = Port(face=2, along=middle, floor=0);
    self.leaves = [
        Port(face=0, along=middle, floor=-self.deep),
        Port(face=3, along=float(self.long - 4), floor=-self.deep),
        Port(face=1, along=3.0, floor=0),
        Port(face=0, along=float(self.wide) - 3.0, floor=0),
    ];
    visitor.place(self);
}

impl ManyDeathsPit.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    middle = self.wide // 2;
    low = -self.deep;
    pit = build.room(
        1, 1, low, self.long - 1, self.wide - 1, self.tall, variant=dice.below(3), sky=True
    );
    build.level(pit, 0);
    build.solid(1, 1, low, 6, self.wide - 1, 0);
    stair(build, 5 + self.deep, 1, low, 2, self.deep, 3);
    keep_box(build, pit, 5, 4, 6, self.wide - 5, 0);
    slab(build, 6, self.wide - 5, self.long - 1, self.wide - 1, 0);
    keep_box(build, pit, 12, self.wide - 5, 18, self.wide - 4, 0);
    for index in range(self.channels) {
        cx = 16 + index * 3;
        lava(build, cx, 1, low - 2, cx + 1, self.wide - 1, low, 30, False);
    }
    if self.teleport {
        build.teleporter(
            float(self.long) - 5.0, float(middle) + 0.5, low, 3.0, float(middle) + 0.5, 0, 0.0
        );
    } else {
        lift(build, 6, middle - 1, 9, middle + 2, low, 0);
        keep_box(build, pit, 5, middle - 1, 6, middle + 2, 0);
        keep_box(build, pit, 6, middle - 2, 10, middle + 3, low);
    }
    build.doorway(pit, self.enter);
    for port in self.taken {
        build.doorway(pit, port);
    }
    down = build.touch(
        float(self.deep + 6), 1.0, float(low), float(self.deep + 9), 4.0, float(low + 6)
    );
    floor = wake_later(build, down, 0.5);
    spots = [12.5, 17.5, float(self.long) - 6.5, float(self.long) - 3.5];
    for index in range(dice.between(3, 4)) {
        build.foe(
            spots[index],
            float(middle) + (3.5 if index % 2 == 0 else -3.5),
            low,
            Q3DM4_FOES.pick(dice, self.danger, index == 0),
            180.0,
            waits=floor,
        );
    }
    build.supply(float(self.long) - 3.0, float(self.wide) - 3.0, low, Q3_HEALTH, "q3");
    build.supply(3.0, float(self.wide) - 3.0, 0, "item_rockets");
    build.foe(
        float(self.long) - 4.0, float(self.wide) - 3.0, 0, Q3DM4_FOES.pick(dice, self.danger), 180.0
    );
}

impl ManyTower.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Many tower";
    self.source = Q3DM4;
    self.district = level_district(Q3DM4);
    self.long = dice.between(30, 32);
    self.wide = dice.between(28, 30);
    self.top = 14;
    self.access = dice.below(3);
    self.tall = self.top + 26;
    self.low = -3;
    self.high = self.tall + 1;
    middle = float(self.wide // 2);
    self.enter = Port(face=2, along=middle, floor=0);
    self.leaves = [
        Port(face=0, along=middle, floor=self.top),
        Port(face=3, along=float(self.long // 2), floor=0),
        Port(face=1, along=6.0, floor=0),
        Port(face=0, along=3.5, floor=0),
    ];
    visitor.place(self);
}

impl ManyTower.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    long = self.long;
    wide = self.wide;
    t = self.top;
    cx = long // 2 - 2;
    cy = wide // 2;
    hall = build.room(1, 1, -2, long - 1, wide - 1, self.tall, variant=dice.below(3), sky=True);
    build.level(hall, t);
    build.solid(1, 1, -2, long - 1, wide - 1, 0);
    lava(build, cx - 6, cy - 6, -2, cx + 7, cy - 3, 0, 30, False);
    lava(build, cx - 6, cy + 4, -2, cx + 7, cy + 7, 0, 30, False);
    lava(build, cx - 6, cy - 3, -2, cx - 3, cy + 4, 0, 30, False);
    lava(build, cx + 4, cy - 3, -2, cx + 7, cy + 4, 0, 30, False);
    build.solid(cx - 3, cy - 3, -2, cx + 4, cy + 4, t);
    lx = long - 6;
    slab(build, lx, 1, long - 1, wide - 1, t);
    stair(build, lx - t, wide - 4, 0, 0, t, 3);
    keep_box(build, hall, lx, 4, lx + 1, wide - 5, t);
    if self.access != 1 {
        slab(build, cx + 4, cy - 1, lx, cy + 2, t);
    }
    if self.access != 2 {
        build.teleporter(
            float(cx - 8), float(cy) + 0.5, 0, float(cx) + 0.5, float(cy) + 0.5, t, 0.0
        );
    }
    if self.access == 1 {
        build.teleporter(
            float(cx) - 1.5, float(cy) - 1.5, t, float(cx - 9) - 0.5, float(cy) - 4.5, 0, 180.0
        );
    }
    build.doorway(hall, self.enter);
    for port in self.taken {
        build.doorway(hall, port);
    }
    hint(
        build,
        3.0,
        1.0,
        0.0,
        5.0,
        float(wide - 1),
        6.0,
        "The tower stands in the lava",
        "Its top is reached by the causeway or the teleporter",
        3.0,
    );
    up = build.touch(
        float(cx - 3), float(cy - 3), float(t), float(cx + 4), float(cy + 4), float(t + 6)
    );
    crown = wake_later(build, up, 0.3);
    build.foe(
        float(cx) + 2.5,
        float(cy) + 2.5,
        t,
        Q3DM4_FOES.pick(dice, self.danger, True),
        180.0,
        waits=crown,
    );
    build.foe(
        3.5,
        3.5,
        0,
        Q3DM4_FOES.pick(dice, self.danger),
        0.0,
        patrol=[
            [3.5, 3.5],
            [float(long) - 8.5, 3.5],
            [float(long) - 8.5, float(wide) - 6.5],
            [3.5, float(wide) - 6.5],
        ],
    );
    for index in range(dice.between(2, 3)) {
        build.foe(
            float(cx + 9) + 0.5,
            4.5 + float(index) * 6.0,
            0,
            Q3DM4_FOES.pick(dice, self.danger),
            180.0,
        );
    }
    build.foe(float(long) - 3.0, 3.0, t, Q3DM4_FOES.pick(dice, self.danger, True), 180.0);
    build.supply(float(cx) + 0.5, float(cy) + 2.5, t, "item_armor_body", "q3");
    build.supply(float(cx - 9) + 0.5, 3.5, 0, Q3_HEALTH, "q3");
    build.supply(float(long) - 3.0, float(wide) - 6.0, t, "item_rockets");
    build.supply(float(long) - 4.5, float(cy) + 0.5, 0, Q3_HEALTH, "q3");
}

impl ManyClimb.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Many climb";
    self.source = Q3DM4;
    self.district = level_district(Q3DM4);
    self.long = dice.between(32, 35);
    self.wide = dice.between(23, 25);
    self.thrown = dice.chance(0.5);
    self.tall = 42;
    self.low = -3;
    self.high = self.tall + 1;
    middle = float(self.wide // 2);
    self.enter = Port(face=2, along=middle, floor=0);
    self.leaves = [
        Port(face=0, along=float(self.wide) - 3.0, floor=18),
        Port(face=1, along=float(self.long - 6), floor=18),
        Port(face=3, along=21.0, floor=6),
        Port(face=0, along=3.0, floor=6),
    ];
    visitor.place(self);
}

impl ManyClimb.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    long = self.long;
    wide = self.wide;
    cy = wide // 2;
    north = wide - 5;
    hall = build.room(1, 1, -2, long - 1, wide - 1, self.tall, variant=dice.below(3), sky=True);
    build.level(hall, 6);
    build.level(hall, 12);
    build.level(hall, 18);
    build.solid(1, 1, -2, 6, wide - 1, 0);
    lava(build, 6, 1, -2, long - 1, wide - 1, 0, 30, False);
    slab(build, 6, 1, 9, 5, 0);
    flying_stair(build, 9, 1, 0, 0, 6, 4);
    slab(build, 15, 1, long - 6, 5, 6);
    slab(build, long - 6, 1, long - 1, cy + 2, 6);
    build.solid(long - 5, cy - 1, -2, long - 2, cy + 2, 5);
    slab(build, long - 8, cy - 2, long - 6, cy + 2, 6);
    flying_stair(build, long - 9, cy - 2, 6, 2, 6, 4);
    slab(build, 1, cy - 2, long - 14, cy + 2, 12);
    slab(build, 1, cy + 2, 6, wide - 1, 12);
    slab(build, 6, north, 9, wide - 1, 12);
    flying_stair(build, 9, north, 12, 0, 6, 4);
    slab(build, 15, north, long - 1, wide - 1, 18);
    keep_box(build, hall, 1, cy - 2, 6, cy - 1, 12);
    if self.thrown {
        pad_to(
            build, hall, 3.5, float(cy) - 5.0, 0, 3.5, float(cy) + 0.5, 12, 1, cy - 2, 6, cy - 1
        );
    }
    build.doorway(hall, self.enter);
    for port in self.taken {
        build.doorway(hall, port);
    }
    hint(
        build,
        2.0,
        float(cy - 2),
        0.0,
        4.0,
        float(cy + 2),
        6.0,
        "The climb out of the fire",
        "Mind the lake",
        2.5,
    );
    build.foe(21.5, 3.0, 6, Q3DM4_FOES.pick(dice, self.danger), 180.0);
    build.foe(float(long) - 3.0, 3.0, 6, Q3DM4_FOES.pick(dice, self.danger), 180.0);
    build.foe(12.5, float(cy) + 0.5, 12, Q3DM4_FOES.pick(dice, self.danger), 0.0);
    turn = build.touch(6.0, float(north), 12.0, 9.0, float(wide - 1), 18.0);
    top = wake_later(build, turn, 0.5);
    build.foe(
        float(long) - 3.0,
        float(wide) - 3.0,
        18,
        Q3DM4_FOES.pick(dice, self.danger, True),
        180.0,
        waits=top,
    );
    build.foe(
        float(long) - 8.5,
        float(wide) - 3.0,
        18,
        Q3DM4_FOES.pick(dice, self.danger),
        180.0,
        waits=top,
    );
    build.supply(float(long) - 3.0, float(cy) + 0.5, 6, Q3_HEALTH, "q3");
    build.supply(3.5, float(wide) - 3.0, 12, "item_spikes");
    build.supply(float(long) - 12.5, float(wide) - 3.0, 18, Q3_HEALTH, "q3");
}

impl ManyForge.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Many forge (" + ("gold" if self.key == "key_gold" else "silver") + ")";
    self.source = Q3DM4;
    self.district = level_district(Q3DM4);
    self.long = dice.between(25, 27);
    self.hall_wide = dice.between(17, 19);
    self.wide = self.hall_wide + 4;
    self.cross = dice.below(3);
    self.tall = 34;
    self.low = -6;
    self.high = self.tall + 1;
    self.enter = Port(face=2, along=float(self.hall_wide // 2), floor=0);
    self.leaves = [];
    visitor.place(self);
}

impl ManyForge.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    side = self.hall_wide - 1;
    cy = side // 2;
    lake_x0 = 7;
    far = lake_x0 + 1 + 3 * ((self.long - 8 - lake_x0) // 3);
    forge = build.room(1, 1, 0, self.long - 1, side, self.tall, variant=dice.below(3), sky=True);
    build.doorway(forge, self.enter);
    if self.cross == 0 {
        lava_stones(build, lake_x0, far, 1, side, -2, 0, cy - 1, cy + 2, 40);
        hint(
            build,
            3.0,
            1.0,
            0.0,
            5.0,
            float(side),
            6.0,
            "Leap from stone to stone",
            "The lava does not forgive",
            2.0,
        );
    } else {
        lava(build, lake_x0, 1, -2, far, side, 0, 40, False);
    }
    if self.cross == 1 {
        shot = build.push(float(self.long - 1), float(cy) + 3.5, 4.0, 2, True);
        shot +>:Fires:+> build.drawn(
            float(lake_x0), float(cy - 1), float(far), float(cy + 2), 0, 3
        );
        keep_box(build, forge, lake_x0 - 1, cy - 1, lake_x0, cy + 2, 0);
        keep_box(build, forge, far, cy - 1, far + 1, cy + 2, 0);
        hint(
            build,
            3.0,
            1.0,
            0.0,
            5.0,
            float(side),
            6.0,
            "Shoot the button over the lava",
            "The bridge will rise",
            2.0,
        );
    } else {
        build.teleporter(3.5, 3.5, 0, float(far) + 2.5, 3.5, 0, 0.0);
        build.teleporter(float(self.long) - 3.0, 3.5, 0, 4.5, float(side) - 3.5, 0, 180.0);
    }
    build.solid(self.long - 4, cy - 2, 0, self.long - 1, cy + 3, 1);
    key_ambush(
        build,
        self.key,
        float(self.long) - 2.5,
        float(cy) + 0.5,
        1,
        side,
        0,
        [2, far + 1],
        [Q3DM4_FOES.pick(dice, self.danger, True), Q3DM4_FOES.pick(dice, self.danger)],
    );
    build.foe(float(far) + 2.5, 3.0, 0, Q3DM4_FOES.pick(dice, self.danger), 180.0);
    build.foe(3.5, float(cy) + 0.5, 0, Q3DM4_FOES.pick(dice, self.danger), 0.0);
    build.supply(2.5, float(side) - 2.5, 0, Q3_HEALTH, "q3");
}

impl ManyAltar.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Many altar" + (" (" + self.key[4:] + " door)" if self.key else "");
    self.source = Q3DM4;
    self.district = level_district(Q3DM4);
    self.long = dice.between(30, 32);
    self.wide = dice.between(16, 18);
    self.cross = dice.below(3);
    self.tall = 34;
    self.low = -6;
    self.high = self.tall + 1;
    self.enter = Port(face=2, along=float(self.wide // 2), floor=0);
    self.leaves = [];
    visitor.place(self);
}

impl ManyAltar.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    middle = self.wide // 2;
    wall = 7;
    mx = wall + 6;
    mx1 = mx + (4 if self.cross != 2 else 7);
    room = gate_into(
        build, dice, self.enter, self.long, self.wide, wall, 0, self.tall, self.key, True
    );
    if self.cross == 2 {
        lava_stones(build, mx, mx1, 1, self.wide - 1, -2, 0, middle - 1, middle + 2, 40);
    } else {
        lava(build, mx, 1, -2, mx1, self.wide - 1, 0, 40, False);
    }
    if self.cross == 0 {
        press = build.push(float(mx) - 2.5, 1.0, 1.2, 1);
        press +>:Fires:+> build.drawn(
            float(mx), float(middle - 1), float(mx1), float(middle + 2), 0, 3
        );
        keep_box(build, room, mx - 1, middle - 1, mx, middle + 2, 0);
        keep_box(build, room, mx1, middle - 1, mx1 + 1, middle + 2, 0);
        hint(
            build,
            float(wall + 1),
            1.0,
            0.0,
            float(wall + 3),
            float(self.wide - 1),
            6.0,
            "The button draws the bridge",
            "Cross the lava",
            2.0,
        );
    } elif self.cross == 1 {
        build.teleporter(
            float(mx) - 3.0, float(middle) + 0.5, 0, float(mx1) + 3.0, float(middle) + 0.5, 0, 0.0
        );
    }
    build.solid(self.long - 8, 2, 0, self.long - 1, self.wide - 2, 1);
    build.solid(self.long - 6, 3, 1, self.long - 1, self.wide - 3, 2);
    build.way_out(float(self.long) - 3.5, float(middle), 2);
    slab(build, mx1 + 2, 1, self.long - 1, 4, 6);
    slab(build, mx1 + 2, self.wide - 4, self.long - 1, self.wide - 1, 6);
    over = build.touch(float(mx1), 1.0, 0.0, float(mx1 + 2), float(self.wide - 1), 6.0);
    guards = wake_later(build, over, 0.3);
    spots = [
        [float(self.long) - 5.0, 2.5, 1.0],
        [float(mx1) + 1.5, float(self.wide) - 3.0, 0.0],
        [float(mx1) + 1.5, 3.0, 0.0],
    ];
    for index in range(dice.between(2, 3)) {
        build.foe(
            spots[index][0],
            spots[index][1],
            int(spots[index][2]),
            Q3DM4_FOES.pick(dice, self.danger, index == 0),
            180.0,
            waits=guards,
        );
    }
    build.foe(float(self.long) - 4.0, 2.0, 6, Q3DM4_FOES.pick(dice, self.danger), 180.0);
    build.foe(float(wall) + 3.5, float(middle) + 3.5, 0, Q3DM4_FOES.pick(dice, self.danger), 0.0);
    build.supply(2.5, 2.5, 0, Q3_HEALTH, "q3");
    build.supply(float(mx) - 2.5, float(self.wide) - 3.0, 0, "item_rockets");
}

impl make_q3dm4(name: str, key: str) -> Prefab {
    if name == "gate" {
        return ManyGate();
    }
    if name == "pit" {
        return ManyDeathsPit();
    }
    if name == "climb" {
        return ManyClimb();
    }
    if name == "tower" {
        return ManyTower();
    }
    if name == "forge" {
        return ManyForge(key=key or "key_silver");
    }
    return ManyAltar(key=key);
}
