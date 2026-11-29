impl hover_waves(build: Raising, cue: Cue, waves: int, gap: float, spots: list[list[float]]) {
    last = cue;
    for wave in range(waves) {
        late = build.delay(gap);
        last +>:Fires:+> late;
        squad(build, late, [spots[(wave * 2) % len(spots)]], ["monster_hover"], 180.0);
        after = build.delay(0.75);
        late +>:Fires:+> after;
        squad(build, after, [spots[(wave * 2 + 1) % len(spots)]], ["monster_hover"], 180.0);
        after +>:Fires:+> build.sparks(
            spots[(wave * 2 + 1) % len(spots)][0],
            spots[(wave * 2 + 1) % len(spots)][1],
            spots[(wave * 2 + 1) % len(spots)][2],
            0,
        );
        last = late;
    }
}

impl OuterCourts.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Outer courts";
    self.source = CITY1;
    self.district = level_district(CITY1);
    self.long = dice.between(30, 32);
    self.wide = dice.between(24, 26);
    self.roof = 12;
    self.walk = 8;
    self.tall = dice.between(38, 42);
    self.updraft = dice.chance(0.45);
    self.low = -9;
    self.high = self.tall + 1;
    middle = self.wide // 2;
    self.enter = Port(face=2, along=float(middle), floor=0);
    self.leaves = [
        Port(face=0, along=float(middle + 1), floor=0),
        Port(face=0, along=4.0, floor=self.roof),
        Port(face=1, along=float(self.long - 8), floor=self.walk),
    ];
    visitor.place(self);
}

impl OuterCourts.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    middle = self.wide // 2;
    r = self.roof;
    w = self.walk;
    court = build.room(
        1, 1, 0, self.long - 1, self.wide - 1, self.tall, variant=dice.below(3), sky=True
    );
    build.level(court, r);
    build.level(court, w);
    build.solid(6, 1, 6, self.long - 1, 7, r);
    for x in range(8, self.long - 2, 4) {
        build.solid(x, 6, 0, x + 1, 7, 6);
    }
    if self.updraft {
        pad_to(build, float(self.long) - 9.5, 10.0, 0, float(self.long) - 9.5, 4.0, r);
        keep_box(build, court, self.long - 12, 6, self.long - 7, 7, r);
    } else {
        stair(build, 6, 7, 0, 0, r, 3);
        keep_box(build, court, 6 + r - 1, 6, 6 + r + 1, 7, r);
    }
    build.pool(8, 1, -5, self.long - 1, 6, 0, 2);
    build.foe(16.5, 3.5, -3, "monster_flipper", 0.0);
    line = self.long // 2 + 4;
    wall_x(build, court, line, 7, self.wide - 4, 0, 10, [[middle - 1, middle + 3]]);
    bx = self.long - 6;
    deck(build, bx, 7, bx + 3, self.wide - 4, r);
    keep_box(build, court, bx, 6, bx + 3, 7, r);
    deck(build, 10, self.wide - 4, self.long - 1, self.wide - 1, w);
    stair(build, 2, self.wide - 4, 0, 0, w, 3);
    keep_box(build, court, 10, self.wide - 4, 11, self.wide - 1, w);
    gx = self.long // 2 - 2;
    build.solid(gx - 1, self.wide - 8, 0, gx + 5, self.wide - 4, 6);
    nook = build.room(gx, self.wide - 7, 0, gx + 4, self.wide - 5, 4);
    build.widen(nook, gx, self.wide - 8, 0, gx + 4, self.wide - 7, 4);
    debris = build.breakable(
        float(gx), float(self.wide - 8), 0.0, float(gx + 4), float(self.wide - 7), 4.0, 30
    );
    build.secret(float(gx), float(self.wide - 7), 0.0, float(gx + 4), float(self.wide - 5), 3.0);
    build.supply(float(gx) + 2.0, float(self.wide) - 6.0, 0, Q2_ARMOR, "q2");
    debris +>:Fires:+> build.explosion(float(gx) + 2.0, float(self.wide) - 9.0, 1.0);
    build.touch(
        float(gx),
        float(self.wide - 11),
        0.0,
        float(gx + 4),
        float(self.wide - 9),
        6.0,
        True,
        "The gate is blocked by debris",
    );
    build.doorway(court, self.enter);
    for port in self.taken {
        build.doorway(court, port);
    }
    build.start(2.5, float(middle) + 0.5, 0, 0.0);
    build.supply(2.5, float(middle) - 1.5, 0, "ammo_shells", "q2");
    build.touch(1.0, 7.0, 0.0, 4.0, float(self.wide - 4), 8.0) +>:Fires:+> build.objective(
        "Neutralize the Strogg leader's command center"
    );
    come_in = build.touch(5.0, 7.0, 0.0, 7.0, float(self.wide - 8), 8.0);
    hover_waves(
        build,
        come_in,
        2,
        4.0,
        [
            [float(self.long // 2), float(middle), 14.0],
            [float(self.long) - 6.0, float(middle) + 3.0, 15.0],
            [8.0, float(middle) - 2.0, 13.0],
            [float(self.long) - 10.0, float(middle), 16.0],
        ],
    );
    build.foe(float(self.long) - 4.5, 3.5, r, CITY1_FOES.pick(dice, self.danger, True), 180.0);
    build.foe(
        float(self.long) - 4.5, float(self.wide) - 2.5, w, CITY1_FOES.pick(dice, self.danger), 180.0
    );
    rounds(
        build, "monster_soldier_ss", [[float(line) + 2.5, 8.5], [float(self.long) - 3.5, 8.5]], 0
    );
    build.foe(
        float(self.long) - 6.5, float(middle) + 1.5, 0, CITY1_FOES.pick(dice, self.danger), 180.0
    );
    sparking(build, float(self.long) - 1.2, float(middle) - 2.0, 3.0, 2, 5.0);
    sparking(build, 6.2, 4.0, float(r) - 3.0, 0, 7.0);
    sparking(build, float(self.long) - 1.2, float(self.wide) - 2.5, float(w) + 2.0, 2, 6.5);
    barrels(
        build,
        dice,
        8,
        8,
        self.long - 4,
        self.wide - 9,
        0,
        2,
        [
            [0, middle - 3, 6, middle + 4],
            [5, 7, 19, 11],
            [self.long - 13, 7, self.long - 6, 12],
            [gx - 1, self.wide - 12, gx + 5, self.wide],
            [self.long - 4, middle - 2, self.long, middle + 4],
            [line - 1, 0, line + 2, self.wide],
        ],
    );
    build.supply(float(self.long) - 3.5, float(middle) + 3.5, 0, Q2_HEALTH, "q2");
    build.supply(10.5, 3.5, r, "ammo_bullets", "q2");
}

impl WindShaft.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Wind shaft";
    self.source = CITY1;
    self.district = level_district(CITY1);
    self.long = dice.between(20, 22);
    self.wide = dice.between(18, 20);
    self.ledge = 9;
    self.top = dice.between(17, 19);
    self.tall = self.top + 11;
    self.by_lift = dice.chance(0.35);
    self.low = -9;
    self.high = self.tall + 1;
    cy = self.wide // 2;
    self.enter = Port(face=2, along=float(cy), floor=1);
    self.leaves = [
        Port(face=0, along=float(cy - 5), floor=0),
        Port(face=1, along=4.0, floor=self.top),
        Port(face=3, along=4.0, floor=self.top),
    ];
    visitor.place(self);
}

impl WindShaft.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    cy = self.wide // 2;
    l = self.ledge;
    t = self.top;
    shaft = build.room(1, 1, 0, self.long - 1, self.wide - 1, self.tall, variant=dice.below(3));
    build.level(shaft, l);
    build.level(shaft, t);
    lx = self.long - 6;
    deck(build, lx, 1, self.long - 1, self.wide - 1, l);
    deck(build, 1, 1, 7, self.wide - 1, t);
    deck(build, 7, 1, lx, 5, l);
    keep_box(build, shaft, lx - 1, 1, lx, 5, l);
    keep_box(build, shaft, lx, cy - 2, lx + 1, cy + 2, l);
    keep_box(build, shaft, 6, cy - 2, 7, cy + 2, t);
    build.pool(4, cy + 3, -4, self.long - 1, self.wide - 1, 0, 2);
    chamber(build, 8, 1, 14, 6, 0, l - 1, 1, 10);
    if self.by_lift {
        lift(build, lx - 3, cy - 1, lx, cy + 2, 0, l);
    } else {
        pad_to(build, float(lx) - 3.0, float(cy), 0, float(lx) + 2.0, float(cy), l);
        build.touch(
            float(lx - 6),
            float(cy - 2),
            0.0,
            float(lx - 4),
            float(cy + 2),
            6.0,
            True,
            "The updraft carries you up",
        );
    }
    pad_to(build, float(lx) + 3.0, float(cy), l, 4.0, float(cy), t);
    vents = build.push(1.0, float(cy) + 0.5, float(t) + 1.5, 0);
    vents +>:Fires:+> build.objective("Vents opened", False);
    step_ways(build, self);
    build.doorway(shaft, self.enter);
    for port in self.taken {
        build.doorway(shaft, port);
        if port.floor == t {
            held_door(build, self, port, vents, "The vents are opened from the gallery's wall");
        }
    }
    landed = build.touch(1.0, float(cy - 3), float(t), 7.0, float(cy + 3), float(t + 6));
    squad(
        build,
        landed,
        [[3.5, 3.0, float(t)], [3.5, float(self.wide) - 3.0, float(t)]],
        [CITY1_FOES.pick(dice, self.danger, True), "monster_soldier_ss"],
        0.0,
    );
    on_ledge = build.touch(
        float(lx), float(cy - 3), float(l), float(self.long - 1), float(cy + 3), float(l + 6)
    );
    hover_waves(
        build,
        on_ledge,
        1,
        2.0,
        [[10.0, 4.0, float(t - 2)], [10.0, float(self.wide) - 4.0, float(t - 2)]],
    );
    beamed(
        build,
        on_ledge,
        2,
        2,
        -8,
        CITY1_FOES.pick(dice, self.danger),
        float(lx) + 2.5,
        3.5,
        l,
        180.0,
    );
    build.foe(float(self.long // 2), float(cy) + 4.5, 6, "monster_hover", 0.0);
    rounds(
        build,
        "monster_soldier_ss",
        [[float(lx) + 2.5, 3.0], [float(lx) + 2.5, float(self.wide) - 3.0]],
        l,
    );
    build.foe(5.5, float(cy) - 4.5, 0, CITY1_FOES.pick(dice, self.danger), 0.0);
    sparking(build, float(self.long) - 1.2, float(cy) + 3.0, float(l) + 2.0, 2, 4.0);
    build.supply(3.0, 3.0, 0, Q2_HEALTH, "q2");
    build.supply(3.0, float(self.wide) - 3.0, t, "ammo_bullets", "q2");
    sparking(build, 1.2, float(cy) - 3.0, float(t) + 3.0, 0, 6.0);
}

impl CanalQuarter.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Canal quarter";
    self.source = CITY1;
    self.district = level_district(CITY1);
    self.long = dice.between(30, 32);
    self.wide = dice.between(26, 28);
    self.bal = 8;
    self.tall = dice.between(38, 42);
    self.bridges = [dice.between(10, 14)];
    if dice.chance(0.6) {
        self.bridges.append(dice.between(18, self.long - 12));
    }
    self.low = -9;
    self.high = self.tall + 1;
    cy = self.wide // 2;
    self.enter = Port(face=2, along=float(cy - 6), floor=1);
    self.leaves = [
        Port(face=0, along=float(cy - 6), floor=0),
        Port(face=0, along=float(cy + 6), floor=0),
        Port(face=1, along=float(self.long // 2), floor=self.bal),
        Port(face=3, along=float(self.long - 6), floor=self.bal),
    ];
    visitor.place(self);
}

impl CanalQuarter.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    cy = self.wide // 2;
    b = self.bal;
    quarter = build.room(
        1, 1, 0, self.long - 1, self.wide - 1, self.tall, variant=dice.below(3), sky=True
    );
    build.level(quarter, b);
    build.pool(1, cy - 4, -5, self.long - 1, cy + 4, 0, 2, steps=False);
    stair(build, 3, cy - 4, -5, 0, 5, 2);
    stair(build, self.long - 8, cy + 2, -5, 0, 5, 2);
    for (index, bx) in enumerate(self.bridges) {
        stair(build, bx, cy - 7, 0, 1, 3, 3);
        stair(build, bx, cy + 6, 0, 3, 3, 3);
        if index == 0 {
            deck(build, bx, cy - 4, bx + 3, cy + 4, 3);
        } else {
            drawn = build.drawn(float(bx), float(cy - 4), float(bx + 3), float(cy + 4), 3, 4);
            build.push(float(bx + 3), float(cy) - 5.5, 1.5, 0) +>:Fires:+> drawn;
            keep_box(build, quarter, bx, cy - 5, bx + 3, cy - 4, 3);
            keep_box(build, quarter, bx, cy + 4, bx + 3, cy + 5, 3);
        }
    }
    deck(build, 9, 1, self.long - 1, 5, b);
    deck(build, 9, self.wide - 5, self.long - 1, self.wide - 1, b);
    for x in range(10, self.long - 2, 5) {
        build.solid(x, 4, 0, x + 1, 5, b - 1);
        build.solid(x, self.wide - 5, 0, x + 1, self.wide - 4, b - 1);
    }
    stair(build, 1, 1, 0, 0, b, 3);
    stair(build, 1, self.wide - 4, 0, 0, b, 3);
    keep_box(build, quarter, 9, 1, 10, 4, b);
    keep_box(build, quarter, 9, self.wide - 4, 10, self.wide - 1, b);
    chamber(build, self.long - 9, 1, self.long - 3, 6, 0, b - 1, 1, self.long - 7);
    chamber(
        build,
        self.long - 9,
        self.wide - 6,
        self.long - 3,
        self.wide - 1,
        0,
        b - 1,
        3,
        self.long - 7,
    );
    step_ways(build, self);
    build.doorway(quarter, self.enter);
    for port in self.taken {
        build.doorway(quarter, port);
    }
    first = self.bridges[0];
    over = build.touch(float(first), float(cy - 4), 3.0, float(first + 3), float(cy + 4), 9.0);
    squad(
        build,
        over,
        [
            [float(self.long) - 4.5, 2.5, float(b)],
            [float(self.long) - 8.5, float(self.wide) - 2.5, float(b)],
            [16.5, float(self.wide) - 2.5, float(b)],
        ],
        [
            CITY1_FOES.pick(dice, self.danger, True),
            "monster_soldier_ss",
            CITY1_FOES.pick(dice, self.danger),
        ],
        180.0,
    );
    hover_waves(
        build,
        over,
        1,
        3.0,
        [[float(self.long // 2), float(cy), 8.0], [float(self.long) - 6.0, float(cy), 9.0]],
    );
    rounds(
        build,
        "monster_soldier_ss",
        [[5.5, float(cy) - 6.5], [float(self.long) - 3.5, float(cy) - 6.5]],
        0,
    );
    build.foe(
        float(self.long) - 5.5, float(cy) + 6.5, 0, CITY1_FOES.pick(dice, self.danger), 180.0
    );
    build.foe(12.5, float(cy) + 0.5, -3, "monster_flipper", 0.0);
    splashing(build, 14.5, float(cy), -1.0, 5.0);
    sparking(build, 1.2, float(cy) + 5.0, 3.0, 0, 4.0);
    sparking(build, float(self.long) - 1.2, 3.0, float(b) + 2.0, 2, 5.5);
    build.supply(11.5, 6.5, 0, Q2_HEALTH, "q2");
    build.supply(float(self.long) - 3.0, float(self.wide) - 2.5, b, "ammo_grenades", "q2");
}

impl HoverCourt.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Hover court";
    self.source = CITY1;
    self.district = level_district(CITY1);
    self.long = dice.between(30, 32);
    self.wide = dice.between(28, 30);
    self.terrace = 9;
    self.upper = 16;
    self.tall = dice.between(40, 44);
    self.low = -9;
    self.high = self.tall + 1;
    middle = self.wide // 2;
    self.enter = Port(face=2, along=float(middle + 2), floor=1);
    self.leaves = [
        Port(face=0, along=float(middle), floor=0),
        Port(face=1, along=float(self.long // 2), floor=0),
        Port(face=0, along=float(self.wide - 4), floor=self.terrace),
        Port(face=3, along=float(self.long // 2 - 3), floor=self.upper),
    ];
    visitor.place(self);
}

impl HoverCourt.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    cx = self.long // 2;
    cy = self.wide // 2;
    te = self.terrace;
    up = self.upper;
    plaza = build.room(
        1, 1, 0, self.long - 1, self.wide - 1, self.tall, variant=dice.below(3), sky=True
    );
    build.level(plaza, te);
    build.level(plaza, up);
    build.pool(9, 13, -4, self.long - 8, self.wide - 5, 0, 2, steps=False);
    stair(build, 9, 13, -4, 0, 4, 2);
    stair(build, 9, self.wide - 7, -4, 0, 4, 2);
    build.solid(cx, cy + 1, -4, cx + 2, cy + 3, 6);
    wall_x(
        build,
        plaza,
        self.long - 8,
        7,
        self.wide - 1,
        0,
        te - 1,
        [[10, 14], [self.wide - 5, self.wide - 1]],
    );
    deck(build, 1, 1, self.long - 1, 7, te);
    deck(build, self.long - 8, 7, self.long - 1, self.wide - 1, te);
    for x in range(4, self.long - 7, 5) {
        build.solid(x, 6, 0, x + 1, 7, te - 1);
    }
    stair(build, 8, 7, 0, 0, te, 3);
    keep_box(build, plaza, 8 + te - 1, 6, 8 + te + 1, 7, te);
    deck(build, 1, 1, self.long - 8, 5, up);
    px = self.long - 12;
    pad_to(build, float(px), 10.0, 0, float(px), 3.0, up);
    keep_box(build, plaza, px - 2, 6, px + 2, 7, te);
    keep_box(build, plaza, px - 2, 4, px + 2, 5, up);
    deck(build, 4, 7, 7, self.wide - 1, te);
    keep_box(build, plaza, 4, 6, 7, 7, te);
    sparking(build, 4.5, float(self.wide) - 1.2, float(te) + 2.0, 3, 6.0);
    build.teleporter(4.0, float(self.wide) - 4.0, 0, 3.0, 3.0, up, 0.0);
    chamber(build, 2, 1, 8, 7, 0, te - 1, 1, 4);
    chamber(build, 18, 1, 24, 7, 0, te - 1, 1, 20);
    step_ways(build, self);
    build.doorway(plaza, self.enter);
    for port in self.taken {
        build.doorway(plaza, port);
    }
    come_in = build.touch(1.0, float(cy - 1), 0.0, 4.0, float(cy + 5), 8.0);
    hover_waves(
        build,
        come_in,
        3,
        5.0,
        [
            [float(cx), float(cy) - 4.0, 12.0],
            [float(cx) + 6.0, float(cy) + 6.0, 14.0],
            [float(cx) - 8.0, float(cy) + 6.0, 13.0],
            [float(cx) + 2.0, float(cy) + 9.0, 15.0],
            [8.0, float(cy) + 2.0, 12.0],
            [float(self.long) - 12.0, float(cy), 16.0],
        ],
    );
    squad(
        build,
        come_in,
        [[float(self.long) - 4.0, float(cy) + 3.0, float(te)], [float(cx) + 3.0, 3.0, float(up)]],
        [CITY1_FOES.pick(dice, self.danger, True), "monster_soldier_ss"],
        180.0,
    );
    hidden_closet(build, self.long - 5, self.wide - 7, 0, 2, Q2_ARMOR, 6) +>:Fires:+> build.sparks(
        float(self.long) - 5.2, float(self.wide) - 5.0, 3.0, 2
    );
    rounds(
        build,
        "monster_soldier_ss",
        [
            [3.0, 3.5],
            [float(self.long) - 3.0, 3.5],
            [float(self.long) - 3.0, float(self.wide) - 3.0],
        ],
        te,
    );
    for index in range(dice.between(1, 2)) {
        build.foe(
            float(self.long) - 5.5,
            float(cy) - 3.5 + float(index) * 5.0,
            0,
            CITY1_FOES.pick(dice, self.danger),
            180.0,
        );
    }
    splashing(build, float(cx) - 1.0, float(cy) + 1.0, -1.0, 3.0);
    sparking(build, float(self.long) - 1.2, float(cy) - 4.0, float(te) + 2.0, 2, 5.0);
    build.supply(2.5, float(cy) - 4.5, 0, Q2_HEALTH, "q2");
    build.supply(float(cx) + 4.5, 3.0, up, "ammo_rockets", "q2");
    build.supply(float(self.long) - 3.0, float(self.wide) - 3.0, te, Q2_HEALTH, "q2");
}

impl Rooftops.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Rooftops";
    self.source = CITY1;
    self.district = level_district(CITY1);
    self.long = dice.between(30, 32);
    self.wide = dice.between(22, 24);
    self.roof_a = dice.between(4, 5);
    self.roof_b = self.roof_a + 4;
    self.roof_c = self.roof_b + 5;
    self.tall = self.roof_c + dice.between(12, 16);
    self.low = -9;
    self.high = self.tall + 1;
    self.enter = Port(face=2, along=float(self.wide // 2), floor=1);
    self.leaves = [
        Port(face=0, along=float(self.wide // 2), floor=0),
        Port(face=0, along=4.0, floor=self.roof_c),
        Port(face=1, along=float(self.long - 5), floor=self.roof_c),
    ];
    visitor.place(self);
}

impl Rooftops.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    cy = self.wide // 2;
    a = self.roof_a;
    b = self.roof_b;
    c = self.roof_c;
    street = build.room(
        1, 1, 0, self.long - 1, self.wide - 1, self.tall, variant=dice.below(3), sky=True
    );
    build.level(street, a);
    build.level(street, b);
    build.level(street, c);
    build.solid(4, 1, 0, 12, 8, a);
    build.solid(15, 1, 0, 22, 8, b);
    build.solid(self.long - 8, 1, 7, self.long - 1, 9, c);
    build.solid(self.long - 2, 1, 0, self.long - 1, 9, 7);
    for x in range(self.long - 8, self.long - 2, 3) {
        build.solid(x, 8, 0, x + 1, 9, 7);
    }
    steps = build.rising_steps(4, 7 + a, 0, 3, a, 3);
    build.push(1.0, float(8 + a) + 1.5, 1.5, 0) +>:Fires:+> steps;
    build.touch(
        1.0,
        float(8 + a - 2),
        0.0,
        3.0,
        float(8 + a + 2),
        6.0,
        True,
        "The steps to the roofs are raised from the wall",
    );
    keep_box(build, street, 4, 7, 7, 8, a);
    build.solid(12, 1, 0, 15, 8, a);
    stair(build, 12, 3, a, 0, b - a, 3);
    keep_box(build, street, 15, 3, 16, 6, b);
    pad_to(build, 18.5, 4.5, b, float(self.long) - 4.5, 4.5, c);
    keep_box(build, street, 21, 2, 22, 7, b);
    keep_box(build, street, self.long - 8, 2, self.long - 7, 7, c);
    build.pool(6, 14, -4, self.long - 1, self.wide - 1, 0, 2);
    build.foe(16.5, float(self.wide) - 4.0, -3, "monster_flipper", 0.0);
    deck(build, self.long - 7, 9, self.long - 3, self.wide - 1, c);
    keep_box(build, street, self.long - 7, 8, self.long - 3, 9, c);
    step_ways(build, self);
    build.doorway(street, self.enter);
    for port in self.taken {
        build.doorway(street, port);
    }
    up = build.touch(4.0, 4.0, float(a), 7.0, 8.0, float(a + 6));
    squad(
        build,
        up,
        [[18.5, 6.0, float(b)], [float(self.long) - 4.5, 6.0, float(c)]],
        [CITY1_FOES.pick(dice, self.danger, True), "monster_soldier_ss"],
        180.0,
    );
    hover_waves(
        build,
        up,
        1,
        3.0,
        [[14.0, float(cy) + 4.0, 12.0], [float(self.long) - 10.0, float(cy) + 3.0, 14.0]],
    );
    rounds(build, "monster_soldier_ss", [[14.5, 10.5], [float(self.long) - 9.5, 10.5]], 0);
    build.foe(8.5, 4.5, a, CITY1_FOES.pick(dice, self.danger), 0.0);
    beamed(
        build,
        up,
        2,
        self.wide - 6,
        -8,
        CITY1_FOES.pick(dice, self.danger),
        20.5,
        float(cy) - 0.5,
        0,
        180.0,
    );
    stash(build, self.long - 7, 2, 0, 1, Q2_ARMOR, 6) +>:Fires:+> build.explosion(
        float(self.long) - 5.0, 7.0, 1.0
    );
    barrels(
        build,
        dice,
        2,
        10,
        self.long - 9,
        self.wide - 7,
        0,
        2,
        [
            [0, cy - 3, 4, cy + 3],
            [3, 8, 8, 9 + a],
            [0, self.wide - 4, self.long, self.wide],
            [5, 14, self.long, self.wide],
        ],
    );
    sparking(build, float(self.long - 8) - 0.2, 5.0, float(c) - 3.0, 2, 5.0);
    sparking(build, 1.2, float(self.wide) - 4.0, 4.0, 0, 6.0);
    sparking(build, 12.2, 2.0, float(a) + 2.0, 0, 4.0);
    build.supply(2.5, float(self.wide) - 2.5, 0, Q2_HEALTH, "q2");
    build.supply(float(self.long) - 3.5, 3.0, c, "ammo_cells", "q2");
}

impl DataVault.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Data vault (" + ("gold" if self.key == "key_gold" else "silver") + ")";
    self.source = CITY1;
    self.district = level_district(CITY1);
    self.long = dice.between(22, 24);
    self.hall_wide = dice.between(18, 20);
    self.wide = self.hall_wide + 4;
    self.gal = 7;
    self.tall = 16;
    self.low = -9;
    self.high = 18;
    self.enter = Port(face=2, along=float(self.hall_wide // 2), floor=0);
    self.leaves = [];
    visitor.place(self);
}

impl DataVault.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    side = self.hall_wide - 1;
    cy = side // 2;
    g = self.gal;
    vault = build.room(1, 1, 0, self.long - 1, side, self.tall, variant=dice.below(3));
    build.level(vault, g);
    build.doorway(vault, self.enter);
    deck(build, 8, 1, self.long - 1, 5, g);
    deck(build, self.long - 5, 5, self.long - 1, side, g);
    stair(build, 1, 1, 0, 0, g, 3);
    keep_box(build, vault, 8, 1, 9, 4, g);
    px = self.long // 2;
    build.solid(px - 2, cy - 1, 0, px + 2, cy + 3, g);
    lift(build, px - 5, cy, px - 2, cy + 3, 0, g);
    keep_box(build, vault, px - 2, cy, px - 1, cy + 3, g);
    taken = key_taken(build, self.key, float(px), float(cy) + 1.0, g);
    taken +>:Fires:+> build.objective("Data spinner taken. Make for the palace gate", False);
    closets(
        build,
        taken,
        side,
        0,
        [3, self.long - 8],
        [CITY1_FOES.pick(dice, self.danger, True), CITY1_FOES.pick(dice, self.danger)],
    );
    squad(
        build,
        taken,
        [[float(self.long) - 3.0, float(side) - 3.0, float(g)], [12.5, 3.0, float(g)]],
        ["monster_hover", CITY1_FOES.pick(dice, self.danger)],
        180.0,
    );
    beamed(
        build,
        taken,
        2,
        2,
        -8,
        CITY1_FOES.pick(dice, self.danger, True),
        5.5,
        float(cy) + 0.5,
        0,
        0.0,
    );
    rounds(
        build,
        "monster_soldier_ss",
        [[10.5, 3.0], [float(self.long) - 3.0, 3.0], [float(self.long) - 3.0, float(side) - 3.0]],
        g,
    );
    build.foe(float(px) + 4.5, float(cy) + 0.5, 0, CITY1_FOES.pick(dice, self.danger), 180.0);
    sparking(build, float(self.long) - 1.2, float(cy) + 2.0, float(g) + 2.0, 2, 3.0);
    sparking(build, float(px) - 2.2, float(cy) - 0.5, 3.0, 2, 5.0);
    sparking(build, 1.2, float(cy) + 3.0, 3.0, 0, 7.0);
    build.supply(2.5, float(side) - 2.5, 0, Q2_HEALTH, "q2");
}

impl PalaceGate.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Palace gate" + (" (" + self.key[4:] + " door)" if self.key else "");
    self.source = CITY1;
    self.district = level_district(CITY1);
    self.long = dice.between(30, 32);
    self.wide = dice.between(20, 22);
    self.terrace = 8;
    self.tall = dice.between(32, 36);
    self.low = -1;
    self.high = self.tall + 1;
    self.enter = Port(face=2, along=float(self.wide // 2), floor=0);
    self.leaves = [];
    visitor.place(self);
}

impl PalaceGate.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    middle = self.wide // 2;
    wall = 8;
    te = self.terrace;
    court = gate_into(
        build, dice, self.enter, self.long, self.wide, wall, 0, self.tall, self.key, True
    );
    build.level(court, te);
    tx = self.long - 8;
    build.solid(tx, 1, 0, self.long - 1, self.wide - 1, te);
    stair(build, tx - te, middle - 3, 0, 0, te, 6);
    keep_box(build, court, tx, middle - 3, tx + 1, middle + 3, te);
    deck(build, wall + 8, 1, tx, 4, 6);
    deck(build, wall + 8, self.wide - 4, tx, self.wide - 1, 6);
    stair(build, wall + 2, 1, 0, 0, 6, 3);
    stair(build, wall + 2, self.wide - 4, 0, 0, 6, 3);
    keep_box(build, court, wall + 8, 1, wall + 9, 4, 6);
    keep_box(build, court, wall + 8, self.wide - 4, wall + 9, self.wide - 1, 6);
    build.foe(float(tx) - 3.0, 2.5, 6, "monster_soldier_ss", 180.0);
    build.foe(
        float(tx) - 3.0, float(self.wide) - 2.5, 6, CITY1_FOES.pick(dice, self.danger), 180.0
    );
    for py in [middle - 6, middle + 4] {
        build.solid(tx + 1, py, te, tx + 3, py + 2, te + 6);
    }
    build.solid(self.long - 2, middle - 3, te, self.long - 1, middle + 3, te + 8);
    build.way_out(float(self.long) - 4.0, float(middle), te);
    out = build.touch(
        float(wall + 1), float(middle - 2), 0.0, float(wall + 3), float(middle + 2), 6.0
    );
    squad(
        build,
        out,
        [[float(tx) + 3.0, 3.0, float(te)], [float(tx) + 3.0, float(self.wide) - 3.0, float(te)]],
        [CITY1_FOES.pick(dice, self.danger, True), "monster_gladiator"],
        180.0,
    );
    hover_waves(
        build,
        out,
        1,
        4.0,
        [[float(tx) - 6.0, float(middle), 14.0], [float(tx) + 2.0, float(middle) + 4.0, 16.0]],
    );
    climb = build.touch(
        float(tx - te), float(middle - 3), 1.0, float(tx - te + 3), float(middle + 3), 7.0
    );
    blast_chain(
        build,
        climb,
        [
            [float(tx) - 5.0, float(middle) - 5.0, 3.0],
            [float(tx) - 5.0, float(middle) + 5.0, 3.0],
            [float(tx) + 2.0, float(middle), float(te) + 2.0],
        ],
        0.4,
    );
    for index in range(dice.between(2, 3)) {
        build.foe(
            float(wall) - 3.5,
            2.5 + float(index) * 4.0,
            0,
            CITY1_FOES.pick(dice, self.danger, index == 0),
            180.0,
        );
    }
    rounds(build, "monster_soldier_ss", [[float(wall) + 3.5, 3.0], [float(tx) - 2.5, 3.0]], 0);
    sparking(build, float(tx) - 0.2, 3.5, 3.0, 2, 4.0);
    sparking(build, float(tx) - 0.2, float(self.wide) - 3.5, 3.0, 2, 5.0);
    build.supply(2.5, 2.5, 0, Q2_HEALTH, "q2");
    build.supply(float(wall) + 3.0, float(middle) + 0.5, 0, "ammo_rockets", "q2");
}

impl make_city1(name: str, key: str) -> Prefab {
    if name == "courts" {
        return OuterCourts();
    }
    if name == "wind" {
        return WindShaft();
    }
    if name == "canal" {
        return CanalQuarter();
    }
    if name == "roofs" {
        return Rooftops();
    }
    if name == "hovers" {
        return HoverCourt();
    }
    if name == "vault" {
        return DataVault(key=key or "key_silver");
    }
    return PalaceGate(key=key);
}
