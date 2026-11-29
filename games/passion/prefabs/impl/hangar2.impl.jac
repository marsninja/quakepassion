impl FanHall.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Fan hall";
    self.source = HANGAR2;
    self.district = level_district(HANGAR2);
    self.winding = dice.chance(0.5);
    self.long = dice.between(30, 32);
    self.wide = dice.between(19, 22);
    self.booth = dice.between(6, 7);
    self.tall = self.booth + dice.between(10, 12);
    self.drop = dice.between(12, 14);
    self.low = -2 * self.drop - 1;
    self.high = self.tall + 1;
    middle = float(self.wide // 2);
    self.enter = Port(face=2, along=middle, floor=0);
    if self.winding {
        self.pit_x = self.long - 12;
        bottom = Port(face=3, along=float(self.pit_x + 4), floor=-self.drop);
    } else {
        self.well = dice.between(5, 6);
        self.pit_x = self.long - 1 - self.well;
        self.well_y = dice.between(2, self.wide - 7 - self.well);
        bottom = Port(face=0, along=float(self.well_y) + float(self.well) * 0.5, floor=-self.drop);
    }
    bx0 = 3 + self.booth;
    self.leaves = [bottom, Port(face=1, along=float((bx0 + self.long - 1) // 2), floor=self.booth)];
    visitor.place(self);
}

impl FanHall.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    middle = self.wide // 2;
    hall = build.room(1, 1, 0, self.long - 1, self.wide - 1, self.tall, variant=dice.below(3));
    build.level(hall, self.booth);
    by0 = self.wide - 6;
    bx0 = 3 + self.booth;
    deck(build, bx0, by0, self.long - 1, self.wide - 1, self.booth);
    stair(build, 3, self.wide - 4, 0, 0, self.booth, 3);
    keep_box(build, hall, bx0, self.wide - 4, bx0 + 1, self.wide - 1, self.booth);
    below = hall;
    if self.winding {
        px0 = self.pit_x;
        px1 = self.long - 1;
        below = build.room(px0, 1, -self.drop, px1, 12, 0);
        build.level(below, -self.drop);
        lap = len(ring_path(px0, 1, px1, 12, 3));
        spiral(build, px0, 1, px1, 12, -self.drop, self.drop, 3, 3, (25 - self.drop) % lap);
        keep_box(build, hall, px0 - 1, 8, px0 + 3, 12, 0);
    } else {
        wx = self.pit_x;
        below = build.room(wx, self.well_y, -self.drop, wx + self.well, self.well_y + self.well, 0);
        build.level(below, -self.drop);
        keep_box(build, hall, wx - 1, self.well_y - 1, wx, self.well_y + self.well + 1, 0);
        keep_box(build, hall, wx, self.well_y - 1, self.long - 1, self.well_y, 0);
        keep_box(
            build, hall, wx, self.well_y + self.well, self.long - 1, self.well_y + self.well + 1, 0
        );
        sunk = build.sinking(
            float(wx),
            float(self.well_y),
            float(wx + self.well),
            float(self.well_y + self.well),
            0,
            self.drop,
        );
        press = build.push(
            float(self.long - 1), float(self.well_y) + float(self.well) * 0.5, 2.5, 2
        );
        press +>:Fires:+> sunk;
        build.touch(
            float(wx - 2),
            float(self.well_y),
            0.0,
            float(wx),
            float(self.well_y + self.well),
            6.0,
            True,
            "The lift is worked from the far wall",
        );
    }
    build.doorway(hall, self.enter);
    for port in self.taken {
        if port.floor < 0 {
            build.doorway(below, port);
        } else {
            build.doorway(hall, port);
        }
    }
    build.start(2.5, float(middle) + 0.5, 0, 0.0);
    build.supply(2.5, float(middle) - 1.5, 0, "ammo_shells", "q2");
    build.touch(1.0, 1.0, 0.0, 5.0, float(self.wide - 1), 8.0) +>:Fires:+> build.objective(
        "Locate hangar control. Shut down the turbine on the way"
    );
    broken = stash(build, 5, 1, 0, 1, Q2_ARMOR);
    broken +>:Fires:+> build.explosion(7.0, 5.5, 2.0);
    late = build.delay(1.5);
    broken +>:Fires:+> late;
    late +>:Fires:+> build.sparks(7.0, 5.2, 3.0, 1);
    sparking(
        build, float(self.long) - 1.2, float(self.wide) - 3.5, float(self.booth) + 1.5, 2, 4.0
    );
    halfway = build.touch(
        float(self.long // 2 - 1), 1.0, 0.0, float(self.long // 2 + 1), float(by0), 8.0
    );
    squad(
        build,
        halfway,
        [
            [float(self.long) - 5.5, float(self.wide) - 3.5, float(self.booth)],
            [float(bx0) + 4.5, float(self.wide) - 2.5, float(self.booth)],
        ],
        [HANGAR2_FOES.pick(dice, self.danger), "monster_gunner"],
        270.0,
    );
    rounds(
        build,
        "monster_gunner",
        [
            [10.5, float(middle) - 1.5],
            [float(self.pit_x) - 2.5, float(middle) - 1.5],
            [float(self.pit_x) - 2.5, float(by0) - 1.5],
            [10.5, float(by0) - 1.5],
        ],
        0,
    );
    for index in range(dice.between(1, 2)) {
        build.foe(
            float(self.pit_x) - 3.5,
            3.5 + float(index) * 4.0,
            0,
            HANGAR2_FOES.pick(dice, self.danger),
            180.0,
        );
    }
    build.foe(float(self.long // 2) + 0.5, float(middle) + 0.5, 6, "monster_hover", 180.0);
    if self.winding {
        build.foe(
            float(self.pit_x) + 5.5,
            5.5,
            -self.drop,
            HANGAR2_FOES.pick(dice, self.danger, True),
            90.0,
        );
        build.supply(float(self.pit_x) + 5.5, 6.5, -self.drop, Q2_HEALTH, "q2");
    } else {
        build.supply(float(self.pit_x) - 2.5, float(self.well_y) + 1.5, 0, Q2_HEALTH, "q2");
    }
    build.supply(float(self.long) - 3.5, float(self.wide) - 2.5, self.booth, "ammo_bullets", "q2");
}

impl BlastPens.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Blast pens";
    self.source = HANGAR2;
    self.district = level_district(HANGAR2);
    self.long = dice.between(28, 31);
    self.side = dice.between(17, 19);
    self.wide = self.side + 5;
    self.mez = dice.between(6, 7);
    self.tall = self.mez + dice.between(9, 10);
    self.catwalk = dice.chance(0.6);
    self.walk_x = dice.between(self.mez + 9, self.long - 9);
    self.low = -7;
    self.high = self.tall + 1;
    self.enter = Port(face=2, along=float(self.side // 2 + 2), floor=0);
    self.leaves = [
        Port(face=0, along=float(self.side // 2 + 2), floor=0),
        Port(face=1, along=float(self.walk_x + 2), floor=self.mez),
        Port(face=3, along=float(self.long - 5), floor=self.mez),
    ];
    visitor.place(self);
}

impl BlastPens.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    side = self.side;
    hall = build.room(1, 1, 0, self.long - 1, side, self.tall, variant=dice.below(3));
    build.level(hall, self.mez);
    mx0 = 4 + self.mez;
    deck(build, mx0, 1, self.long - 1, 6, self.mez);
    stair(build, 4, 1, 0, 0, self.mez, 3);
    keep_box(build, hall, mx0, 1, mx0 + 1, 4, self.mez);
    build.solid(mx0, 1, 0, mx0 + 1, 6, self.mez - 1);
    build.solid(mx0, 5, 0, self.long - 1, 6, self.mez - 1);
    bay = build.room(mx0 + 1, 1, 0, self.long - 1, 5, self.mez - 1);
    wall_x = (mx0 + self.long) // 2;
    build.widen(bay, wall_x, 5, 0, wall_x + 3, 6, 4);
    blast = build.breakable(float(wall_x), 5.0, 0.0, float(wall_x + 3), 6.0, 4.0, 40);
    shelving(build, 8, 7, self.long - 6, 10, 0, 6, 2);
    wx = self.walk_x;
    if self.catwalk {
        deck(build, wx, 6, wx + 4, side, self.mez);
        keep_box(build, hall, wx, 5, wx + 4, 6, self.mez);
    } else {
        deck(build, wx - 2, side - 4, wx + 6, side, self.mez);
        lift(build, wx, side - 7, wx + 3, side - 4, 0, self.mez);
        keep_box(build, hall, wx, side - 4, wx + 3, side - 3, self.mez);
    }
    build.widen(hall, wx, side, self.mez, wx + 4, self.wide - 2, self.mez + 8);
    spots: list[int] = [];
    for at in [6, 11, self.long - 9, self.long - 5] {
        if (at + 3 < wx - 2 or at > wx + 6)
            and len(spots) < 2
            and (not spots or at >= spots[-1] + 4)
            and at + 3 <= self.long - 1
        {
            spots.append(at);
        }
    }
    cross = build.touch(
        float(self.long // 2 - 1), 6.0, 0.0, float(self.long // 2 + 1), float(side), 8.0
    );
    doors: list[dict[str, str]] = [];
    brutes = build.waiting();
    cross +>:Fires:+> brutes;
    for at in spots {
        pen = build.room(at, side + 1, 0, at + 3, side + 4, 7);
        build.widen(pen, at, side, 0, at + 3, side + 1, 6);
        fields = {"wait": "-1"};
        build.rising_door(float(at), float(side), 0.0, float(at + 3), float(side + 1), 6.0, fields);
        doors.append(fields);
        build.foe(float(at) + 1.5, float(side) + 2.5, 0, "monster_berserk", 270.0, waits=brutes);
    }
    cross +>:Fires:+> build.cue(doors, "pens");
    count = build.tally(len(spots), "");
    brutes +>:Fires:+> count;
    count +>:Fires:+> blast;
    blast_chain(
        build,
        count,
        [
            [float(wall_x) - 2.0, 6.5, 1.0],
            [float(wall_x) + 1.5, 6.5, 2.0],
            [float(wall_x) + 5.0, 6.5, 1.0],
        ],
        0.3,
    );
    squad(
        build,
        count,
        [[float(wall_x) - 3.5, 3.0, 0.0], [float(wall_x) + 5.5, 3.0, 0.0]],
        ["monster_hover"],
        90.0,
    );
    build.supply(float(self.long) - 3.5, 3.0, 0, Q2_ARMOR, "q2");
    build.supply(float(mx0) + 2.5, 3.0, 0, "ammo_cells", "q2");
    build.doorway(hall, self.enter);
    for port in self.taken {
        build.doorway(hall, port);
    }
    top = build.touch(
        float(mx0 - 2), 1.0, float(self.mez), float(mx0 + 1), 4.0, float(self.mez + 6)
    );
    squad(
        build,
        top,
        [[float(self.long) - 4.5, 3.5, float(self.mez)]],
        [HANGAR2_FOES.pick(dice, self.danger, True)],
        180.0,
    );
    rounds(
        build,
        "monster_gunner",
        [
            [4.5, 8.5],
            [float(self.long) - 3.5, 8.5],
            [float(self.long) - 3.5, float(side) - 2.5],
            [4.5, float(side) - 2.5],
        ],
        0,
    );
    build.foe(float(mx0) + 6.5, 3.5, self.mez, HANGAR2_FOES.pick(dice, self.danger), 0.0);
    build.foe(
        float(self.long) - 4.5,
        float(side) - 3.5,
        0,
        HANGAR2_FOES.pick(dice, self.danger, True),
        180.0,
    );
    build.supply(2.5, 2.5, 0, Q2_HEALTH, "q2");
    sparking(build, float(self.long) - 1.2, float(side) - 6.5, 3.0, 2, 5.0);
}

impl TurbineShaft.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Turbine shaft";
    self.source = HANGAR2;
    self.district = level_district(HANGAR2);
    self.long = dice.between(20, 22);
    self.wide = dice.between(20, 22);
    self.top = dice.between(11, 12);
    self.tall = self.top + dice.between(38, 42);
    self.updraft = dice.chance(0.6);
    self.hub_x = dice.between(5, self.long - 15);
    self.low = -9;
    self.high = self.tall + 1;
    middle = float(self.wide // 2);
    self.enter = Port(face=2, along=middle, floor=0);
    self.leaves = [
        Port(face=0, along=middle, floor=0),
        Port(face=1, along=float(self.long // 2 + 2), floor=self.top),
        Port(face=3, along=float(self.long // 2 + 2), floor=self.top),
    ];
    visitor.place(self);
}

impl TurbineShaft.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    middle = self.wide // 2;
    shaft = build.room(1, 1, 0, self.long - 1, self.wide - 1, self.tall, variant=dice.below(3));
    build.level(shaft, self.top);
    gx = self.long - 5;
    deck(build, 6, 1, self.long - 1, 5, self.top);
    deck(build, 6, self.wide - 5, self.long - 1, self.wide - 1, self.top);
    deck(build, gx, 5, self.long - 1, self.wide - 5, self.top);
    hx = self.hub_x;
    build.solid(hx, middle - 2, 0, hx + 4, middle + 2, 2);
    build.solid(hx + 1, middle - 1, 2, hx + 3, middle + 1, self.tall);
    keep_box(build, shaft, gx, middle - 2, gx + 1, middle + 2, self.top);
    shelving(build, 7, 1, gx - 1, 5, 0, 8, 0);
    if self.updraft {
        build.jump_pad(float(gx) - 3.0, float(middle), 0, float(gx) + 1.0, float(middle), self.top);
        build.touch(
            float(gx - 6),
            float(middle - 2),
            0.0,
            float(gx - 4),
            float(middle + 2),
            6.0,
            True,
            "The turbine's updraft carries you up",
        );
    } else {
        lift(build, gx - 3, middle - 1, gx, middle + 2, 0, self.top);
    }
    build.doorway(shaft, self.enter);
    for port in self.taken {
        build.doorway(shaft, port);
    }
    press = build.push(float(self.long - 1), float(middle) + 3.5, float(self.top) + 1.5, 2);
    for port in self.taken {
        if port.floor == 0 and port.face == 0 {
            held_door(build, self, port, press);
        }
    }
    press +>:Fires:+> build.objective("Turbine shut down. Make for the lower works");
    blast_chain(
        build,
        press,
        [
            [float(hx) + 2.0, float(middle) - 2.5, 3.0],
            [float(hx) + 2.0, float(middle) + 2.5, 6.0],
            [float(hx) + 2.0, float(middle) - 1.5, float(self.top)],
        ],
        0.4,
    );
    squad(
        build,
        press,
        [
            [float(hx) + 2.0, float(middle) - 5.0, float(self.top - 3)],
            [float(hx) + 2.0, float(middle) + 5.0, float(self.top - 3)],
        ],
        ["monster_hover"],
        0.0,
    );
    sparking(build, float(hx) + 4.2, float(middle) + 0.5, 1.0, 0, 2.5);
    beamed(
        build,
        press,
        2,
        2,
        -8,
        HANGAR2_FOES.pick(dice, self.danger, True),
        float(gx) - 6.5,
        float(middle) + 5.5,
        0,
        0.0,
    );
    landing = build.touch(
        float(gx),
        float(middle - 3),
        float(self.top),
        float(self.long - 1),
        float(middle + 3),
        float(self.top + 6),
    );
    squad(
        build,
        landing,
        [
            [float(self.long) - 6.5, 3.0, float(self.top)],
            [float(self.long) - 6.5, float(self.wide) - 3.0, float(self.top)],
        ],
        [HANGAR2_FOES.pick(dice, self.danger), "monster_gunner"],
        0.0,
    );
    rounds(
        build,
        "monster_gunner",
        [
            [8.5, 3.0],
            [float(self.long) - 3.0, 3.0],
            [float(self.long) - 3.0, float(self.wide) - 3.0],
            [8.5, float(self.wide) - 3.0],
        ],
        self.top,
    );
    build.foe(float(hx) + 2.0, float(middle) + 4.5, 8, "monster_hover", 0.0);
    for index in range(dice.between(1, 2)) {
        build.foe(
            float(gx) - 2.5,
            float(self.wide) - 3.5 - float(index) * 3.0,
            0,
            HANGAR2_FOES.pick(dice, self.danger, index == 0),
            180.0,
        );
    }
    build.supply(3.0, 3.0, 0, Q2_HEALTH, "q2");
    build.supply(float(self.long) - 3.0, float(self.wide) - 3.0, self.top, "ammo_bullets", "q2");
}

impl LowerWorks.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Lower works";
    self.source = HANGAR2;
    self.district = level_district(HANGAR2);
    self.long = dice.between(29, 32);
    self.wide = dice.between(28, 30);
    self.walk = dice.between(6, 7);
    self.deep = 11;
    self.tall = self.walk + 11;
    self.foot_x = dice.between(14, self.long - 15);
    if dice.chance(0.4) {
        self.walks = [
            dice.between(9, self.foot_x - 4),
            dice.between(self.foot_x + 5, self.long - 10),
        ];
    } elif dice.chance(0.5) {
        self.walks = [dice.between(9, self.foot_x - 4)];
    } else {
        self.walks = [dice.between(self.foot_x + 5, self.long - 10)];
    }
    self.nook = dice.chance(0.7);
    self.low = -12;
    self.high = self.tall + 1;
    middle = self.wide // 2;
    self.enter = Port(face=2, along=float(middle - 5), floor=0);
    self.leaves = [
        Port(face=0, along=float(middle - 5), floor=0),
        Port(face=0, along=float(middle + 6), floor=self.walk),
        Port(face=1, along=float(self.long // 2 + 3), floor=self.walk),
        Port(face=3, along=float(self.long // 2 + 3), floor=self.walk),
    ];
    visitor.place(self);
}

impl LowerWorks.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    middle = self.wide // 2;
    ty0 = middle - 6;
    ty1 = middle + 6;
    hall = build.room(1, 1, 0, self.long - 1, self.wide - 1, self.tall, variant=dice.below(3));
    build.level(hall, self.walk);
    fx = self.foot_x;
    shelving(build, 6, ty0, fx, ty1, 0, self.deep, 3);
    shelving(build, fx + 3, ty0, self.long - 6, ty1, 0, self.deep, 1);
    build.solid(fx, middle, 0, fx + 3, middle + 1, 1);
    build.solid(1, middle, 0, 6, middle + 1, 1);
    build.solid(self.long - 6, middle, 0, self.long - 1, middle + 1, 1);
    if self.nook {
        nx = fx + 6;
        build.room(nx, ty0 - 3, -self.deep, nx + 3, ty0, -self.deep + 3);
        for x in range(nx, nx + 3) {
            for y in range(ty0 - 3, ty0) {
                for z in range(-self.deep, -self.deep + 3) {
                    build.liquid(x, y, z, 2);
                }
            }
        }
        build.secret(
            float(nx),
            float(ty0 - 3),
            float(-self.deep),
            float(nx + 3),
            float(ty0 - 1),
            float(-self.deep + 3),
        );
        build.supply(float(nx) + 1.5, float(ty0) - 2.0, -self.deep, Q2_ARMOR, "q2");
    }
    deck(build, 8, 1, self.long - 1, 4, self.walk);
    deck(build, 8, self.wide - 4, self.long - 1, self.wide - 1, self.walk);
    stair(build, 8 - self.walk, 1, 0, 0, self.walk, 3);
    keep_box(build, hall, 8, 1, 9, 4, self.walk);
    for wx in self.walks {
        deck(build, wx, 4, wx + 3, self.wide - 4, self.walk);
        keep_box(build, hall, wx, 3, wx + 3, 4, self.walk);
        keep_box(build, hall, wx, self.wide - 4, wx + 3, self.wide - 3, self.walk);
    }
    dx = self.long - 4;
    build.solid(dx, ty1, 0, self.long - 1, self.wide - 4, self.walk);
    keep_box(build, hall, dx, ty1, dx + 1, ty1 + 3, self.walk);
    steps = build.rising_steps(dx - self.walk, ty1, 0, 0, self.walk, 3);
    raised = build.push(float(dx), float(self.wide) - 4.5, 1.5, 2);
    raised +>:Fires:+> steps;
    build.doorway(hall, self.enter);
    for port in self.taken {
        build.doorway(hall, port);
    }
    rail = float(self.walk + 4);
    build.train(
        [2.0, 2.0, 2.0],
        [[9.0, float(middle) - 1.0, rail], [float(self.long) - 11.0, float(middle) - 1.0, rail]],
        60.0,
        2.0,
    );
    build.train(
        [2.0, 2.0, 2.0],
        [[float(self.long) - 11.0, float(middle) + 1.5, rail], [9.0, float(middle) + 1.5, rail]],
        60.0,
        2.0,
    );
    for wx in self.walks {
        over = build.touch(
            float(wx), float(ty0), float(self.walk), float(wx + 3), float(ty1), float(self.walk + 6)
        );
        blast_chain(
            build,
            over,
            [
                [float(wx) - 3.0, float(ty0) - 0.5, 1.0],
                [float(wx) + 1.5, float(ty1) + 0.5, 1.0],
                [float(wx) + 6.0, float(ty0) - 0.5, 1.0],
                [float(wx) + 1.5, float(middle), -1.0],
            ],
            0.25,
        );
    }
    come_in = build.touch(1.0, 3.0, 0.0, 4.0, float(ty0), 8.0);
    beamed(
        build,
        come_in,
        2,
        self.wide - 6,
        -8,
        HANGAR2_FOES.pick(dice, self.danger, True),
        float(fx) + 1.5,
        float(ty1) + 2.5,
        0,
        180.0,
    );
    squad(
        build,
        come_in,
        [
            [14.5, float(self.wide) - 2.5, float(self.walk)],
            [float(self.long) - 5.5, float(self.wide) - 2.5, float(self.walk)],
        ],
        ["monster_gunner", HANGAR2_FOES.pick(dice, self.danger)],
        270.0,
    );
    rounds(build, "monster_gunner", [[10.5, 2.5], [float(self.long) - 3.5, 2.5]], self.walk);
    rounds(
        build,
        HANGAR2_FOES.pick(dice, self.danger),
        [[3.5, float(ty1) + 2.5], [float(dx) - 1.5, float(self.wide) - 2.5]],
        0,
    );
    for index in range(dice.between(2, 3)) {
        build.foe(
            float(fx) + 1.5,
            float(ty0) - 2.5 + float(index % 2) * 10.0,
            0,
            HANGAR2_FOES.pick(dice, self.danger, index == 0),
            180.0,
        );
    }
    sparking(build, float(self.long) - 1.2, 5.5, 2.0, 2, 3.5);
    build.supply(2.5, 2.5, 0, Q2_HEALTH, "q2");
    build.supply(float(self.long) - 2.5, float(self.wide) - 6.5, self.walk, "ammo_grenades", "q2");
    build.supply(float(fx) + 1.5, float(middle) + 2.5, 0, Q2_HEALTH, "q2");
}

impl GiantLift.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Giant lift";
    self.source = HANGAR2;
    self.district = level_district(HANGAR2);
    self.long = dice.between(27, 29);
    self.wide = dice.between(18, 20);
    self.drop = dice.between(17, 20);
    self.gallery = dice.chance(0.7);
    self.tall = 10;
    self.low = -2 * self.drop - 1;
    self.high = 36;
    middle = self.wide // 2;
    self.enter = Port(face=2, along=float(middle), floor=0);
    self.leaves = [Port(face=0, along=float(middle), floor=-self.drop)];
    if self.gallery {
        self.leaves.append(Port(face=1, along=float(self.long - 4), floor=-self.drop + 9));
    }
    visitor.place(self);
}

impl GiantLift.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    middle = self.wide // 2;
    bottom = -self.drop;
    s0 = middle - 3;
    s1 = middle + 3;
    landing = build.room(1, 1, 0, 6, self.wide - 1, self.tall, variant=dice.below(3));
    build.widen(landing, 6, s1, 0, 12, self.wide - 1, self.tall);
    build.room(6, s0, bottom, 12, s1, self.tall);
    sunk = build.sinking(6.0, float(s0), 12.0, float(s1), 0, self.drop);
    press = build.push(9.0, float(s0), 2.5, 1);
    press +>:Fires:+> sunk;
    build.touch(
        3.0, float(s0), 0.0, 6.0, float(s1), 6.0, True, "Step onto the lift and press its button"
    );
    keep_box(build, landing, 5, s0, 6, s1, 0);
    foot = build.room(13, 1, bottom, self.long - 1, self.wide - 1, 34, variant=dice.below(3));
    build.widen(foot, 12, 1, bottom, 13, self.wide - 1, 0);
    build.level(foot, bottom);
    shelving(build, 16, middle + 3, self.long - 1, self.wide - 1, bottom, 8, 2);
    mid = bottom + 9;
    if self.gallery {
        build.level(foot, mid);
        deck(build, self.long - 6, 1, self.long - 1, self.wide - 1, mid);
        stair(build, self.long - 15, 1, bottom, 0, 9, 3);
        keep_box(build, foot, self.long - 6, 1, self.long - 5, 4, mid);
    }
    lift(build, 12, self.wide - 4, 15, self.wide - 1, bottom, 0);
    build.widen(landing, 12, self.wide - 4, 0, 15, self.wide - 1, self.tall);
    keep_box(build, landing, 11, self.wide - 4, 12, self.wide - 1, 0);
    build.doorway(landing, self.enter);
    for port in self.taken {
        if port.floor < 0 {
            build.doorway(foot, port);
        } else {
            build.doorway(landing, port);
        }
    }
    spots = [
        [float(self.long) - 8.5, float(middle) - 2.5, float(bottom)],
        [16.5, 3.5, float(bottom)],
    ];
    if self.gallery {
        spots.append([float(self.long) - 3.5, float(middle) + 0.5, float(mid)]);
    }
    squad(
        build,
        press,
        spots,
        [
            HANGAR2_FOES.pick(dice, self.danger),
            "monster_gunner",
            HANGAR2_FOES.pick(dice, self.danger, True),
        ],
        180.0,
    );
    down = build.touch(6.0, float(s0), float(bottom + 2), 12.0, float(s1), float(bottom + 8));
    down +>:Fires:+> build.sparks(12.2, float(middle), float(bottom) + 3.0, 0);
    build.foe(18.5, float(middle) + 0.5, bottom + 6, "monster_hover", 180.0);
    build.foe(
        float(self.long) - 8.5, 3.5, bottom, HANGAR2_FOES.pick(dice, self.danger, True), 180.0
    );
    sparking(build, 6.2, float(s0) + 1.0, float(bottom) + 4.0, 0, 3.0);
    build.supply(2.5, 2.5, 0, Q2_HEALTH, "q2");
    build.supply(17.5, float(middle) - 3.5, bottom, "ammo_shells", "q2");
}

impl HangarBay.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Hangar bay";
    self.source = HANGAR2;
    self.district = level_district(HANGAR2);
    self.long = dice.between(30, 32);
    self.wide = dice.between(26, 28);
    self.gallery = 10;
    self.roof = 5;
    self.tall = self.gallery + dice.between(38, 42);
    self.lifts = dice.chance(0.5);
    self.ship_x = dice.between(11, 13);
    self.ship_y = self.wide // 2 - 4 + dice.between(-1, 1);
    self.walk_x = dice.between(self.ship_x + 3, self.ship_x + 9);
    self.low = -9;
    self.high = self.tall + 1;
    middle = float(self.wide // 2);
    self.enter = Port(face=2, along=middle, floor=0);
    self.leaves = [
        Port(face=0, along=middle, floor=0),
        Port(face=1, along=float(self.long - 6), floor=self.gallery),
        Port(face=3, along=float(self.long - 6), floor=self.gallery),
        Port(face=1, along=9.0, floor=0),
    ];
    visitor.place(self);
}

impl HangarBay.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    middle = self.wide // 2;
    g = self.gallery;
    bay = build.room(1, 1, 0, self.long - 1, self.wide - 1, self.tall, variant=dice.below(3));
    build.level(bay, g);
    build.level(bay, self.roof);
    gx0 = 8 if self.lifts else 13;
    deck(build, gx0, 1, self.long - 1, 5, g);
    deck(build, gx0, self.wide - 5, self.long - 1, self.wide - 1, g);
    wx = self.walk_x;
    deck(build, wx, 5, wx + 3, self.wide - 5, g);
    keep_box(build, bay, wx, 4, wx + 3, 5, g);
    keep_box(build, bay, wx, self.wide - 5, wx + 3, self.wide - 4, g);
    sx = self.ship_x;
    sy = self.ship_y;
    build.solid(sx, sy, 0, sx + 12, sy + 8, self.roof);
    build.solid(sx + 12, sy + 2, 0, sx + 14, sy + 6, 3);
    stair(build, sx - self.roof, sy + 3, 0, 0, self.roof, 3);
    keep_box(build, bay, sx, sy + 3, sx + 1, sy + 6, self.roof);
    shelving(build, 14, 1, self.long - 6, 5, 0, 8, 2);
    if self.lifts {
        lift(build, 8, 5, 11, 8, 0, g);
        keep_box(build, bay, 8, 4, 11, 5, g);
        lift(build, self.long - 5, self.wide - 8, self.long - 2, self.wide - 5, 0, g);
        keep_box(build, bay, self.long - 5, self.wide - 5, self.long - 2, self.wide - 4, g);
    } else {
        stair(build, 3, 1, 0, 0, g, 4);
        keep_box(build, bay, 13, 1, 14, 5, g);
    }
    build.doorway(bay, self.enter);
    for port in self.taken {
        build.doorway(bay, port);
    }
    press = build.push(float(self.long - 1), float(self.wide) - 3.0, float(g) + 1.5, 2);
    for port in self.taken {
        if port.floor == 0 and port.face == 0 {
            held_door(build, self, port, press, "The bay doors open from the control booth");
        }
    }
    press +>:Fires:+> build.objective("Hangar bay open, ground access. Proceed to the surface");
    boss = ["monster_boss2"] if self.danger > 0.85 else ["monster_hover", "monster_flyer"];
    squad(
        build,
        press,
        [
            [float(sx) + 6.0, float(sy) + 4.0, float(self.roof + 5)],
            [float(self.long) - 6.0, float(middle), 6.0],
        ],
        boss,
        180.0,
    );
    blast_chain(
        build,
        press,
        [
            [float(self.long) - 2.0, float(middle) - 3.0, 4.0],
            [float(self.long) - 2.0, float(middle) + 3.0, 4.0],
        ],
        0.5,
    );
    if dice.chance(0.7) {
        hidden_closet(build, 2, self.wide - 6, 0, 0, Q2_ARMOR, 6) +>:Fires:+> build.sparks(
            5.5, float(self.wide) - 4.0, 4.0, 0
        );
    }
    rounds(
        build,
        "monster_gunner",
        [
            [float(sx) - 7.5, float(sy) - 1.5],
            [float(sx) + 15.5, float(sy) - 1.5],
            [float(sx) + 15.5, float(sy) + 9.5],
            [float(sx) - 7.5, float(sy) + 9.5],
        ],
        0,
    );
    for index in range(dice.between(2, 3)) {
        build.foe(
            float(sx) + 3.5 + float(index) * 4.0,
            float(sy) + 4.0,
            self.roof,
            HANGAR2_FOES.pick(dice, self.danger),
            180.0,
        );
    }
    come_in = build.touch(1.0, float(middle - 3), 0.0, 4.0, float(middle + 3), 8.0);
    squad(
        build,
        come_in,
        [
            [float(self.long) - 4.5, 3.0, float(g)],
            [float(wx) + 1.5, float(self.wide) - 3.0, float(g)],
        ],
        [HANGAR2_FOES.pick(dice, self.danger), "monster_gunner"],
        180.0,
    );
    beamed(
        build,
        come_in,
        2,
        2,
        -8,
        HANGAR2_FOES.pick(dice, self.danger, True),
        float(sx) + 6.0,
        float(sy) - 2.5,
        0,
        180.0,
    );
    build.foe(
        float(self.long) - 3.5,
        float(middle) + 6.5,
        0,
        HANGAR2_FOES.pick(dice, self.danger, True),
        180.0,
    );
    sparking(build, float(self.long) - 1.2, 3.0, float(g) + 1.5, 2, 4.0);
    build.supply(2.5, 2.5, 0, Q2_HEALTH, "q2");
    build.supply(float(sx) + 6.0, float(sy) + 4.0, self.roof, "ammo_rockets", "q2");
    build.supply(float(self.long) - 3.0, float(self.wide) - 3.0, g, Q2_HEALTH, "q2");
}

impl HangarControl.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Hangar control (" + ("gold" if self.key == "key_gold" else "silver") + ")";
    self.source = HANGAR2;
    self.district = level_district(HANGAR2);
    self.long = dice.between(22, 24);
    self.hall_wide = dice.between(16, 18);
    self.wide = self.hall_wide + 4;
    self.level = dice.between(6, 7);
    self.by_lift = dice.chance(0.5);
    self.tall = self.level + dice.between(8, 9);
    self.low = -1;
    self.high = self.tall + 1;
    self.enter = Port(face=2, along=float(self.hall_wide // 2), floor=0);
    self.leaves = [];
    visitor.place(self);
}

impl HangarControl.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    side = self.hall_wide - 1;
    cy = side // 2;
    room = build.room(1, 1, 0, self.long - 1, side, self.tall, variant=dice.below(3));
    build.level(room, self.level);
    build.doorway(room, self.enter);
    dx = self.long - 9;
    deck(build, dx, 1, self.long - 1, side, self.level);
    build.solid(self.long - 2, 3, self.level, self.long - 1, side - 2, self.level + 2);
    if self.by_lift {
        lift(build, dx - 3, cy - 1, dx, cy + 2, 0, self.level);
        keep_box(build, room, dx, cy - 1, dx + 1, cy + 2, self.level);
    } else {
        stair(build, dx - self.level, 1, 0, 0, self.level, 3);
        keep_box(build, room, dx, 1, dx + 1, 4, self.level);
    }
    broken = stash(build, self.long - 6, side - 5, 0, 2, "ammo_cells", self.level - 1);
    broken +>:Fires:+> build.sparks(float(self.long) - 6.2, float(side) - 3.0, 2.0, 2);
    key_ambush(
        build,
        self.key,
        float(self.long) - 4.5,
        float(cy) + 0.5,
        self.level,
        side,
        0,
        [3, dx - 5],
        [HANGAR2_FOES.pick(dice, self.danger, True), HANGAR2_FOES.pick(dice, self.danger)],
    );
    build.foe(float(self.long) - 4.5, 3.5, self.level, HANGAR2_FOES.pick(dice, self.danger), 180.0);
    rounds(
        build, "monster_gunner", [[float(dx) + 2.5, 3.5], [float(dx) + 2.5, float(side) - 3.5]], 0
    );
    build.foe(5.5, float(cy) + 3.5, 0, HANGAR2_FOES.pick(dice, self.danger), 0.0);
    sparking(build, float(self.long) - 2.2, float(cy) - 2.5, float(self.level) + 1.5, 2, 3.0);
    sparking(build, float(dx) + 0.5, float(side) - 0.2, 2.0, 3, 5.0);
    build.supply(2.5, 2.5, 0, Q2_HEALTH, "q2");
}

impl SurfaceExit.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Surface exit" + (" (" + self.key[4:] + " door)" if self.key else "");
    self.source = HANGAR2;
    self.district = level_district(HANGAR2);
    self.long = dice.between(24, 26);
    self.wide = dice.between(16, 18);
    self.climb = dice.between(11, 14);
    self.winding = dice.chance(0.6);
    self.tall = self.climb + 34;
    self.low = -1;
    self.high = self.tall + 1;
    self.enter = Port(face=2, along=float(self.wide // 2), floor=0);
    self.leaves = [];
    visitor.place(self);
}

impl SurfaceExit.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    middle = self.wide // 2;
    wall = 8;
    shaft = gate_into(
        build, dice, self.enter, self.long, self.wide, wall, 0, self.tall, self.key, True
    );
    build.level(shaft, self.climb);
    x0 = wall + 1;
    x1 = self.long - 1;
    if self.winding {
        found = spiral(build, x0, 1, x1, self.wide - 1, 0, self.climb, 3, 4, 3);
        cell = found[1];
        build.way_out(float(cell[0] + cell[2]) * 0.5, float(cell[1] + cell[3]) * 0.5, self.climb);
    } else {
        tx = (x0 + x1) // 2 - 2;
        build.solid(tx, middle - 3, 0, tx + 5, middle + 3, self.climb);
        lift(build, tx - 3, middle - 1, tx, middle + 2, 0, self.climb);
        keep_box(build, shaft, tx, middle - 1, tx + 1, middle + 2, self.climb);
        build.way_out(float(tx) + 3.0, float(middle), self.climb);
    }
    build.touch(1.0, 1.0, 0.0, 4.0, float(self.wide - 1), 8.0) +>:Fires:+> build.objective(
        "Proceed to the surface"
    );
    up = build.touch(float(x0), 1.0, 1.0, float(x1), float(self.wide - 1), 5.0);
    blast_chain(
        build,
        up,
        [
            [float(x0) + 2.0, 2.0, 0.5],
            [float(x1) - 2.0, float(self.wide) - 2.0, 0.5],
            [float(x0) + 6.0, float(middle), 0.5],
        ],
        0.4,
    );
    squad(
        build,
        up,
        [
            [float(x0) + 6.0, float(middle) - 2.0, float(self.climb + 4)],
            [float(x1) - 4.0, float(middle) + 2.0, float(self.climb + 4)],
        ],
        ["monster_hover"],
        180.0,
    );
    for index in range(dice.between(2, 3)) {
        build.foe(
            float(wall) - 3.5,
            2.5 + float(index) * 4.0,
            0,
            HANGAR2_FOES.pick(dice, self.danger, index == 0),
            180.0,
        );
    }
    build.foe(
        float(x0) + 6.5, float(middle) + 0.5, 0, HANGAR2_FOES.pick(dice, self.danger, True), 180.0
    );
    build.supply(2.5, 2.5, 0, Q2_HEALTH, "q2");
    build.supply(float(wall) + 3.0, float(middle) + 0.5, 0, "ammo_rockets", "q2");
}

impl make_hangar2(name: str, key: str) -> Prefab {
    if name == "fans" {
        return FanHall();
    }
    if name == "pens" {
        return BlastPens();
    }
    if name == "turbine" {
        return TurbineShaft();
    }
    if name == "works" {
        return LowerWorks();
    }
    if name == "lift" {
        return GiantLift();
    }
    if name == "bay" {
        return HangarBay();
    }
    if name == "control" {
        return HangarControl(key=key or "key_silver");
    }
    return SurfaceExit(key=key);
}
