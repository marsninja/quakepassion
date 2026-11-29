impl arena_foe(
    dice: Stream, danger: float, light: list[str], heavy: list[str], strong: bool = False
) -> str {
    return q1_foe(dice, q1_palette(heavy if strong else light, heavy, danger * 0.5));
}

impl ArenaEntry.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = self.label;
    self.district = level_district(self.source);
    self.long = dice.between(24, 26);
    self.wide = dice.between(18, 20);
    self.tall = dice.between(15, 18);
    self.low = -1;
    self.high = self.tall + 1;
    middle = float(self.wide // 2);
    self.enter = Port(face=2, along=middle, floor=0);
    self.leaves = [
        Port(face=0, along=middle, floor=0),
        Port(face=1, along=float(self.long - 5), floor=0),
        Port(face=3, along=float(self.long - 5), floor=0),
    ];
    visitor.place(self);
}

impl ArenaEntry.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    middle = self.wide // 2;
    hall = build.room(
        1, 1, 0, self.long - 1, self.wide - 1, self.tall, variant=dice.below(3), sky=self.sky
    );
    clear = [
        [0, middle - 3, 5, middle + 3],
        [self.long - 8, 0, self.long - 2, 4],
        [self.long - 8, self.wide - 4, self.long - 2, self.wide],
        [self.long - 5, middle - 3, self.long, middle + 3],
    ];
    pillars(build, 5, 4, self.long - 4, 5, 0, self.tall, 4, clear);
    pillars(build, 5, self.wide - 5, self.long - 4, self.wide - 4, 0, self.tall, 4, clear);
    for x in range(7, self.long - 8, 6) {
        build.solid(x, 1, 0, x + 2, 2, 1);
        build.solid(x, self.wide - 2, 0, x + 2, self.wide - 1, 1);
    }
    build.doorway(hall, self.enter);
    for port in self.taken {
        build.doorway(hall, port);
    }
    build.start(2.5, float(middle) + 0.5, 0, 0.0);
    build.supply(2.5, float(middle) - 1.5, 0, "ammo_shells", "q2");
    for index in range(dice.between(2, 3)) {
        build.foe(
            float(self.long // 2 + index * 3) + 0.5,
            float(middle) + (2.5 if index % 2 == 0 else -2.5),
            0,
            arena_foe(dice, self.danger, self.light, self.heavy),
            180.0,
        );
    }
    build.foe(
        float(self.long) - 3.5,
        float(middle) + 0.5,
        0,
        arena_foe(dice, self.danger, self.light, self.heavy, True),
        180.0,
    );
    build.supply(8.0, 1.5, 1, Q3_HEALTH, "q3");
    build.supply(8.0, float(self.wide) - 1.5, 1, Q3_ARMOR, "q3");
}

impl PadTower.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = self.label;
    self.district = level_district(self.source);
    self.long = dice.between(18, 20);
    self.wide = dice.between(14, 16);
    self.ledge = dice.between(8, 12);
    self.tall = self.ledge + 10;
    self.low = -1;
    self.high = self.tall + 1;
    middle = float(self.wide // 2);
    self.enter = Port(face=2, along=middle, floor=0);
    self.leaves = [
        Port(face=0, along=middle, floor=self.ledge),
        Port(face=1, along=float(self.long - 3), floor=self.ledge),
        Port(face=3, along=5.0, floor=0),
    ];
    visitor.place(self);
}

impl PadTower.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    middle = self.wide // 2;
    tower = build.room(
        1, 1, 0, self.long - 1, self.wide - 1, self.tall, variant=dice.below(3), sky=self.sky
    );
    build.level(tower, self.ledge);
    lx = self.long - 6;
    build.solid(lx, 1, self.ledge - 2, self.long - 1, self.wide - 1, self.ledge);
    build.jump_pad(
        float(lx) - 3.0, float(middle) + 0.5, 0, float(lx) + 1.0, float(middle) + 0.5, self.ledge
    );
    for y in range(2, self.wide - 2) {
        build.keep(tower, lx, y, self.ledge);
    }
    build.doorway(tower, self.enter);
    for port in self.taken {
        build.doorway(tower, port);
    }
    build.foe(
        float(self.long // 2) - 2.5,
        float(middle) + 3.5,
        0,
        arena_foe(dice, self.danger, self.light, self.heavy),
        180.0,
    );
    build.foe(
        float(self.long) - 3.0,
        3.5,
        self.ledge,
        arena_foe(dice, self.danger, self.light, self.heavy, True),
        180.0,
    );
    build.supply(float(self.long) - 2.5, float(self.wide) - 2.5, self.ledge, Q3_HEALTH, "q3");
    build.supply(2.5, 2.5, 0, "ammo_bullets", "q2");
}

impl ArenaAtrium.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = self.label;
    self.district = level_district(self.source);
    self.long = dice.between(28, 30);
    self.wide = dice.between(24, 26);
    self.balcony = dice.between(7, 9);
    self.tall = self.balcony + 13;
    self.low = -5;
    self.high = self.tall + 1;
    middle = float(self.wide // 2);
    self.enter = Port(face=2, along=middle, floor=0);
    self.leaves = [
        Port(face=1, along=float(self.long // 2), floor=self.balcony),
        Port(face=0, along=middle, floor=0),
        Port(face=3, along=float(self.long // 2), floor=self.balcony),
        Port(face=0, along=4.0, floor=0),
    ];
    visitor.place(self);
}

impl ArenaAtrium.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    cx = self.long // 2;
    cy = self.wide // 2;
    hall = build.room(
        1, 1, 0, self.long - 1, self.wide - 1, self.tall, variant=dice.below(3), sky=self.sky
    );
    build.level(hall, self.balcony);
    if self.liquid > 0 {
        build.pool(
            cx - 4,
            cy - 3,
            -4,
            cx + 4,
            cy + 3,
            0,
            self.liquid,
            False,
            self.liquid == 2,
            self.liquid == 2,
        );
    } else {
        build.widen(hall, cx - 4, cy - 3, -3, cx + 4, cy + 3, 0);
        stair(build, cx - 4 + 2, cy - 1, -3, 2, 3, 2);
        stair(build, cx + 4 - 3, cy - 1, -3, 0, 3, 2);
    }
    under = self.balcony - 1;
    build.solid(5, self.wide - 5, under, self.long - 1, self.wide - 1, self.balcony);
    build.solid(5, 1, under, self.long - 1, 5, self.balcony);
    build.jump_pad(8.0, float(self.wide) - 8.0, 0, 8.0, float(self.wide) - 4.0, self.balcony);
    build.jump_pad(float(self.long) - 8.0, 8.0, 0, float(self.long) - 8.0, 4.0, self.balcony);
    build.teleporter(
        float(self.long) - 3.5, float(self.wide) - 3.0, self.balcony, 3.0, float(cy) + 0.5, 0, 0.0
    );
    for x in range(6, self.long - 1) {
        build.keep(hall, x, self.wide - 5, self.balcony);
        build.keep(hall, x, 4, self.balcony);
    }
    build.doorway(hall, self.enter);
    for port in self.taken {
        build.doorway(hall, port);
    }
    for index in range(dice.between(3, 4)) {
        build.foe(
            float(cx - 8 + index * 5) + 0.5,
            float(cy) + (5.0 if index % 2 == 0 else -5.0),
            0,
            arena_foe(dice, self.danger, self.light, self.heavy),
            0.0,
        );
    }
    build.foe(
        float(cx) + 0.5,
        3.0,
        self.balcony,
        arena_foe(dice, self.danger, self.light, self.heavy, True),
        90.0,
    );
    build.supply(float(cx) - 4.0, float(self.wide) - 3.0, self.balcony, Q3_ARMOR, "q3");
    build.supply(2.5, 2.5, 0, Q3_HEALTH, "q3");
}

impl ArenaVault.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = self.label + " (" + ("gold" if self.key == "key_gold" else "silver") + ")";
    self.district = level_district(self.source);
    self.long = dice.between(18, 20);
    self.hall_wide = dice.between(16, 18);
    self.wide = self.hall_wide + 4;
    self.ledge = dice.between(7, 9);
    self.tall = self.ledge + 9;
    self.low = -1;
    self.high = self.tall + 1;
    self.enter = Port(face=2, along=float(self.hall_wide // 2), floor=0);
    self.leaves = [];
    visitor.place(self);
}

impl ArenaVault.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    side = self.hall_wide - 1;
    cy = side // 2;
    hall = build.room(1, 1, 0, self.long - 1, side, self.tall, variant=dice.below(3));
    build.level(hall, self.ledge);
    build.doorway(hall, self.enter);
    lx = self.long - 6;
    build.solid(lx, 1, self.ledge - 2, self.long - 1, side, self.ledge);
    for y in range(2, side - 1) {
        build.keep(hall, lx, y, self.ledge);
    }
    build.jump_pad(
        float(lx) - 3.0, float(cy) + 0.5, 0, float(lx) + 1.0, float(cy) + 0.5, self.ledge
    );
    key_ambush(
        build,
        self.key,
        float(self.long) - 3.0,
        float(cy) + 0.5,
        self.ledge,
        side,
        0,
        [2, lx - 5],
        [
            arena_foe(dice, self.danger, self.light, self.heavy, True),
            arena_foe(dice, self.danger, self.light, self.heavy),
        ],
    );
    build.foe(
        float(self.long) - 3.0,
        3.0,
        self.ledge,
        arena_foe(dice, self.danger, self.light, self.heavy),
        180.0,
    );
    build.supply(2.5, 2.5, 0, Q3_HEALTH, "q3");
}

impl ArenaPortal.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = self.label + (" (" + self.key[4:] + " door)" if self.key else "");
    self.district = level_district(self.source);
    self.long = dice.between(22, 24);
    self.wide = dice.between(16, 18);
    self.tall = dice.between(15, 17);
    self.low = -1;
    self.high = self.tall + 1;
    self.enter = Port(face=2, along=float(self.wide // 2), floor=0);
    self.leaves = [];
    visitor.place(self);
}

impl ArenaPortal.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    middle = self.wide // 2;
    wall = 8;
    gate_into(
        build, dice, self.enter, self.long, self.wide, wall, 0, self.tall, self.key, self.sky
    );
    dx = self.long - 6;
    build.solid(dx, middle - 4, 0, self.long - 1, middle + 4, 2);
    stair(build, dx - 2, middle - 2, 0, 0, 2, 4);
    for y in [middle - 5, middle + 4] {
        build.solid(dx - 3, y, 0, dx - 2, y + 1, 10);
    }
    build.way_out(float(self.long) - 3.0, float(middle), 2);
    for index in range(dice.between(2, 3)) {
        build.foe(
            float(wall) - 3.5,
            2.5 + float(index) * 4.0,
            0,
            arena_foe(dice, self.danger, self.light, self.heavy, index == 0),
            180.0,
        );
    }
    build.foe(
        float(dx) - 4.5, 2.5, 0, arena_foe(dice, self.danger, self.light, self.heavy, True), 180.0
    );
    build.supply(2.5, 2.5, 0, Q3_HEALTH, "q3");
}
