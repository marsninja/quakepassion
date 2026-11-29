impl crate_heaps(
    build: Raising,
    dice: Stream,
    x0: int,
    y0: int,
    x1: int,
    y1: int,
    z: int,
    count: int,
    clear: list[list[int]],
) {
    placed: list[list[int]] = [];
    for index in range(count * 3) {
        if len(placed) >= count {
            break;
        }
        x = dice.between(x0, max(x0, x1 - 2));
        y = dice.between(y0, max(y0, y1 - 2));
        box = [x, y, x + 2, y + 2];
        if apart(box, clear) and apart(box, placed) {
            build.solid(x, y, z, x + 2, y + 2, z + dice.between(1, 3));
            placed.append(box);
        }
    }
}

impl GuardCourtyard.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Guard courtyard";
    self.source = JAIL5;
    self.district = level_district(JAIL5);
    self.long = dice.between(28, 31);
    self.wide = dice.between(22, 24);
    self.porch = dice.between(3, 4);
    self.walk = dice.between(12, 14);
    self.tall = self.walk + 18;
    self.low = -1;
    self.high = self.tall + 1;
    middle = float(self.wide // 2);
    self.enter = Port(face=2, along=middle, floor=0);
    self.leaves = [
        Port(face=0, along=middle, floor=self.porch),
        Port(face=1, along=float(self.long - 4), floor=self.porch),
        Port(face=1, along=7.0, floor=self.walk),
    ];
    visitor.place(self);
}

impl GuardCourtyard.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    middle = self.wide // 2;
    p = self.porch;
    yard = build.room(
        1, 1, 0, self.long - 1, self.wide - 1, self.tall, variant=dice.below(3), sky=True
    );
    build.level(yard, p);
    build.level(yard, self.walk);
    px = self.long - 7;
    build.solid(px, 1, 0, self.long - 1, self.wide - 1, p);
    stair(build, px - p, middle - 2, 0, 0, p, 4);
    cx = px // 2 + 1;
    build.solid(cx - 3, middle - 3, 0, cx + 3, middle + 3, 1);
    build.pool(cx - 2, middle - 2, 0, cx + 2, middle + 2, 1, 2, True, False);
    build.solid(cx - 1, middle - 1, 0, cx, middle, 5);
    walls = [x for x in range(4, px - 3, 4)];
    if walls {
        build.solid(1, 1, 5, walls[-1] + 1, 4, 7);
    }
    for (index, x) in enumerate(walls) {
        build.solid(x, 1, 0, x + 1, 4, 7);
        if index > 0 and index % 2 == 1 {
            cell_bars = bars(build, float(x - 3), 4.0, 0.0, float(x), 5.0, 5.0);
            build.push(float(x) + 0.5, 4.0, 1.0, 1) +>:Fires:+> cell_bars;
            build.foe(float(x) - 1.5, 2.5, 0, JAIL5_FOES.pick(dice, self.danger), 90.0);
        }
    }
    wy = self.wide - 5;
    build.solid(3, wy, self.walk - 1, px, self.wide - 1, self.walk);
    merlons(build, wy, 8, px - 1, self.walk);
    post_button(build, 7, wy - 4, 0, 0) +>:Fires:+> called_lift(
        build, 3, wy - 3, 6, wy, 0, self.walk
    );
    keep_row(build, yard, 2, wy, self.walk, 1, 6);
    build.solid(px - 5, wy, self.walk, px - 1, self.wide - 1, self.walk + 5);
    stair(build, px - 10, self.wide - 4, self.walk, 0, 5, 3);
    guards(
        build,
        build.touch(
            3.0, float(wy), float(self.walk), 7.0, float(self.wide - 1), float(self.walk + 6)
        ),
        [[float(px) - 3.0, float(self.wide) - 3.0]],
        self.walk + 5,
        JAIL5_FOES.squad(dice, self.danger, 1),
        180.0,
    );
    crate_heaps(
        build,
        dice,
        6,
        6,
        px - 2,
        wy - 1,
        0,
        dice.between(3, 5),
        [
            [0, middle - 3, 5, middle + 3],
            [cx - 5, middle - 5, cx + 5, middle + 5],
            [px - p - 2, middle - 3, px, middle + 3],
            [2, wy - 5, 9, wy],
        ],
    );
    build.doorway(yard, self.enter);
    for port in self.taken {
        build.doorway(yard, port);
    }
    auto_shutters(build, dice, self, self.taken, 0.5);
    porch = build.touch(float(px - p), float(middle - 2), 0.0, float(px), float(middle + 2), 6.0);
    guards(
        build,
        porch,
        [
            [float(self.long) - 3.5, float(middle) + 4.5],
            [float(self.long) - 3.5, float(middle) - 4.5],
        ],
        p,
        JAIL5_FOES.squad(dice, self.danger, 2),
        180.0,
    );
    build.start(2.5, float(middle) + 0.5, 0, 0.0);
    build.supply(2.5, float(middle) - 1.5, 0, "ammo_shells", "q2");
    build.touch(1.0, 1.0, 0.0, 4.0, float(self.wide - 1), 8.0) +>:Fires:+> build.objective(
        "Locate the pyramid key, then return"
    );
    fountain = build.touch(
        float(cx - 5), float(middle - 5), 0.0, float(cx - 3), float(middle + 5), 6.0
    );
    guards(
        build,
        fountain,
        [[float(cx) + 0.5, float(self.wide) - 3.0], [float(px) - 11.5, float(self.wide) - 3.0]],
        self.walk,
        JAIL5_FOES.squad(dice, self.danger, 2),
        270.0,
    );
    build.foe(
        float(cx) - 4.5,
        float(middle) - 4.5,
        0,
        "monster_soldier",
        0.0,
        patrol=[
            [float(cx) - 4.5, float(middle) - 4.5],
            [float(cx) + 4.5, float(middle) - 4.5],
            [float(cx) + 4.5, float(middle) + 4.5],
            [float(cx) - 4.5, float(middle) + 4.5],
        ],
    );
    for index in range(dice.between(2, 3)) {
        build.foe(
            float(self.long) - 3.5,
            3.5 + float(index) * 5.0,
            p,
            JAIL5_FOES.pick(dice, self.danger, index == 0),
            180.0,
        );
    }
    build.foe(float(cx) + 0.5, 8.5, 12, JAIL5_FOES.pick(dice, self.danger, False, True), 180.0);
    build.supply(float(px) - 2.5, 7.5, 0, Q2_HEALTH, "q2");
}

impl Battlement.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Battlement";
    self.source = JAIL5;
    self.district = level_district(JAIL5);
    self.long = dice.between(29, 32);
    self.wall = dice.between(12, 14);
    self.wide = self.wall + dice.between(12, 13);
    self.tall = self.wall + 20;
    self.low = -3;
    self.high = self.tall + 1;
    self.enter = Port(face=2, along=4.0, floor=0);
    self.leaves = [
        Port(face=0, along=4.0, floor=0),
        Port(face=0, along=float(self.wide - 3), floor=self.wall + 5),
        Port(face=1, along=float(self.long // 2), floor=self.wall),
    ];
    visitor.place(self);
}

impl Battlement.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    w = self.wall;
    ground = build.room(
        1, 1, 0, self.long - 1, self.wide - 1, self.tall, variant=dice.below(3), sky=True
    );
    build.level(ground, w);
    wy = self.wide - 7;
    build.solid(1, wy, 0, self.long - 1, self.wide - 1, w);
    merlons(build, self.wide - 2, 9, self.long - 9, w);
    passage = build.room(7, wy + 2, 0, self.long - 7, wy + 5, 6);
    build.widen(passage, 8, wy, 0, 11, wy + 2, 6);
    build.widen(passage, self.long - 11, wy, 0, self.long - 8, wy + 2, 6);
    build.solid(1, wy - 3, 0, 6, wy, w + 4);
    build.solid(self.long - 6, wy - 3, 0, self.long - 1, wy, w + 4);
    build.solid(self.long - 6, wy, w, self.long - 1, self.wide - 1, w + 5);
    stair(build, self.long - 11, wy, w, 0, 5, 3);
    stair(build, 12, wy - w, 0, 1, w, 3);
    stair(build, self.long - 15, wy - w, 0, 1, w, 3);
    keep_row(build, ground, 11, wy, w, 1, 5);
    keep_row(build, ground, self.long - 16, wy, w, 1, 5);
    dx0 = 8;
    dx1 = self.long - 8;
    build.room(dx0, 1, -2, dx1, 4, 0);
    build.solid(dx0, 1, -2, dx0 + 1, 4, -1);
    build.solid(dx1 - 1, 1, -2, dx1, 4, -1);
    hurt(build, float(dx0 + 1), 1.0, -2.0, float(dx1 - 1), 4.0, -1.0, 10);
    spaced_boulders(
        build,
        dice,
        6,
        5,
        self.long - 6,
        wy - 3,
        0,
        dice.between(3, 5),
        [
            [0, 1, 6, 7],
            [10, wy - w - 2, 17, wy],
            [self.long - 17, wy - w - 2, self.long - 10, wy],
            [self.long - 6, 1, self.long, 7],
            [6, wy - 3, 12, wy],
            [self.long - 12, wy - 3, self.long - 6, wy],
        ],
    );
    build.doorway(ground, self.enter);
    for port in self.taken {
        build.doorway(ground, port);
    }
    auto_shutters(build, dice, self, self.taken, 0.4);
    into = build.touch(1.0, 1.0, 0.0, 4.0, 8.0, 6.0);
    guards(
        build,
        into,
        [[float(self.long // 2) + 0.5, 6.5], [float(self.long // 2) + 4.5, 7.5]],
        0,
        JAIL5_FOES.squad(dice, self.danger, 2),
        180.0,
    );
    up = build.touch(11.0, float(wy), float(w), 15.0, float(self.wide - 1), float(w + 6));
    guards(
        build,
        up,
        [[float(self.long) - 3.5, float(wy) - 1.5]],
        w + 4,
        JAIL5_FOES.squad(dice, self.danger, 1),
        180.0,
    );
    guards(
        build,
        up,
        [[float(self.long) - 10.5, float(wy) + 3.5]],
        0,
        JAIL5_FOES.squad(dice, self.danger, 1, True),
        180.0,
    );
    for index in range(dice.between(2, 3)) {
        build.foe(float(8 + index * 6) + 0.5, 6.5, 0, JAIL5_FOES.pick(dice, self.danger), 90.0);
    }
    build.foe(
        9.5,
        float(self.wide) - 3.5,
        w,
        "monster_soldier",
        0.0,
        patrol=[[9.5, float(self.wide) - 3.5], [float(self.long) - 12.5, float(self.wide) - 3.5]],
    );
    build.foe(
        float(self.long // 2) + 0.5,
        5.5,
        w + 5,
        JAIL5_FOES.pick(dice, self.danger, False, True),
        90.0,
    );
    build.supply(3.5, float(wy) - 1.5, w + 4, Q2_ARMOR, "q2");
    build.supply(float(self.long // 2) + 0.5, float(wy) + 3.5, 0, Q2_HEALTH, "q2");
}

impl Barracks.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Barracks";
    self.source = JAIL5;
    self.district = level_district(JAIL5);
    self.long = dice.between(30, 32);
    self.wide = dice.between(22, 24);
    self.gallery = dice.between(11, 12);
    self.by_lift = dice.chance(0.4);
    self.tall = self.gallery + 14;
    self.low = -1;
    self.high = self.tall + 1;
    middle = float(self.wide // 2);
    self.enter = Port(face=2, along=middle, floor=0);
    self.leaves = [
        Port(face=1, along=float(self.long // 2), floor=self.gallery),
        Port(face=0, along=middle, floor=0),
        Port(face=3, along=float(self.long // 2), floor=self.gallery),
        Port(face=0, along=float(self.wide - 3), floor=self.gallery),
    ];
    visitor.place(self);
}

impl Barracks.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    middle = self.wide // 2;
    g = self.gallery;
    hall = build.room(1, 1, 0, self.long - 1, self.wide - 1, self.tall, variant=dice.below(3));
    build.level(hall, g);
    build.solid(1, 1, g - 1, self.long - 1, 5, g);
    build.solid(1, self.wide - 5, g - 1, self.long - 1, self.wide - 1, g);
    build.solid(self.long - 5, 5, g - 1, self.long - 1, self.wide - 5, g);
    if self.by_lift {
        post_button(build, 9, 6, 0, 0) +>:Fires:+> called_lift(build, 5, 5, 8, 8, 0, g);
        keep_row(build, hall, 4, 4, g, 1, 6);
    } else {
        stair(build, 5, 5, 0, 0, g, 3);
        keep_row(build, hall, 3 + g, 4, g, 1, 4);
    }
    woken = build.touch(1.0, float(middle - 3), 0.0, 4.0, float(middle + 3), 6.0);
    sleepers = build.waiting();
    woken +>:Fires:+> sleepers;
    partition(build, hall, 6 + g, 3, 7 + g, self.wide - 1, 0, g - 1, [[middle - 2, middle + 2]]);
    for (index, x) in enumerate(range(8 + g, self.long - 7, 4)) {
        for y in [9, self.wide - 9] {
            build.solid(x, y, 0, x + 2, y + 2, 2);
            if (index + y) % 3 == 0 {
                build.foe(
                    float(x) + 1.0,
                    float(y) + 1.0,
                    2,
                    JAIL5_FOES.pick(dice, self.danger),
                    90.0,
                    waits=sleepers,
                );
            }
        }
    }
    for (index, x) in enumerate(range(10, self.long - 8, 5)) {
        build.solid(x, 1, 0, x + 5, 2, 4);
        build.solid(x + 2, 2, 0, x + 5, 3, 4);
        build.room(x, 1, 0, x + 2, 2, 3);
        build.breakable(float(x), 2.0, 0.0, float(x + 2), 3.0, 3.0, 15);
        build.supply(
            float(x) + 1.0, 1.5, 0, Q2_AMMO[index % len(Q2_AMMO)] if index > 0 else Q2_ARMOR, "q2"
        );
        if index == 0 {
            build.secret(float(x), 1.0, 0.0, float(x + 2), 3.0, 2.0);
        }
    }
    build.doorway(hall, self.enter);
    for port in self.taken {
        build.doorway(hall, port);
    }
    auto_shutters(build, dice, self, self.taken, 0.5);
    up = build.touch(float(self.long - 8), 1.0, float(g), float(self.long - 5), 5.0, float(g + 6));
    guards(
        build,
        up,
        [[float(self.long) - 3.0, float(middle) + 0.5]],
        g,
        JAIL5_FOES.squad(dice, self.danger, 1, True),
        180.0,
    );
    build.foe(
        6.5,
        float(self.wide) - 3.0,
        g,
        "monster_soldier",
        0.0,
        patrol=[
            [6.5, float(self.wide) - 3.0],
            [float(self.long) - 3.0, float(self.wide) - 3.0],
            [float(self.long) - 3.0, 3.0],
            [12.5, 3.0],
        ],
    );
    for index in range(dice.between(1, 2)) {
        build.foe(
            float(self.long) - 7.5,
            float(middle) - 2.5 + float(index) * 5.0,
            0,
            JAIL5_FOES.pick(dice, self.danger, index == 0),
            180.0,
        );
    }
    build.supply(float(self.long) - 3.0, 3.0, g, Q2_HEALTH, "q2");
    drip(build, float(self.long // 2) + 0.5, float(middle) + 0.5, float(self.tall) - 0.5, 3.0);
}

impl PowerTrench.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Power trench";
    self.source = JAIL5;
    self.district = level_district(JAIL5);
    self.long = dice.between(32, 34);
    self.wide = dice.between(19, 21);
    self.deep = dice.between(8, 9);
    self.drawn_bridge = dice.chance(0.5);
    self.tall = self.booth + 12;
    self.low = -self.deep - 2;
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

impl PowerTrench.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    middle = self.wide // 2;
    d = self.deep;
    room = build.room(1, 1, 0, self.long - 1, self.wide - 1, self.tall, variant=dice.below(3));
    build.level(room, self.booth);
    tx = 15;
    tw = self.width;
    build.pool(tx, 1, -d, tx + tw, self.wide - 1, 0, 2, False, True, True);
    current = hurt(build, float(tx), 1.0, float(-d), float(tx + tw), float(self.wide - 1), -1.0, 8);
    lane = middle - 2;
    if self.drawn_bridge {
        bridge = build.drawn(float(tx), float(lane), float(tx + tw), float(lane + 4), 0, d + 1);
    } else {
        build.solid(tx, lane, -1, tx + tw, lane + 4, 0);
    }
    for y in range(lane, lane + 4) {
        build.keep(room, tx - 1, y, 0);
        build.keep(room, tx + tw, y, 0);
    }
    build.solid(1, 1, self.booth - 1, 10, self.wide - 1, self.booth);
    stair(build, 10, 1, 0, 1, self.booth, 3);
    keep_row(build, room, 9, self.booth - 2, self.booth, 0, 3);
    build.solid(1, middle - 2, self.booth, 2, middle + 2, self.booth + 2);
    press = build.push(2.0, float(middle) + 0.5, float(self.booth) + 0.8, 0);
    press +>:Fires:+> current;
    if self.drawn_bridge {
        press +>:Fires:+> bridge;
        build.touch(
            float(tx - 3),
            float(lane),
            0.0,
            float(tx - 1),
            float(lane + 4),
            6.0,
            True,
            "The bridge is worked from the booth",
        );
    }
    press +>:Fires:+> build.objective("Current off");
    build.touch(
        float(tx - 3), 1.0, 0.0, float(tx - 1), float(lane), 6.0, True, "The water is live"
    );
    for (index, y) in enumerate([3, self.wide - 4]) {
        sparking(build, float(tx) - 0.2, float(y) + 0.5, -1.0, 2, 2.5 + float(index));
        sparking(build, float(tx + tw) + 0.2, float(y) + 0.5, -1.0, 0, 3.0 + float(index));
    }
    build.doorway(room, self.enter);
    for port in self.taken {
        build.doorway(room, port);
    }
    auto_shutters(build, dice, self, self.taken, 0.5);
    coming = build.touch(1.0, 1.0, 0.0, 4.0, float(self.wide - 1), 6.0);
    guards(build, coming, [[6.5, 4.5]], self.booth, JAIL5_FOES.squad(dice, self.danger, 1), 0.0);
    over = build.touch(float(tx + tw), float(lane), 0.0, float(tx + tw + 2), float(lane + 4), 6.0);
    guards(
        build,
        over,
        [[float(self.long) - 3.5, 3.5], [float(self.long) - 3.5, float(self.wide) - 3.5]],
        0,
        JAIL5_FOES.squad(dice, self.danger, 2, True),
        180.0,
    );
    build.foe(5.5, float(self.wide) - 3.5, self.booth, JAIL5_FOES.pick(dice, self.danger), 0.0);
    build.foe(
        float(tx + tw + 2) + 0.5,
        3.5,
        0,
        "monster_soldier",
        90.0,
        patrol=[
            [float(tx + tw + 2) + 0.5, 3.5],
            [float(tx + tw + 2) + 0.5, float(self.wide) - 3.5],
        ],
    );
    build.supply(float(self.long) - 2.5, float(middle) + 3.5, 0, Q2_HEALTH, "q2");
    build.supply(float(tx) + 3.5, float(self.wide) - 3.5, -d, "ammo_cells", "q2");
}

impl Armory.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Armory";
    self.source = JAIL5;
    self.district = level_district(JAIL5);
    self.long = dice.between(30, 32);
    self.wide = dice.between(20, 22);
    self.gallery = dice.between(11, 12);
    self.by_lift = dice.chance(0.4);
    self.tall = self.gallery + 14;
    self.low = -1;
    self.high = self.tall + 1;
    middle = float(self.wide // 2);
    self.enter = Port(face=2, along=middle, floor=0);
    self.leaves = [
        Port(face=0, along=middle, floor=0),
        Port(face=1, along=float(self.long // 2), floor=self.gallery),
        Port(face=3, along=float(self.long // 2), floor=self.gallery),
    ];
    visitor.place(self);
}

impl Armory.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    middle = self.wide // 2;
    g = self.gallery;
    hall = build.room(1, 1, 0, self.long - 1, self.wide - 1, self.tall, variant=dice.below(3));
    build.level(hall, g);
    build.solid(5, 1, g - 1, self.long - 1, 7, g);
    build.solid(5, self.wide - 7, g - 1, self.long - 1, self.wide - 1, g);
    build.solid(self.long - 5, 7, g - 1, self.long - 1, self.wide - 7, g);
    if self.by_lift {
        post_button(build, 1, 6, 0, 0) +>:Fires:+> called_lift(build, 2, 1, 5, 4, 0, g);
        keep_row(build, hall, 5, 1, g, 0, 5);
    } else {
        stair(build, 6 + g - 1, 7, 0, 2, g, 3);
        build.solid(5, 7, g - 1, 6, 10, g);
        keep_row(build, hall, 5, 6, g, 1, 3);
    }
    alarm: list[Cue] = [];
    for (index, x) in enumerate(range(9, self.long - 7, 5)) {
        if abs(x + 1 - self.long // 2) < 5 {
            continue;
        }
        for south in [True, False] {
            y_case = 1 if south else self.wide - 3;
            build.solid(x, y_case, g, x + 3, y_case + 2, g + 4);
            build.room(
                x, 1 if south else self.wide - 2, g, x + 2, 2 if south else self.wide - 1, g + 3
            );
            glass = build.breakable(
                float(x),
                2.0 if south else float(self.wide - 3),
                float(g),
                float(x + 2),
                3.0 if south else float(self.wide - 2),
                float(g + 3),
                10,
            );
            build.supply(
                float(x) + 1.0,
                1.5 if south else float(self.wide) - 1.5,
                g,
                Q2_AMMO[(index + 1) % len(Q2_AMMO)],
                "q2",
            );
            if not alarm {
                alarm.append(glass);
            }
        }
    }
    if alarm {
        charges(
            build,
            alarm[0],
            [
                [float(self.long // 2) + 0.5, float(middle) + 0.5, 1.0],
                [8.5, float(middle) + 3.5, 1.0],
            ],
            0.5,
        );
        guards(
            build,
            alarm[0],
            [
                [float(self.long) - 3.0, float(middle) + 0.5],
                [float(self.long // 2) + 0.5, float(self.wide) - 5.0],
            ],
            g,
            JAIL5_FOES.squad(dice, self.danger, 2, True),
            180.0,
        );
    }
    split = 7 + g;
    partition(
        build, hall, split, 1, split + 1, self.wide - 1, 0, g - 1, [[middle - 2, middle + 2]]
    );
    crate_heaps(
        build,
        dice,
        8,
        8,
        self.long - 11,
        self.wide - 8,
        0,
        dice.between(2, 4),
        [
            [0, middle - 3, 9, middle + 3],
            [split - 3, middle - 4, split + 4, middle + 4],
            [split, 0, split + 1, self.wide],
        ],
    );
    build.solid(self.long - 8, middle - 1, 0, self.long - 7, middle + 1, 3);
    hurt(
        build,
        float(self.long - 10),
        float(middle - 1),
        0.0,
        float(self.long - 8),
        float(middle + 1),
        1.0,
        6,
    );
    sparking(build, float(self.long - 8) - 0.2, float(middle) + 0.5, 2.0, 2, 2.0);
    build.doorway(hall, self.enter);
    for port in self.taken {
        build.doorway(hall, port);
    }
    auto_shutters(build, dice, self, self.taken, 0.5);
    for index in range(dice.between(2, 3)) {
        build.foe(
            float(10 + index * 5) + 0.5,
            float(middle) + (2.5 if index % 2 == 0 else 3.5),
            0,
            JAIL5_FOES.pick(dice, self.danger, index == 0),
            180.0,
        );
    }
    build.foe(
        7.5, 5.0, g, "monster_soldier", 0.0, patrol=[[7.5, 5.0], [float(self.long) - 3.0, 5.0]]
    );
    build.supply(2.5, float(self.wide) - 2.5, 0, Q2_HEALTH, "q2");
}

impl CaptainQuarters.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Captain quarters (" + ("gold" if self.key == "key_gold" else "silver") + ")";
    self.source = JAIL5;
    self.district = level_district(JAIL5);
    self.long = dice.between(22, 24);
    self.wide = 24;
    self.steps = dice.between(14, 18);
    self.tall = self.steps + 14;
    self.low = -1;
    self.high = self.tall + 1;
    self.enter = Port(face=2, along=12.0, floor=0);
    self.leaves = [];
    visitor.place(self);
}

impl CaptainQuarters.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    side = 4;
    cx = self.long // 2 + 1;
    cy = 14;
    hall = build.room(
        1, side + 1, 0, self.long - 1, self.wide - 1, self.tall, variant=dice.below(3), sky=True
    );
    build.level(hall, self.steps);
    build.doorway(hall, self.enter);
    build.solid(cx - 2, cy - 2, 0, cx + 2, cy + 2, self.steps);
    spiral(build, cx - 5, cy - 5, cx + 5, cy + 5, 0, self.steps, 3, 2, dice.below(8));
    taken = key_cue(build, self.key, float(cx), float(cy), self.steps);
    for (index, x) in enumerate([3, 8, 13] if dice.chance(0.5) else [4, 11]) {
        build.room(x, 1, 0, x + 3, side, 7);
        front = build.breakable(float(x), float(side), 0.0, float(x + 3), float(side + 1), 6.0, 30);
        taken +>:Fires:+> front;
        build.foe(float(x) + 1.5, 2.5, 0, JAIL5_FOES.pick(dice, self.danger, index == 0), 90.0);
    }
    charges(
        build,
        taken,
        [[float(cx) - 6.5, float(cy) + 0.5, 1.0], [float(cx) + 6.5, float(cy) + 0.5, 1.0]],
        0.6,
    );
    taken +>:Fires:+> build.objective("Pyramid key acquired. Return with it");
    guards(
        build,
        taken,
        [[2.5, float(self.wide) - 3.5]],
        0,
        JAIL5_FOES.squad(dice, self.danger, 1, True),
        0.0,
    );
    build.foe(
        float(cx) + 0.5,
        float(cy) + 6.5,
        0,
        "monster_soldier",
        180.0,
        patrol=[[float(cx) + 6.5, float(cy) + 6.5], [float(cx) - 5.5, float(cy) + 6.5]],
    );
    build.foe(
        float(cx) + 1.0, float(cy) + 1.0, self.steps, JAIL5_FOES.pick(dice, self.danger), 180.0
    );
    build.supply(2.5, float(side) + 2.5, 0, Q2_HEALTH, "q2");
}

impl GuardExit.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Guard exit" + (" (" + self.key[4:] + " door)" if self.key else "");
    self.source = JAIL5;
    self.district = level_district(JAIL5);
    self.long = dice.between(25, 27);
    self.wide = dice.between(18, 20);
    self.dais = dice.between(2, 3);
    self.tall = dice.between(28, 32);
    self.low = -3;
    self.high = self.tall + 1;
    self.enter = Port(face=2, along=float(self.wide // 2), floor=0);
    self.leaves = [];
    visitor.place(self);
}

impl GuardExit.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    middle = self.wide // 2;
    wall = 8;
    gate_yard(
        build,
        [dice.below(3), dice.below(3)],
        self.enter,
        self.long,
        self.wide,
        wall,
        0,
        self.tall,
        self.key,
    );
    dx = self.long - 8;
    build.solid(dx, middle - 4, 0, self.long - 1, middle + 4, self.dais);
    stair(build, dx - self.dais, middle - 2, 0, 0, self.dais, 4);
    build.way_out(float(dx) + 4.0, float(middle), self.dais);
    build.room(dx - 6, 2, -2, dx - 2, 6, 0);
    build.solid(dx - 6, 2, -2, dx - 5, 6, -1);
    hurt(build, float(dx - 5), 2.0, -2.0, float(dx - 2), 6.0, -1.0, 10);
    sparking(build, float(dx) - 4.0, 4.0, -1.0, 1, 1.5);
    come_out = build.touch(
        float(wall + 1), float(middle - 2), 0.0, float(wall + 3), float(middle + 2), 6.0
    );
    guards(
        build,
        come_out,
        [
            [float(self.long) - 3.5, float(middle) + 5.5],
            [float(self.long) - 3.5, float(middle) - 5.5],
            [float(dx) + 3.0, float(middle) + 2.5],
        ],
        0,
        JAIL5_FOES.squad(dice, self.danger, 3, True),
        180.0,
    );
    for index in range(dice.between(2, 3)) {
        build.foe(
            float(wall) - 3.5,
            2.5 + float(index) * 4.0,
            0,
            JAIL5_FOES.pick(dice, self.danger, index == 0),
            180.0,
        );
    }
    build.foe(
        float(wall) + 3.5,
        float(self.wide) - 3.5,
        0,
        "monster_soldier",
        0.0,
        patrol=[
            [float(wall) + 3.5, float(self.wide) - 3.5],
            [float(dx) - 2.5, float(self.wide) - 3.5],
        ],
    );
    build.foe(
        float(self.long // 2) + 0.5,
        float(middle) + 0.5,
        12,
        JAIL5_FOES.pick(dice, self.danger, False, True),
        180.0,
    );
    build.supply(2.5, 2.5, 0, Q2_HEALTH, "q2");
}

impl make_jail5(name: str, key: str) -> Prefab {
    if name == "courtyard" {
        return GuardCourtyard();
    }
    if name == "battlement" {
        return Battlement();
    }
    if name == "barracks" {
        return Barracks();
    }
    if name == "trench" {
        return PowerTrench();
    }
    if name == "armory" {
        return Armory();
    }
    if name == "captain" {
        return CaptainQuarters(key=key or "key_silver");
    }
    return GuardExit(key=key);
}
