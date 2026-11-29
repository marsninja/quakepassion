impl ReceivingDock.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Receiving dock";
    self.source = WARE1;
    self.district = level_district(WARE1);
    self.long = dice.between(28, 32);
    self.wide = dice.between(20, 23);
    self.deck = dice.between(8, 9);
    self.tall = self.deck + dice.between(9, 11);
    self.deck_x = dice.between(self.deck + 3, self.deck + 5);
    self.deck_deep = dice.between(5, 6);
    self.by_lift = dice.chance(0.5);
    self.middle_belt = dice.chance(0.5);
    self.from_deck = dice.chance(0.65);
    self.hidden = dice.chance(0.7);
    self.low = -1;
    self.high = self.tall + 1;
    shelf = self.wide - 1 - self.deck_deep;
    self.enter = Port(face=2, along=float(dice.between(7, shelf - 4)), floor=0);
    self.leaves = [
        Port(face=0, along=float(shelf // 2 + 2), floor=0),
        Port(face=0, along=float(shelf + 2 + self.deck_deep - 5), floor=self.deck),
        Port(face=1, along=float(self.long - 6), floor=self.deck),
        Port(face=3, along=float(self.long - 4), floor=0),
    ];
    visitor.place(self);
}

impl ReceivingDock.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    shelf = self.wide - 1 - self.deck_deep;
    floor_room = build.room(
        1, 1, 0, self.long - 1, self.wide - 1, self.tall, variant=dice.below(3)
    );
    build.level(floor_room, self.deck);
    build.solid(self.deck_x, shelf, self.deck - 1, self.long - 1, self.wide - 1, self.deck);
    for x in range(self.deck_x + 4, self.long - 2, 5) {
        build.solid(x, shelf, 0, x + 1, shelf + 1, self.deck - 1);
    }
    if self.by_lift {
        lift(build, self.deck_x - 3, shelf + 1, self.deck_x, shelf + 4, 0, self.deck);
        keep_row(build, floor_room, self.deck_x, shelf + 1, self.deck, 0, 3);
    } else {
        stair(build, self.deck_x - self.deck, shelf + 1, 0, 0, self.deck, 3);
        keep_row(build, floor_room, self.deck_x, shelf + 1, self.deck, 0, 3);
    }
    belt_y = max(5, shelf // 2 - 1) if self.middle_belt else 1;
    bx0 = 7;
    bx1 = self.long - 7;
    build.solid(bx0, belt_y, 0, bx1, belt_y + 3, 2);
    belt_crates(build, dice, bx0, bx1, belt_y, 2, dice.between(2, 3));
    sparking(build, float(bx0) - 0.1, float(belt_y) + 1.5, 1.0, 2, 4.0);
    middle = int(self.enter.along);
    kept: list[list[int]] = [
        [0, middle - 3, 6, middle + 3],
        [bx0 - 2, belt_y - 1, bx1 + 2, belt_y + 4],
        [self.deck_x - self.deck - 3, shelf - 2, self.long, self.wide],
        [self.long - 7, shelf // 2 - 1, self.long, shelf // 2 + 5],
        [self.long - 8, 0, self.long, 5],
        [1, 1, 7, 5],
    ];
    for index in range(dice.between(3, 5)) {
        x = dice.between(6, self.long - 9);
        y = dice.between(2, shelf - 5);
        box = [x, y, x + 2, y + 2];
        clear = True;
        for other in kept {
            if box[0] < other[2] + 1
                and other[0] < box[2] + 1
                and box[1] < other[3] + 1
                and other[1] < box[3] + 1
            {
                clear = False;
            }
        }
        if clear {
            build.solid(x, y, 0, x + 2, y + 2, dice.between(2, 4));
            kept.append(box);
        }
    }
    build.doorway(floor_room, self.enter);
    for port in self.taken {
        build.doorway(floor_room, port);
    }
    if self.from_deck {
        press = build.push(float(self.long) - 2.5, float(self.wide - 1), float(self.deck) + 1.5, 3);
        if dice.chance(0.5) {
            both = build.tally(2, "One more switch");
            press +>:Fires:+> both;
            build.push(float(self.long) - 5.5, float(self.wide - 1), 1.5, 3) +>:Fires:+> both;
            press = both;
        }
        for port in self.taken {
            if port.floor == 0 {
                press +>:Fires:+> shutter(build, self, port);
            }
        }
        build.touch(
            float(self.long - 4),
            float(shelf // 2 - 1),
            0.0,
            float(self.long - 1),
            float(shelf // 2 + 5),
            6.0,
            True,
            "This door is opened elsewhere",
        );
    }
    auto_shutters(
        build,
        dice,
        self,
        [port for port in self.taken if not (self.from_deck and port.floor == 0)],
        0.6,
    );
    build.start(2.5, float(middle) + 0.5, 0, 0.0);
    build.supply(2.5, float(middle) - 1.5, 0, "ammo_shells", "q2");
    build.touch(1.0, 1.0, 0.0, 5.0, float(self.wide - 1), 8.0) +>:Fires:+> build.objective(
        "Find the power cubes that work the warehouse's doors"
    );
    leaving = build.touch(6.0, 1.0, 0.0, 8.0, float(shelf), 8.0);
    spots = [
        [float(self.long) - 3.5, float(shelf) + 2.5],
        [float(self.long) - 8.5, float(shelf) + 2.5],
    ];
    guards(build, leaving, spots, self.deck, WARE1_FOES.squad(dice, self.danger, 2), 270.0);
    for index in range(dice.between(2, 3)) {
        build.foe(
            float(12 + index * 5) + 0.5,
            float(shelf) - 2.5,
            0,
            WARE1_FOES.pick(dice, self.danger),
            180.0,
        );
    }
    lane = float(belt_y + 4) + 0.5;
    build.foe(
        float(bx0) + 0.5,
        lane,
        0,
        "monster_soldier_light",
        0.0,
        patrol=[[float(bx0) + 0.5, lane], [float(bx1) - 0.5, lane]],
    );
    build.supply(float(self.long) - 2.5, float(self.wide) - 2.5, self.deck, Q2_HEALTH, "q2");
    if self.hidden {
        build.solid(2, 1, 0, 6, 4, 5);
        stash(build, 3, 1, 5, 3, 0, 1, Q2_ARMOR, "q2");
    }
}

impl ConveyorHall.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Conveyor hall";
    self.source = WARE1;
    self.district = level_district(WARE1);
    self.long = dice.between(28, 32);
    self.wide = dice.between(18, 21);
    self.walk = dice.between(7, 8);
    self.tall = self.walk + dice.between(8, 9);
    self.gantry_x = dice.between(13, self.long - 12);
    self.by_lift = dice.chance(0.5);
    self.from_walk = dice.chance(0.7);
    self.low = -1;
    self.high = self.tall + 1;
    catwalk = self.wide - 5;
    self.enter = Port(face=2, along=float(dice.between(4, catwalk - 5)), floor=0);
    self.leaves = [
        Port(face=0, along=float(catwalk // 2), floor=0),
        Port(face=0, along=float(catwalk + 2), floor=self.walk),
        Port(face=3, along=float(self.gantry_x + 2), floor=self.walk),
        Port(face=3, along=float(self.long - 5), floor=0),
    ];
    visitor.place(self);
}

impl ConveyorHall.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    catwalk = self.wide - 5;
    hall = build.room(1, 1, 0, self.long - 1, self.wide - 1, self.tall, variant=dice.below(3));
    build.level(hall, self.walk);
    build.solid(1, catwalk, self.walk - 1, self.long - 1, self.wide - 1, self.walk);
    build.solid(self.gantry_x, 1, self.walk - 1, self.gantry_x + 4, catwalk, self.walk);
    belt_y = catwalk // 2 - 1;
    bx0 = 6;
    bx1 = self.long - 6;
    build.solid(bx0, belt_y, 0, bx1, belt_y + 3, 2);
    build.solid(bx0, belt_y, 5, bx1, belt_y + 3, self.walk);
    belt_crates(build, dice, bx0, bx1, belt_y, 2, dice.between(2, 3));
    sparking(build, float(bx1) + 0.1, float(belt_y) + 1.5, 1.0, 0, 5.0);
    if self.by_lift {
        lx = self.long - 6;
        lift(build, lx, catwalk - 3, lx + 3, catwalk, 0, self.walk);
        keep_row(build, hall, lx, catwalk, self.walk, 1, 3);
        top_x = lx;
    } else {
        stair(build, 2, catwalk - 3, 0, 0, self.walk, 3);
        keep_row(build, hall, 1 + self.walk, catwalk, self.walk, 1, 3);
        top_x = 1 + self.walk;
    }
    build.doorway(hall, self.enter);
    for port in self.taken {
        build.doorway(hall, port);
    }
    if self.from_walk {
        press = build.push(
            float(self.long - 8) + 0.5, float(self.wide - 1), float(self.walk) + 1.5, 3
        );
        if dice.chance(0.5) {
            both = build.tally(2, "One more switch");
            press +>:Fires:+> both;
            build.push(float(self.long - 1), 2.5, 1.5, 2) +>:Fires:+> both;
            press = both;
        }
        for port in self.taken {
            if port.floor == 0 {
                press +>:Fires:+> shutter(build, self, port);
            }
        }
        build.touch(
            float(self.long - 4),
            1.0,
            0.0,
            float(self.long - 1),
            float(catwalk - 1),
            6.0,
            True,
            "This door is opened elsewhere",
        );
    }
    auto_shutters(
        build,
        dice,
        self,
        [port for port in self.taken if not (self.from_walk and port.floor == 0)],
        0.6,
    );
    topped = build.touch(
        float(top_x),
        float(catwalk),
        float(self.walk),
        float(top_x + 3),
        float(self.wide - 1),
        float(self.walk + 6),
    );
    guards(
        build,
        topped,
        [[float(self.gantry_x) + 2.0, 3.5], [float(self.gantry_x) + 2.0, float(catwalk) - 3.5]],
        self.walk,
        WARE1_FOES.squad(dice, self.danger, 2, True),
        90.0,
    );
    for index in range(dice.between(2, 3)) {
        build.foe(
            float(bx0 + 4 + index * 6) + 0.5,
            float(belt_y) - 2.5 if index % 2 == 0 else float(belt_y) + 4.5,
            0,
            WARE1_FOES.pick(dice, self.danger),
            180.0,
        );
    }
    lane = float(belt_y) - 2.5;
    build.foe(
        3.5, lane, 0, "monster_soldier", 0.0, patrol=[[3.5, lane], [float(self.long) - 3.5, lane]]
    );
    build.foe(
        float(self.long) - 3.5,
        float(catwalk) + 2.0,
        self.walk,
        WARE1_FOES.pick(dice, self.danger),
        180.0,
    );
    build.supply(float(self.long) - 2.5, 2.5, 0, Q2_HEALTH, "q2");
    build.supply(float(self.gantry_x) + 2.0, float(belt_y) + 1.5, self.walk, "ammo_bullets", "q2");
}

impl CraneBay.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Crane bay";
    self.source = WARE1;
    self.district = level_district(WARE1);
    self.long = dice.between(26, 29);
    self.wide = dice.between(22, 25);
    self.gantry = dice.between(9, 11);
    self.tall = self.gantry + 10;
    self.pit = dice.between(3, 4);
    self.pit_long = dice.between(7, 9);
    self.by_lift = dice.chance(0.45);
    self.called = dice.chance(0.5);
    self.from_gantry = dice.chance(0.7);
    self.hidden = dice.chance(0.6);
    self.low = -self.pit - 1;
    self.high = self.tall + 1;
    cx = float(self.long // 2);
    self.enter = Port(face=2, along=float(self.wide // 2), floor=0);
    self.leaves = [
        Port(face=1, along=cx, floor=self.gantry),
        Port(face=0, along=5.0, floor=0),
        Port(face=3, along=cx, floor=self.gantry),
        Port(face=1, along=8.0, floor=0),
    ];
    visitor.place(self);
}

impl CraneBay.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    cx = self.long // 2;
    middle = self.wide // 2;
    bay = build.room(1, 1, 0, self.long - 1, self.wide - 1, self.tall, variant=dice.below(3));
    build.level(bay, self.gantry);
    px0 = 4;
    px1 = px0 + self.pit_long;
    pit = build.room(px0, 1, -self.pit, px1, 7, 0);
    build.level(pit, -self.pit);
    for step in range(self.pit - 1) {
        build.solid(px0 + step, 1, -self.pit, px0 + step + 1, 7, -step - 1);
    }
    build.supply(float(px1) - 1.5, 2.5, -self.pit, "ammo_grenades", "q2");
    build.solid(cx - 2, 1, self.gantry - 1, cx + 2, self.wide - 1, self.gantry);
    build.train(
        [2.0, 2.0, 2.0],
        [
            [float(cx - 1), 2.0, float(self.gantry + 5)],
            [float(cx - 1), float(self.wide - 4), float(self.gantry + 5)],
        ],
        60.0,
        2.0,
    );
    if self.by_lift {
        if self.called {
            build.solid(cx + 5, middle + 2, 0, cx + 6, middle + 3, 3);
            build.push(float(cx + 5) + 0.5, float(middle + 2), 1.0, 3) +>:Fires:+> called_lift(
                build, cx + 2, middle - 1, cx + 5, middle + 2, 0, self.gantry
            );
        } else {
            lift(build, cx + 2, middle - 1, cx + 5, middle + 2, 0, self.gantry);
        }
        keep_row(build, bay, cx + 1, middle - 1, self.gantry, 1, 3);
        for y in range(1, 5) {
            build.keep(bay, cx + 1, y, self.gantry);
        }
    } else {
        for step in range(self.gantry) {
            y = self.wide - 2 - step;
            build.solid(self.long - 4, y, max(0, step - 2), self.long - 1, y + 1, step + 1);
        }
        build.solid(
            self.long - 4,
            1,
            self.gantry - 1,
            self.long - 1,
            self.wide - 1 - self.gantry,
            self.gantry,
        );
        build.solid(cx + 2, 1, self.gantry - 1, self.long - 1, 4, self.gantry);
    }
    for spot in [[cx + 7, middle - 1], [cx + 5, self.wide - 7]] {
        build.solid(spot[0], spot[1], 0, spot[0] + 2, spot[1] + 2, dice.between(2, 3));
    }
    if self.hidden {
        build.solid(1, self.wide - 6, 0, 5, self.wide - 1, 5);
        stash(build, 2, self.wide - 5, 4, self.wide - 3, 0, 3, "ammo_rockets", "q2");
    }
    build.doorway(bay, self.enter);
    for port in self.taken {
        build.doorway(bay, port);
    }
    if self.from_gantry {
        build.solid(cx + 1, middle + 4, self.gantry, cx + 2, middle + 5, self.gantry + 3);
        press = build.push(float(cx + 1), float(middle) + 4.5, float(self.gantry) + 1.5, 2);
        for port in self.taken {
            if port.floor == 0 {
                press +>:Fires:+> shutter(build, self, port);
            }
        }
        build.touch(
            float(self.long - 4),
            1.0,
            0.0,
            float(self.long - 1),
            9.0,
            6.0,
            True,
            "These doors are worked from the gantry",
        );
    }
    auto_shutters(
        build,
        dice,
        self,
        [port for port in self.taken if not (self.from_gantry and port.floor == 0)],
        0.6,
    );
    under = build.touch(float(cx - 3), 1.0, 0.0, float(cx + 3), float(self.wide - 1), 6.0);
    guards(
        build,
        under,
        [[float(cx) + 0.5, 3.5], [float(cx) + 0.5, float(self.wide) - 7.5]],
        self.gantry,
        WARE1_FOES.squad(dice, self.danger, 2),
        180.0,
    );
    for index in range(dice.between(2, 3)) {
        build.foe(
            float(cx + 4 + index * 2) + 0.5,
            float(middle) + (4.5 if index % 2 == 0 else -4.5),
            0,
            WARE1_FOES.pick(dice, self.danger),
            180.0,
        );
    }
    build.foe(float(px0) + 4.5, 4.5, -self.pit, WARE1_FOES.pick(dice, self.danger, True), 0.0);
    lane = float(middle) - 3.5;
    build.foe(
        3.5, lane, 0, "monster_soldier", 0.0, patrol=[[3.5, lane], [float(self.long) - 6.5, lane]]
    );
    build.supply(float(cx) + 0.5, float(middle) + 0.5, self.gantry, Q2_ARMOR, "q2");
    build.supply(2.5, float(middle) + 1.5, 0, Q2_HEALTH, "q2");
    sparking(build, float(cx) - 2.2, float(middle) + 0.5, float(self.gantry) - 2.0, 2, 6.0);
}

impl FreightShaft.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Freight shaft";
    self.source = WARE1;
    self.district = level_district(WARE1);
    self.drop = dice.between(12, 14);
    self.long = dice.between(23, 26);
    self.wide = dice.between(18, 20);
    self.ledge = dice.between(6, 7);
    self.tall = dice.between(10, 12);
    self.winding = dice.chance(0.55);
    self.from_gallery = dice.chance(0.65);
    self.low = -self.drop - 2;
    self.high = self.tall + 1;
    gz = 9 - self.drop;
    self.enter = Port(face=2, along=float(self.wide // 2), floor=0);
    self.leaves = [
        Port(face=0, along=float(self.wide // 2), floor=-self.drop),
        Port(face=1, along=float(self.long - 5), floor=gz),
        Port(face=3, along=float(self.long - 5), floor=gz),
        Port(face=1, along=4.0, floor=0),
    ];
    visitor.place(self);
}

impl FreightShaft.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    bottom = -self.drop;
    middle = self.wide // 2;
    gz = bottom + 9;
    shaft = build.room(
        1, 1, bottom, self.long - 1, self.wide - 1, self.tall, variant=dice.below(3)
    );
    build.level(shaft, 0);
    build.level(shaft, gz);
    ex = 1 + self.ledge;
    build.solid(1, 1, bottom, ex, self.wide - 1, 0);
    ey = middle - 2;
    build.widen(shaft, ex, ey, bottom - 1, ex + 4, ey + 4, bottom);
    car = build.train(
        [4.0, 4.0, 1.0],
        [[float(ex), float(ey), -1.0], [float(ex), float(ey), float(bottom - 1)]],
        90.0,
        3.0,
        True,
    );
    build.solid(ex - 1, ey - 3, 0, ex, ey - 1, 4);
    build.push(float(ex - 1), float(ey) - 2.0, 1.5, 2) +>:Fires:+> car;
    keep_row(build, shaft, ex - 1, ey, 0, 0, 4);
    gx = self.long - 5;
    arm = ex + (0 - gz) if self.winding else ex;
    build.solid(arm, 1, gz - 1, self.long - 1, 4, gz);
    build.solid(ex + 6, self.wide - 4, gz - 1, self.long - 1, self.wide - 1, gz);
    build.solid(gx, 4, gz - 1, self.long - 1, self.wide - 4, gz);
    for step in range(9) {
        y = 4 + step;
        build.solid(gx - 3, y, bottom, gx, y + 1, gz - step);
    }
    if self.winding {
        for step in range(0 - gz) {
            top = -step - 1;
            build.solid(ex + step, 1, max(bottom, top - 3), ex + step + 1, 4, top);
        }
    } else {
        lift(build, ex, self.wide - 6, ex + 3, self.wide - 3, bottom, 0);
        keep_row(build, shaft, ex - 1, self.wide - 6, 0, 0, 3);
        for y in range(2, 6) {
            build.keep(shaft, ex - 1, y, 0);
        }
    }
    build.doorway(shaft, self.enter);
    for port in self.taken {
        build.doorway(shaft, port);
    }
    if self.from_gallery {
        press = build.push(float(self.long - 1), float(middle) + 0.5, float(gz) + 1.5, 2);
        for port in self.taken {
            if port.floor == bottom {
                press +>:Fires:+> shutter(build, self, port);
            }
        }
    }
    auto_shutters(
        build,
        dice,
        self,
        [port for port in self.taken if not (self.from_gallery and port.floor == bottom)],
        0.6,
    );
    landed = build.touch(
        float(ex), 1.0, float(bottom), float(gx - 3), float(self.wide - 1), float(bottom + 4)
    );
    guards(
        build,
        landed,
        [[float(gx) - 5.5, float(middle) + 3.5], [float(gx) - 7.5, float(middle) - 3.5]],
        bottom,
        ["monster_berserk", WARE1_FOES.pick(dice, self.danger)],
        180.0,
    );
    build.foe(
        float(self.long) - 2.5,
        float(middle) + 0.5,
        gz,
        WARE1_FOES.pick(dice, self.danger, True),
        180.0,
    );
    build.foe(
        float(self.long) - 2.5,
        2.5,
        gz,
        "monster_soldier",
        90.0,
        patrol=[[float(self.long) - 2.5, 2.5], [float(self.long) - 2.5, float(self.wide) - 2.5]],
    );
    build.supply(2.5, 2.5, 0, "ammo_bullets", "q2");
    build.supply(float(gx) - 5.5, float(self.wide) - 3.5, bottom, Q2_HEALTH, "q2");
    sparking(build, float(ex) + 5.0, float(self.wide) - 1.2, float(bottom) + 3.0, 3, 4.5);
}

impl TrackPit.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Track pit";
    self.source = WARE1;
    self.district = level_district(WARE1);
    self.near = dice.between(8, 9);
    self.span = dice.between(7, 9);
    self.far = dice.between(7, 9);
    self.deep = dice.between(5, 6);
    self.walk = dice.between(8, 9);
    self.tall = self.walk + 8;
    self.booth = dice.chance(0.5);
    self.long = 1 + self.near + self.span + self.far + 1;
    self.wide = self.walk + 11;
    self.low = -self.deep - 1;
    self.high = self.tall + 1;
    self.enter = Port(face=2, along=4.0, floor=0);
    self.leaves = [
        Port(face=0, along=4.0, floor=0),
        Port(face=0, along=float(self.wide - 3), floor=self.walk),
        Port(face=3, along=float(self.long - 4), floor=0),
    ];
    visitor.place(self);
}

impl TrackPit.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    room = build.room(1, 1, 0, self.long - 1, self.wide - 1, self.tall, variant=dice.below(3));
    build.level(room, self.walk);
    cut = 1 + self.near;
    land = cut + self.span;
    pit = build.room(cut, 1, -self.deep, land, self.wide - 1, 0);
    build.level(pit, -self.deep);
    for step in range(self.deep) {
        y = self.wide - 2 - step;
        build.solid(cut, y, -self.deep, cut + 3, y + 1, -self.deep + step + 1);
    }
    for index in range(dice.between(1, 2)) {
        x = cut + 4 + index * 3;
        if x + 2 <= land {
            y0 = 7.0;
            y1 = float(self.wide - 3);
            stops = [[float(x), y0, float(-self.deep)], [float(x), y1, float(-self.deep)]]
                if index % 2 == 0
                else [[float(x), y1, float(-self.deep)], [float(x), y0, float(-self.deep)]];
            build.train([2.0, 2.0, 1.0], stops, float(dice.between(70, 110)), 1.0);
        }
    }
    for index in range(2) {
        sparking(
            build,
            float(cut + 4 + index * 2) + 0.5,
            float(self.wide) - 1.2,
            float(-self.deep) + 1.0,
            3,
            3.0 + float(index) * 1.5,
        );
    }
    lane = 1;
    bridge = build.drawn(float(cut), float(lane), float(land), float(lane + 4), 0, self.deep + 1);
    for across in range(4) {
        build.keep(room, cut - 1, lane + across, 0);
        build.keep(room, land, lane + across, 0);
    }
    build.touch(
        float(cut - 3),
        1.0,
        0.0,
        float(cut - 1),
        7.0,
        6.0,
        True,
        "The bridge is worked from elsewhere",
    );
    cw = self.wide - 4;
    stair(build, 2, 7, 0, 1, self.walk, 3);
    build.solid(1, cw, self.walk - 1, self.long - 1, self.wide - 1, self.walk);
    build.solid(land, cw - 1, self.walk - 1, self.long - 1, cw, self.walk);
    for x in range(land + 1, land + 4) {
        build.keep(room, x, cw - 1, self.walk);
    }
    if self.booth {
        build.push(1.0, float(self.wide) - 2.5, float(self.walk) + 1.5, 0) +>:Fires:+> bridge;
    } else {
        build.push(float(self.long - 1), 8.5, 6.0, 2, True) +>:Fires:+> bridge;
    }
    build.doorway(room, self.enter);
    for port in self.taken {
        build.doorway(room, port);
    }
    auto_shutters(build, dice, self, self.taken, 0.6);
    over = build.touch(float(land), 1.0, 0.0, float(land + 2), float(lane + 4), 6.0);
    charges(
        build,
        over,
        [
            [float(cut) + 4.5, 7.5, -2.0],
            [float(cut) + 5.5, float(self.wide) - 6.5, -2.0],
            [float(land) - 1.5, 9.5, -2.0],
        ],
        0.3,
    );
    guards(
        build,
        over,
        [[float(self.long) - 3.5, 2.5], [float(self.long) - 3.5, 9.5]],
        0,
        WARE1_FOES.squad(dice, self.danger, 2, True),
        180.0,
    );
    build.foe(
        float(cut + 3) + 0.5,
        float(cw) + 1.5,
        self.walk,
        WARE1_FOES.pick(dice, self.danger),
        0.0,
        patrol=[[float(cut) - 0.5, float(cw) + 1.5], [float(self.long) - 3.5, float(cw) + 1.5]],
    );
    build.foe(float(land) + 3.5, 8.5, 0, WARE1_FOES.pick(dice, self.danger), 180.0);
    build.supply(2.5, float(self.wide) - 2.5, 0, Q2_HEALTH, "q2");
    build.supply(float(cut) + 1.5, 8.5, -self.deep, "ammo_cells", "q2");
}

impl CubeVault.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Cube vault (" + ("gold" if self.key == "key_gold" else "silver") + ")";
    self.source = WARE1;
    self.district = level_district(WARE1);
    self.long = dice.between(22, 25);
    self.wide = dice.between(24, 26);
    self.tower = dice.between(6, 7);
    self.tall = self.tower + dice.between(8, 10);
    self.reach = dice.below(3);
    self.low = -1;
    self.high = self.tall + 1;
    self.enter = Port(face=2, along=float((self.wide + 4) // 2), floor=0);
    self.leaves = [];
    visitor.place(self);
}

impl CubeVault.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    side = 4;
    middle = (self.wide + 4) // 2;
    vault = build.room(
        1, side + 1, 0, self.long - 1, self.wide - 1, self.tall, variant=dice.below(3)
    );
    build.level(vault, self.tower);
    build.doorway(vault, self.enter);
    tx0 = self.long - 11;
    tx1 = self.long - 6;
    ty0 = middle - 2;
    ty1 = middle + 3;
    build.solid(tx0, ty0, 0, tx1, ty1, self.tower);
    if self.reach == 0 {
        build.push(float(tx0) - 1.5, float(ty0), 1.0, 3) +>:Fires:+> called_lift(
            build, tx0 - 3, ty0 + 1, tx0, ty0 + 4, 0, self.tower
        );
        build.solid(tx0 - 2, ty0, 0, tx0 - 1, ty0 + 1, 3);
        keep_row(build, vault, tx0, ty0 + 1, self.tower, 0, 3);
    } elif self.reach == 1 {
        low = self.tower - 3;
        build.solid(tx0 - 3, ty0 - 3, 0, tx1, ty0, low);
        stair(build, tx0 - 3 - low, ty0 - 3, 0, 0, low, 3);
        for step in range(3) {
            build.solid(tx1 - 3 + step, ty0 - 3, 0, tx1 - 2 + step, ty0, low + step + 1);
        }
    } else {
        gy = self.wide - 5;
        build.solid(4, gy, self.tower - 1, tx1, self.wide - 1, self.tower);
        build.solid(tx0, ty1, self.tower - 1, tx0 + 3, gy, self.tower);
        stair(build, 4, gy - 3, 0, 0, self.tower, 3);
    }
    cube = key_cue(build, self.key, float(tx0 + tx1) * 0.5, float(ty0 + ty1) * 0.5, self.tower);
    late = build.delay(2.0);
    cube +>:Fires:+> late;
    charges(
        build,
        late,
        [
            [float(tx0) - 1.5, float(ty0) - 1.5, 1.0],
            [float(tx1) + 1.5, float(ty1) + 1.5, 1.0],
            [float(tx1) + 1.5, float(ty0) - 1.5, 1.0],
            [float(tx0) - 1.5, float(ty1) + 1.5, 1.0],
        ],
        0.25,
    );
    late +>:Fires:+> build.sparks(float(self.long) - 1.2, float(middle) + 0.5, 4.0, 2);
    cube +>:Fires:+> build.objective("Power cube taken. The alarm is up: get out");
    closets(
        build,
        late,
        [3, tx0 - 4] if dice.chance(0.5) else [3, 7, 11],
        side,
        -1,
        0,
        WARE1_FOES.squad(dice, self.danger, 3, True),
        90.0,
    );
    guards(
        build,
        late,
        [[3.5, float(self.wide) - 3.5], [float(self.long) - 2.5, float(side) + 2.5]],
        0,
        WARE1_FOES.squad(dice, self.danger, 2),
        0.0,
    );
    build.foe(float(tx0) - 1.5, float(side) + 2.5, 0, WARE1_FOES.pick(dice, self.danger), 0.0);
    build.foe(
        float(self.long) - 3.5,
        float(middle) + 0.5,
        0,
        "monster_soldier",
        90.0,
        patrol=[
            [float(self.long) - 3.5, float(side) + 3.5],
            [float(self.long) - 3.5, float(self.wide) - 4.5],
        ],
    );
    build.supply(2.5, float(middle) + 3.5, 0, Q2_HEALTH, "q2");
    sparking(build, float(tx0) - 0.2, float(ty0) + 0.5, 2.0, 2, 5.0);
}

impl LoadingBay.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Loading bay" + (" (" + self.key[4:] + " door)" if self.key else "");
    self.source = WARE1;
    self.district = level_district(WARE1);
    self.long = dice.between(26, 28);
    self.wide = dice.between(17, 19);
    self.dock = dice.between(4, 6);
    self.tall = self.dock + dice.between(11, 13);
    self.by_lift = dice.chance(0.4);
    self.low = -1;
    self.high = self.tall + 1;
    self.enter = Port(face=2, along=float(self.wide // 2), floor=0);
    self.leaves = [];
    visitor.place(self);
}

impl LoadingBay.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    middle = self.wide // 2;
    wall = 8;
    bay = gate_pair(build, dice, self.enter, self.long, self.wide, wall, 0, self.tall, self.key);
    build.level(bay, self.dock);
    dx = self.long - 8;
    build.solid(dx, 1, 0, self.long - 1, self.wide - 1, self.dock);
    build.solid(self.long - 3, 1, self.dock, self.long - 1, self.wide - 1, self.dock + 2);
    belt_crates(build, dice, 2, self.wide - 2, self.long - 3, self.dock + 2, 2, False);
    if self.by_lift {
        build.push(float(dx - 4) - 0.5, 1.0, 1.0, 1) +>:Fires:+> called_lift(
            build, dx - 3, 2, dx, 5, 0, self.dock
        );
        keep_row(build, bay, dx, 2, self.dock, 0, 3);
    } else {
        stair(build, dx - self.dock, 2, 0, 0, self.dock, 3);
        keep_row(build, bay, dx, 2, self.dock, 0, 3);
    }
    build.way_out(float(dx) + 2.5, float(middle) + 1.0, self.dock);
    build.solid(wall + 4, self.wide - 6, 0, wall + 6, self.wide - 4, dice.between(2, 3));
    build.solid(wall + 9, 8, 0, wall + 11, 10, dice.between(2, 4));
    come_in = build.touch(
        float(wall + 1), float(middle - 2), 0.0, float(wall + 3), float(middle + 2), 6.0
    );
    guards(
        build,
        come_in,
        [[float(dx) - 2.5, float(self.wide) - 3.5], [float(dx) - 2.5, float(self.wide) - 6.5]],
        0,
        WARE1_FOES.squad(dice, self.danger, 2, True),
        180.0,
    );
    on_dock = build.touch(
        float(dx), 1.0, float(self.dock), float(dx + 2), float(self.wide - 1), float(self.dock + 6)
    );
    charges(
        build,
        on_dock,
        [[float(wall) + 2.5, 2.5, 2.0], [float(wall) + 2.5, float(self.wide) - 2.5, 2.0]],
        0.4,
    );
    for index in range(dice.between(2, 3)) {
        build.foe(
            float(wall) - 3.5,
            2.5 + float(index) * 4.0,
            0,
            WARE1_FOES.pick(dice, self.danger, index == 0),
            180.0,
        );
    }
    build.foe(
        float(dx) + 4.5,
        3.5,
        self.dock,
        WARE1_FOES.pick(dice, self.danger),
        180.0,
        patrol=[[float(dx) + 4.5, 3.5], [float(dx) + 4.5, float(self.wide) - 4.5]],
    );
    build.supply(2.5, 2.5, 0, Q2_HEALTH, "q2");
}

impl make_ware1(name: str, key: str) -> Prefab {
    if name == "dock" {
        return ReceivingDock();
    }
    if name == "conveyor" {
        return ConveyorHall();
    }
    if name == "crane" {
        return CraneBay();
    }
    if name == "shaft" {
        return FreightShaft();
    }
    if name == "tracks" {
        return TrackPit();
    }
    if name == "vault" {
        return CubeVault(key=key or "key_silver");
    }
    return LoadingBay(key=key);
}
