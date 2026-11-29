impl flare(build: Raising, x: float, y: float, z: float, seconds: float) {
    build.timer(seconds) +>:Fires:+> build.explosion(x, y, z);
}

impl ProvingGate.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Proving gate";
    self.source = Q3TOURNEY2;
    self.district = level_district(Q3TOURNEY2);
    self.long = dice.between(24, 26);
    self.wide = dice.between(16, 18);
    self.gallery = dice.between(10, 11);
    self.side = dice.below(2);
    self.sunk = dice.chance(0.6);
    self.tall = self.gallery + 20;
    self.low = -5 if self.sunk else -1;
    self.high = self.tall + 1;
    middle = float(self.wide // 2);
    gface = 1 if self.side == 0 else 3;
    oy = self.wide - 5 if self.side == 0 else 1;
    self.enter = Port(face=2, along=middle, floor=0);
    self.leaves = [
        Port(face=0, along=middle, floor=0),
        Port(face=gface, along=4.5, floor=self.gallery),
        Port(face=0, along=float(oy) + 2.0, floor=-4)
            if self.sunk
            else Port(face=gface, along=float(self.long - 5), floor=0),
    ];
    visitor.place(self);
}

impl ProvingGate.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    middle = self.wide // 2;
    py = float(middle) + 0.5;
    g = self.gallery;
    hall = build.room(1, 1, 0, self.long - 1, self.wide - 1, self.tall, variant=dice.below(3));
    build.level(hall, g);
    deck(build, 1, 1, 9, self.wide - 1, g, 2);
    sy = 1 if self.side == 0 else self.wide - 4;
    stair(build, 8 + g, sy, 0, 2, g, 3);
    keep_box(build, hall, 8, sy, 9, sy + 3, g);
    columns(
        build,
        [[8, y] for y in range(4, self.wide - 4, 4) if y < middle - 3 or y > middle + 2],
        0,
        g - 2,
    );
    if self.sunk {
        oy = self.wide - 5 if self.side == 0 else 1;
        build.widen(hall, self.long - 9, oy, -4, self.long - 1, oy + 4, 0);
        build.level(hall, -4);
        stair(build, self.long - 6, oy, -4, 2, 4, 4);
        build.foe(
            float(self.long) - 3.0, float(oy) + 2.0, -4, PROVING_FOES.pick(dice, self.danger), 180.0
        );
    }
    build.doorway(hall, self.enter);
    for port in self.taken {
        build.doorway(hall, port);
    }
    build.start(2.5, py, 0, 0.0);
    build.supply(2.5, py - 2.0, 0, "ammo_shells", "q2");
    build.supply(3.0, py, g, "weapon_lightning", "q3");
    build.supply(5.0, py + 2.0, g, "ammo_lightning", "q3");
    for index in range(3) {
        build.supply(float(12 + index * 3) + 0.5, py, 0, "item_armor_shard", "q3");
    }
    build.foe(float(self.long) - 4.5, py, 0, PROVING_FOES.pick(dice, self.danger), 180.0);
    flare(build, 2.0, 2.0, 1.0, 5.0);
    flare(build, 2.0, float(self.wide) - 2.0, 1.0, 6.0);
    climb = build.touch(
        float(8 + g // 2 - 1),
        float(sy),
        1.0,
        float(8 + g // 2 + 1),
        float(sy + 3),
        float(g // 2 + 6),
    );
    guards = wake_later(build, climb, 0.5);
    build.foe(
        4.0,
        float(self.wide) - float(sy) - 2.5,
        g,
        PROVING_FOES.pick(dice, self.danger, True),
        0.0,
        waits=guards,
    );
    build.supply(
        float(self.long) - 3.0,
        3.0 if self.side == 1 else float(self.wide) - 3.0,
        0,
        Q3_HEALTH,
        "q3",
    );
}

impl ProvingRing.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Proving ring";
    self.source = Q3TOURNEY2;
    self.district = level_district(Q3TOURNEY2);
    self.long = dice.between(26, 28);
    self.wide = dice.between(22, 24);
    self.deep = dice.between(6, 7);
    self.balcony = 10;
    self.two_pads = dice.chance(0.5);
    self.tele = dice.chance(0.5);
    self.tall = self.balcony + 26;
    self.low = -self.deep - 1;
    self.high = self.tall + 1;
    middle = float(self.wide // 2);
    self.enter = Port(face=2, along=middle, floor=0);
    self.leaves = [
        Port(face=0, along=middle, floor=self.balcony),
        Port(face=1, along=float(self.long // 2), floor=0),
        Port(face=3, along=float(self.long // 2), floor=0),
        Port(face=0, along=3.0, floor=0),
    ];
    visitor.place(self);
}

impl ProvingRing.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    d = self.deep;
    low = -d;
    b = self.balcony;
    cy = self.wide // 2;
    ring = build.room(1, 1, low, self.long - 1, self.wide - 1, self.tall, variant=dice.below(3));
    build.level(ring, 0);
    build.level(ring, b);
    build.solid(1, 1, low, self.long - 1, 5, 0);
    build.solid(1, self.wide - 5, low, self.long - 1, self.wide - 1, 0);
    build.solid(1, 5, low, 5, self.wide - 5, 0);
    build.solid(self.long - 5, 5, low, self.long - 1, self.wide - 5, 0);
    stair(build, 4 + d, 5, low, 2, d, 3);
    stair(build, self.long - 5 - d, self.wide - 8, low, 0, d, 3);
    deck(build, self.long - 5, 1, self.long - 1, self.wide - 1, b, 2);
    throw(
        build,
        ring,
        float(self.long) - 9.0,
        float(cy) - 2.5,
        low,
        float(self.long) - 3.0,
        float(cy) - 2.5,
        b,
        None,
        [self.long - 5, cy - 5, self.long - 4, cy + 2],
    );
    if self.two_pads {
        throw(
            build,
            ring,
            float(self.long) - 9.0,
            float(cy) + 0.5,
            low,
            float(self.long) - 3.0,
            float(cy) + 0.5,
            b,
            None,
            [self.long - 5, cy - 1, self.long - 4, cy + 3],
        );
    }
    if self.tele {
        build.teleporter(
            float(self.long) - 2.5, float(self.wide) - 3.5, b, 3.0, float(cy) + 3.5, 0, 0.0
        );
    } else {
        keep_box(build, ring, self.long - 5, self.wide - 5, self.long - 4, self.wide - 2, b);
    }
    build.doorway(ring, self.enter);
    for port in self.taken {
        build.doorway(ring, port);
    }
    for index in range(dice.between(2, 3)) {
        build.foe(
            float(9 + index * 3) + 0.5,
            float(cy) + (2.5 if index % 2 == 0 else -2.5),
            low,
            PROVING_FOES.pick(dice, self.danger),
            180.0,
        );
    }
    build.foe(
        3.0,
        3.0,
        0,
        PROVING_FOES.pick(dice, self.danger),
        0.0,
        patrol=[[3.0, 3.0], [float(self.long) - 7.0, 3.0]],
    );
    down = build.touch(
        6.0, 6.0, float(low), float(self.long - 6), float(self.wide - 6), float(low + 4)
    );
    guards = wake_later(build, down, 1.0);
    build.foe(
        float(self.long) - 2.5,
        3.5,
        b,
        PROVING_FOES.pick(dice, self.danger, True),
        180.0,
        waits=guards,
    );
    build.foe(
        float(self.long) - 2.5,
        float(cy) + 3.5,
        b,
        PROVING_FOES.pick(dice, self.danger),
        180.0,
        waits=guards,
    );
    wave = wake_later(build, down, 6.0);
    build.foe(
        3.0, float(self.wide) - 3.0, 0, PROVING_FOES.pick(dice, self.danger), 0.0, waits=wave
    );
    flare(build, float(self.long // 2) + 0.5, float(cy) + 0.5, float(low) + 1.0, 7.0);
    build.supply(float(self.long // 2) + 0.5, float(cy) + 0.5, low, Q3_ARMOR, "q3");
    build.supply(3.0, float(self.wide) - 3.0, 0, Q3_HEALTH, "q3");
    build.supply(float(self.long) - 3.0, float(cy) - 1.0, b, "ammo_rockets", "q3");
}

impl SwitchbackHall.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Switchback hall";
    self.source = Q3TOURNEY2;
    self.district = level_district(Q3TOURNEY2);
    self.long = dice.between(24, 26);
    self.wide = dice.between(16, 18);
    self.side = dice.below(2);
    self.tele = dice.chance(0.4);
    self.tall = 36;
    self.low = -1;
    self.high = self.tall + 1;
    middle = float(self.wide // 2);
    aface = 3 if self.side == 0 else 1;
    bface = 1 if self.side == 0 else 3;
    self.enter = Port(face=2, along=middle, floor=0);
    self.leaves = [
        Port(face=0, along=middle, floor=8),
        Port(face=bface, along=3.5, floor=16),
        Port(face=bface, along=10.0, floor=0),
        Port(face=aface, along=float(self.long - 4), floor=8),
    ];
    visitor.place(self);
}

impl SwitchbackHall.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    middle = self.wide // 2;
    a0 = 1 if self.side == 0 else self.wide - 4;
    b0 = self.wide - 4 if self.side == 0 else 1;
    hall = build.room(1, 1, 0, self.long - 1, self.wide - 1, self.tall, variant=dice.below(3));
    build.level(hall, 8);
    build.level(hall, 16);
    stair(build, 6, a0, 0, 0, 8, 3);
    deck(build, 14, 1, self.long - 1, self.wide - 1, 8, 2);
    keep_box(build, hall, 14, a0, 15, a0 + 3, 8);
    flying_stair(build, 13, b0, 8, 2, 8, 3, 2);
    keep_box(build, hall, 14, b0, 15, b0 + 3, 8);
    deck(build, 1, 1, 6, self.wide - 1, 16, 2);
    keep_box(build, hall, 5, b0, 6, b0 + 3, 16);
    if self.tele {
        build.teleporter(
            3.0, float(middle) + 0.5, 16, float(self.long) - 4.0, float(middle) + 0.5, 8, 180.0
        );
    } else {
        keep_box(build, hall, 5, a0, 6, a0 + 3, 16);
    }
    build.doorway(hall, self.enter);
    for port in self.taken {
        build.doorway(hall, port);
    }
    build.foe(10.5, float(middle) + 0.5, 0, PROVING_FOES.pick(dice, self.danger), 180.0);
    head = build.touch(12.0, float(a0), 6.0, 16.0, float(a0 + 3), 14.0);
    guards = wake_later(build, head, 1.0);
    for index in range(dice.between(1, 2)) {
        build.foe(
            float(self.long) - 3.5,
            float(middle) + (2.5 if index == 0 else -2.5),
            8,
            PROVING_FOES.pick(dice, self.danger),
            180.0,
            waits=guards,
        );
    }
    build.foe(3.0, float(a0) + 1.5, 16, PROVING_FOES.pick(dice, self.danger, True), 0.0);
    build.supply(3.0, float(b0) + 1.5, 16, Q3_ARMOR, "q3");
    flare(build, float(self.long) - 2.0, float(a0) + 1.5, 9.0, 5.0);
    build.supply(float(self.long) - 3.0, float(b0) + 1.5, 8, Q3_HEALTH, "q3");
    build.supply(3.0, float(middle) + 3.5, 0, "ammo_shells", "q2");
}

impl ProvingCourt.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Proving court";
    self.source = Q3TOURNEY2;
    self.district = level_district(Q3TOURNEY2);
    self.long = dice.between(30, 32);
    self.wide = dice.between(26, 28);
    self.gallery = 10;
    self.balcony = 18;
    self.tall = 42;
    self.low = -7;
    self.high = self.tall + 1;
    middle = float(self.wide // 2);
    self.enter = Port(face=2, along=middle, floor=0);
    self.leaves = [
        Port(face=0, along=middle, floor=self.balcony),
        Port(face=1, along=float(self.long // 2), floor=self.gallery),
        Port(face=3, along=float(self.long // 2), floor=self.gallery),
        Port(face=0, along=3.0, floor=0),
    ];
    visitor.place(self);
}

impl ProvingCourt.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    cx = self.long // 2;
    cy = self.wide // 2;
    g = self.gallery;
    hb = self.balcony;
    court = build.room(
        1, 1, 0, self.long - 1, self.wide - 1, self.tall, variant=dice.below(3), sky=True
    );
    build.level(court, g);
    build.level(court, hb);
    build.level(court, -6);
    deck(build, 1, 1, self.long - 1, 5, g, 2);
    deck(build, 1, self.wide - 5, self.long - 1, self.wide - 1, g, 2);
    deck(build, self.long - 5, 5, self.long - 1, self.wide - 5, g, 2);
    spots: list[list[int]] = [];
    for x in range(6, self.long - 6, 4) {
        if x > 17 {
            spots.append([x, 4]);
        }
        spots.append([x, self.wide - 5]);
    }
    columns(build, spots, 0, g - 2);
    stair(build, 6, 5, 0, 0, g, 3);
    keep_box(build, court, 3 + g, 4, 6 + g, 5, g);
    build.widen(court, cx - 4, cy - 3, -6, cx + 4, cy + 3, 0);
    stair(build, cx + 1, cy - 1, -6, 2, 6, 2);
    throw(
        build,
        court,
        float(cx) + 3.0,
        float(cy) + 2.0,
        -6,
        float(self.long) - 3.0,
        float(cy) + 2.0,
        g,
        None,
        [self.long - 5, cy - 1, self.long - 4, cy + 4],
    );
    deck(build, self.long - 4, cy - 4, self.long - 1, cy + 4, hb, 2);
    throw(
        build,
        court,
        float(self.long) - 8.0,
        3.0,
        g,
        float(self.long) - 2.5,
        float(cy) - 2.0,
        hb,
        None,
        [self.long - 4, cy - 4, self.long - 1, cy - 3],
    );
    build.teleporter(float(self.long) - 2.5, float(cy) + 2.5, hb, 4.0, float(cy) + 0.5, 0, 0.0);
    build.doorway(court, self.enter);
    for port in self.taken {
        build.doorway(court, port);
    }
    build.supply(float(self.long) - 2.5, float(cy) - 0.5, hb, "item_armor_combat", "q3");
    build.foe(float(cx) - 2.5, float(cy) + 1.5, -6, PROVING_FOES.pick(dice, self.danger), 0.0);
    build.foe(
        4.5,
        float(cy) + 7.5,
        0,
        PROVING_FOES.pick(dice, self.danger),
        0.0,
        patrol=[
            [4.5, float(cy) + 7.5],
            [float(self.long) - 7.5, float(cy) + 7.5],
            [float(self.long) - 7.5, float(cy) - 7.5],
            [20.5, float(cy) - 7.5],
        ],
    );
    for index in range(dice.between(1, 2)) {
        build.foe(
            float(cx + 6 + index * 3) + 0.5, 3.0, g, PROVING_FOES.pick(dice, self.danger), 90.0
        );
    }
    pit = build.touch(float(cx - 4), float(cy - 3), -6.0, float(cx + 4), float(cy + 3), -2.0);
    guards = wake_later(build, pit, 1.0);
    build.foe(
        float(self.long) - 3.0,
        float(cy) + 5.0,
        g,
        PROVING_FOES.pick(dice, self.danger, True),
        180.0,
        waits=guards,
    );
    build.foe(
        float(cx) + 0.5,
        float(self.wide) - 3.0,
        g,
        PROVING_FOES.pick(dice, self.danger),
        270.0,
        waits=guards,
    );
    build.supply(3.0, 3.0, g, Q3_HEALTH, "q3");
    build.supply(4.0, float(cy) - 3.5, 0, Q3_HEALTH, "q3");
    flare(build, float(cx) - 4.5, float(cy) - 3.5, 1.0, 5.0);
    flare(build, float(cx) + 4.5, float(cy) + 3.5, 1.0, 6.5);
    build.supply(float(cx) + 0.5, float(cy) - 2.0, -6, "weapon_rocketlauncher", "q3");
}

impl TrialShrine.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Trial shrine (" + ("gold" if self.key == "key_gold" else "silver") + ")";
    self.source = Q3TOURNEY2;
    self.district = level_district(Q3TOURNEY2);
    self.long = dice.between(24, 26);
    self.hall_wide = dice.between(18, 20);
    self.wide = self.hall_wide + 4;
    self.tele = dice.chance(0.5);
    self.two_pads = dice.chance(0.5);
    self.tall = 38;
    self.low = -9;
    self.high = self.tall + 1;
    self.enter = Port(face=2, along=float(self.hall_wide // 2), floor=0);
    self.leaves = [];
    visitor.place(self);
}

impl TrialShrine.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    side = self.hall_wide - 1;
    cy = side // 2;
    room = build.room(1, 1, -8, self.long - 1, side, self.tall, variant=dice.below(3));
    build.level(room, 0);
    build.level(room, 10);
    build.doorway(room, self.enter);
    build.solid(1, 1, -8, 10, side, 0);
    stair(build, 17, 1, -8, 2, 8, 3);
    sx = self.long - 7;
    build.solid(sx, 1, -8, self.long - 1, side, 10);
    throw(
        build,
        room,
        float(sx) - 4.0,
        float(cy) + 0.5,
        -8,
        float(sx) + 3.0,
        float(cy) + 0.5,
        10,
        None,
        [sx, cy - 2, sx + 1, cy + 3],
    );
    if self.two_pads {
        throw(
            build,
            room,
            float(sx) - 4.0,
            float(side) - 3.5,
            -8,
            float(sx) + 3.0,
            float(side) - 3.5,
            10,
            None,
            [sx, side - 6, sx + 1, side - 1],
        );
    }
    hurt(build, 12.0, float(side - 3), -8.0, float(sx - 6), float(side), -6.0, 6);
    flare(build, 14.0, float(side) - 1.5, -7.0, 4.0);
    flare(build, float(sx) - 8.0, float(side) - 1.5, -7.0, 5.5);
    if self.tele {
        build.teleporter(float(self.long) - 2.5, 3.0, 10, 5.0, float(cy) + 0.5, 0, 0.0);
    } else {
        keep_box(build, room, sx, 2, sx + 1, 5, 10);
    }
    key_ambush(
        build,
        self.key,
        float(self.long) - 3.0,
        float(cy) + 0.5,
        10,
        side,
        0,
        [2, 6],
        [PROVING_FOES.pick(dice, self.danger, True), PROVING_FOES.pick(dice, self.danger)],
    );
    build.foe(float(sx) - 5.5, float(cy) - 3.0, -8, PROVING_FOES.pick(dice, self.danger), 0.0);
    build.foe(
        float(self.long) - 3.0, float(side) - 3.0, 10, PROVING_FOES.pick(dice, self.danger), 180.0
    );
    build.supply(2.5, 2.5, 0, Q3_HEALTH, "q3");
    build.supply(14.0, float(cy) + 0.5, -8, "item_armor_shard", "q3");
}

impl ProvingEnd.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Proving end" + (" (" + self.key[4:] + " door)" if self.key else "");
    self.source = Q3TOURNEY2;
    self.district = level_district(Q3TOURNEY2);
    self.long = dice.between(28, 30);
    self.wide = dice.between(18, 20);
    self.dais = dice.between(7, 8);
    self.steps = dice.chance(0.5);
    self.tall = self.dais + 24;
    self.low = -1;
    self.high = self.tall + 1;
    self.enter = Port(face=2, along=float(self.wide // 2), floor=0);
    self.leaves = [];
    visitor.place(self);
}

impl ProvingEnd.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    middle = self.wide // 2;
    py = float(middle) + 0.5;
    wall = 8;
    d = self.dais;
    hall = build.room(1, 1, 0, wall, self.wide - 1, 10, variant=dice.below(3));
    room = build.room(
        wall + 1, 1, 0, self.long - 1, self.wide - 1, self.tall, variant=dice.below(3)
    );
    build.level(room, d);
    build.doorway(hall, self.enter);
    build.widen(room, wall, middle - 2, 0, wall + 1, middle + 2, 8);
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
    dx = self.long - 7;
    build.solid(dx, 1, 0, self.long - 1, self.wide - 1, d);
    throw(
        build,
        room,
        float(dx) - 3.5,
        py - 4.0,
        0,
        float(dx) + 3.0,
        py - 4.0,
        d,
        None,
        [dx, middle - 6, dx + 1, middle - 2],
    );
    if self.steps {
        stair(build, dx - d, middle + 2, 0, 0, d, 3);
        keep_box(build, room, dx, middle + 2, dx + 1, middle + 5, d);
    }
    hurt(build, float(dx - 2), float(middle - 1), 0.0, float(dx), float(middle + 2), 2.0, 8);
    flare(build, float(dx) - 1.0, float(middle) + 0.5, 1.0, 4.0);
    build.way_out(float(self.long) - 3.5, py, d);
    door = build.touch(
        float(wall + 1), float(middle - 2), 0.0, float(wall + 3), float(middle + 2), 6.0
    );
    guards = build.waiting();
    door +>:Fires:+> guards;
    for index in range(dice.between(2, 3)) {
        build.foe(
            float(self.long) - 3.0,
            3.0 + float(index) * float(self.wide - 6) / 2.0,
            d,
            PROVING_FOES.pick(dice, self.danger, index == 0),
            180.0,
            waits=guards,
        );
    }
    for index in range(dice.between(1, 2)) {
        build.foe(
            float(wall) - 3.5,
            2.5 + float(index) * 4.0,
            0,
            PROVING_FOES.pick(dice, self.danger),
            180.0,
        );
    }
    build.foe(float(dx) - 6.5, py + 4.0, 0, PROVING_FOES.pick(dice, self.danger), 180.0);
    build.supply(2.5, 2.5, 0, Q3_HEALTH, "q3");
    build.supply(float(wall) + 3.0, float(self.wide) - 3.0, 0, Q3_HEALTH, "q3");
}

impl make_q3tourney2(name: str, key: str) -> Prefab {
    if name == "gate" {
        return ProvingGate();
    }
    if name == "ring" {
        return ProvingRing();
    }
    if name == "switchback" {
        return SwitchbackHall();
    }
    if name == "court" {
        return ProvingCourt();
    }
    if name == "shrine" {
        return TrialShrine(key=key or "key_silver");
    }
    return ProvingEnd(key=key);
}
