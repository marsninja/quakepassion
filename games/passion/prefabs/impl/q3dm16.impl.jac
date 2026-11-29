impl BounceLanding.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Bouncy landing";
    self.source = Q3DM16;
    self.district = level_district(Q3DM16);
    self.long = dice.between(26, 28);
    self.wide = dice.between(20, 22);
    self.tall = dice.between(58, 62);
    self.bridged = dice.chance(0.4);
    self.ledges = dice.chance(0.6);
    self.low = -13;
    self.high = self.tall + 1;
    middle = float(self.wide // 2);
    self.enter = vista(2, middle, 0);
    self.leaves = [
        Port(face=0, along=middle, floor=0),
        Port(face=3, along=float(self.long - 4), floor=0),
        Port(face=0, along=float(self.wide - 4), floor=6),
        Port(face=1, along=4.0, floor=0),
    ];
    visitor.place(self);
}

impl BounceLanding.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    lo = -12;
    mid = self.wide // 2;
    p1x = self.long - 11;
    sky = build.room(
        1, 1, lo, self.long - 1, self.wide - 1, self.tall, variant=dice.below(3), sky=True
    );
    daylight(build, 1, 1, self.long - 1, self.wide - 1, [lo, 0]);
    build.level(sky, 0);
    build.level(sky, 6);
    build.solid(1, 1, lo, 8, self.wide - 1, 0);
    build.solid(11, mid - 3, lo, p1x, mid + 3, 0);
    build.solid(self.long - 8, 1, lo, self.long - 1, self.wide - 1, 0);
    keep_box(build, sky, 7, mid - 3, 8, mid + 3, 0);
    keep_box(build, sky, 11, mid - 3, 12, mid + 3, 0);
    keep_box(build, sky, p1x - 1, mid - 3, p1x, mid + 3, 0);
    keep_box(build, sky, self.long - 8, mid - 3, self.long - 7, mid + 3, 0);
    if self.bridged {
        deck(build, 8, mid - 1, 11, mid + 2, 0);
        deck(build, p1x, mid - 1, self.long - 8, mid + 2, 0);
    }
    guards = build.waiting();
    pit_fall(build, 8, 1, self.long - 8, self.wide - 1, lo, "The ground burns", guards);
    pad_to(build, 11.0, float(mid + 5), lo, 4.0, float(mid + 5), 0);
    keep_box(build, sky, 7, mid + 4, 8, mid + 7, 0);
    pad_to(
        build, float(self.long - 11), float(mid - 5), lo, float(self.long) - 4.0, float(mid - 5), 0
    );
    keep_box(build, sky, self.long - 8, mid - 7, self.long - 7, mid - 4, 0);
    deck(build, self.long - 8, self.wide - 8, self.long - 1, self.wide - 1, 6);
    pad_to(
        build,
        float(p1x - 3),
        float(mid) + 1.5,
        0,
        float(self.long) - 4.0,
        float(self.wide) - 4.0,
        6,
    );
    keep_box(build, sky, self.long - 8, self.wide - 8, self.long - 7, self.wide - 1, 6);
    keep_box(build, sky, self.long - 6, self.wide - 8, self.long - 3, self.wide - 7, 6);
    if self.ledges {
        build.level(sky, 4);
        for (y0, y1, py) in [(1, 4, 2.5), (self.wide - 4, self.wide - 1, float(self.wide) - 2.5)] {
            deck(build, 9, y0, self.long - 9, y1, 4);
            pad_to(build, 6.0, py, 0, 11.0, py, 4);
            keep_box(build, sky, 9, y0, 10, y1, 4);
            keep_box(build, sky, self.long - 10, y0, self.long - 9, y1, 4);
            keep_box(build, sky, self.long - 8, y0, self.long - 7, y1, 0);
        }
    }
    build.doorway(sky, self.enter);
    for port in self.taken {
        build.doorway(sky, port);
    }
    build.start(2.5, float(mid) + 0.5, 0, 0.0);
    build.supply(2.5, float(mid) - 1.5, 0, "ammo_shells", "q2");
    middle = build.touch(11.0, float(mid - 3), 0.0, float(p1x), float(mid + 3), 6.0);
    middle +>:Fires:+> guards;
    build.foe(
        float(self.long) - 3.5,
        float(mid) - 2.5,
        0,
        BOUNCE_FOES.pick(dice, self.danger, True),
        180.0,
        waits=guards,
    );
    build.foe(
        float(self.long) - 3.5, float(self.wide) - 3.5, 6, "monster_wizard", 180.0, waits=guards
    );
    build.foe(
        float(self.long) - 4.5, float(mid) + 1.5, 0, BOUNCE_FOES.pick(dice, self.danger), 180.0
    );
    build.foe(13.5, float(mid) - 1.5, 0, "monster_army", 180.0);
    build.foe(4.5, 3.5, 0, "monster_army", 0.0, patrol=[[4.5, 3.5], [4.5, float(self.wide) - 3.5]]);
    build.supply(float(self.long) - 3.0, float(self.wide) - 6.0, 6, Q3_ARMOR, "q3");
    build.supply(float(p1x) - 2.5, float(mid) - 2.0, 0, Q3_HEALTH, "q3");
}

impl BounceSteps.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Bouncy steps";
    self.source = Q3DM16;
    self.district = level_district(Q3DM16);
    self.long = dice.between(32, 34);
    self.wide = dice.between(16, 18);
    self.long_pad = dice.chance(0.6);
    self.perch = dice.chance(0.5);
    self.tall = dice.between(60, 62);
    self.low = -13;
    self.high = self.tall + 1;
    middle = float(self.wide // 2);
    self.enter = vista(2, middle, 0);
    self.leaves = [
        Port(face=0, along=middle, floor=12),
        Port(face=3, along=12.0, floor=4),
        Port(face=1, along=22.0, floor=8),
    ];
    visitor.place(self);
}

impl BounceSteps.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    lo = -12;
    mid = self.wide // 2;
    p3 = 28;
    sky = build.room(
        1, 1, lo, self.long - 1, self.wide - 1, self.tall, variant=dice.below(3), sky=True
    );
    daylight(build, 1, 1, self.long - 1, self.wide - 1, [lo, 0, 8]);
    for z in [0, 4, 8, 12] {
        build.level(sky, z);
    }
    build.solid(1, 1, lo, 7, self.wide - 1, 0);
    build.solid(9, 1, lo, 17, 8, 4);
    build.solid(19, self.wide - 8, lo, 26, self.wide - 1, 8);
    build.solid(p3, 1, lo, self.long - 1, self.wide - 1, 12);
    pad_to(build, 4.0, 4.5, 0, 10.5, 4.5, 4);
    keep_box(build, sky, 6, 2, 7, 8, 0);
    keep_box(build, sky, 9, 2, 10, 8, 4);
    pad_to(build, 14.0, 5.5, 4, 21.0, float(self.wide) - 4.5, 8);
    keep_box(build, sky, 16, 2, 17, 8, 4);
    keep_box(build, sky, 19, self.wide - 8, 20, self.wide - 1, 8);
    pad_to(build, 23.0, float(self.wide) - 4.5, 8, float(self.long) - 3.0, float(mid) + 0.5, 12);
    keep_box(build, sky, 25, self.wide - 8, 26, self.wide - 1, 8);
    keep_box(build, sky, p3, self.wide - 8, p3 + 1, self.wide - 1, 12);
    if self.long_pad {
        pad_to(
            build,
            4.0,
            float(self.wide) - 3.5,
            0,
            float(self.long) - 3.0,
            float(self.wide) - 3.5,
            12,
        );
        keep_box(build, sky, 6, self.wide - 6, 7, self.wide - 1, 0);
    }
    if self.perch {
        build.level(sky, 18);
        deck(build, self.long - 4, 1, self.long - 1, 7, 18);
        pad_to(build, float(self.long - 7), 4.0, 12, float(self.long) - 2.5, 4.0, 18);
        keep_box(build, sky, self.long - 4, 2, self.long - 3, 6, 18);
        build.supply(float(self.long) - 2.5, 2.5, 18, Q3_ARMOR, "q3");
    }
    guards = build.waiting();
    pit_fall(build, 7, 1, p3, self.wide - 1, lo, "The ground burns", guards);
    pad_to(build, 10.0, float(self.wide) - 3.5, lo, 4.0, float(self.wide) - 6.5, 0);
    pad_to(build, 25.0, 4.0, lo, float(self.long) - 3.0, 4.0, 12);
    keep_box(build, sky, p3, 2, p3 + 1, 6, 12);
    build.doorway(sky, self.enter);
    for port in self.taken {
        build.doorway(sky, port);
    }
    top = build.touch(19.0, float(self.wide - 8), 8.0, 26.0, float(self.wide - 1), 14.0);
    top +>:Fires:+> guards;
    build.foe(
        float(self.long) - 3.5,
        3.5,
        12,
        BOUNCE_FOES.pick(dice, self.danger, True),
        180.0,
        waits=guards,
    );
    build.foe(
        float(self.long) - 3.5,
        float(self.wide) - 3.5,
        12,
        BOUNCE_FOES.pick(dice, self.danger),
        180.0,
        waits=guards,
    );
    build.foe(12.5, 2.5, 4, "monster_army", 0.0);
    build.foe(22.5, float(self.wide) - 2.5, 8, BOUNCE_FOES.pick(dice, self.danger), 180.0);
    build.foe(float(mid) + 4.0, float(mid) + 2.5, 2, "monster_wizard", 0.0);
    build.supply(12.5, 6.0, 4, Q3_HEALTH, "q3");
    build.supply(float(self.long) - 5.5, float(mid) + 3.5, 12, Q3_HEALTH, "q3");
}

impl BounceRing.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Bouncy ring";
    self.source = Q3DM16;
    self.district = level_district(Q3DM16);
    self.long = dice.between(28, 30);
    self.wide = self.long;
    self.both = dice.chance(0.6);
    self.tall = dice.between(58, 62);
    self.low = -3;
    self.high = self.tall + 1;
    cx = float(self.long // 2);
    self.enter = vista(2, float(self.wide // 2), 0);
    self.leaves = [
        vista(0, float(self.wide // 2), 0),
        Port(face=1, along=cx + 6.0, floor=8 if self.both else 0),
        Port(face=3, along=cx + 6.0, floor=8),
    ];
    visitor.place(self);
}

impl BounceRing.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    cx = self.long // 2;
    cy = self.wide // 2;
    sky = build.room(
        1, 1, 0, self.long - 1, self.wide - 1, self.tall, variant=dice.below(3), sky=True
    );
    daylight(build, 1, 1, self.long - 1, self.wide - 1, [0, 8]);
    build.level(sky, 8);
    m0 = 8;
    m1 = self.long - 8;
    for strip in [
        [m0, m0, m1, m0 + 1],
        [m0, m1 - 1, m1, m1],
        [m0, m0 + 1, m0 + 1, m1 - 1],
        [m1 - 1, m0 + 1, m1, m1 - 1],
    ] {
        build.pool(strip[0], strip[1], -2, strip[2], strip[3], 0, 4, False, False);
        hurt(build, float(strip[0]), float(strip[1]), -2.0, float(strip[2]), float(strip[3]), 0.0);
    }
    keep_box(build, sky, m0 - 1, m0 - 1, m1 + 1, m0, 0);
    keep_box(build, sky, m0 - 1, m1, m1 + 1, m1 + 1, 0);
    keep_box(build, sky, m0 - 1, m0, m0, m1, 0);
    keep_box(build, sky, m1, m0, m1 + 1, m1, 0);
    keep_box(build, sky, m0 + 1, m0 + 1, m1 - 1, m0 + 2, 0);
    keep_box(build, sky, m0 + 1, m1 - 2, m1 - 1, m1 - 1, 0);
    keep_box(build, sky, m0 + 1, m0 + 2, m0 + 2, m1 - 2, 0);
    keep_box(build, sky, m1 - 2, m0 + 2, m1 - 1, m1 - 2, 0);
    build.solid(cx - 2, cy - 2, 0, cx + 2, cy + 2, 8);
    keep_box(build, sky, cx - 2, cy - 2, cx - 1, cy + 2, 8);
    keep_box(build, sky, cx + 1, cy - 2, cx + 2, cy + 2, 8);
    sides: list[list[int]] = [[1, 4, 7, 4, cy - 2]];
    if self.both {
        sides.append([self.wide - 4, self.wide - 1, self.wide - 7, cy + 2, self.wide - 4]);
    }
    for side in sides {
        land_y = float(side[0] + side[1]) * 0.5;
        deck(build, 1, side[0], self.long - 1, side[1], 8);
        pad_to(build, 5.0, float(side[2]), 0, 5.0, land_y, 8);
        pad_to(build, float(self.long - 5), float(side[2]), 0, float(self.long - 5), land_y, 8);
        keep_box(build, sky, 4, side[0], 7, side[1], 8);
        keep_box(build, sky, self.long - 6, side[0], self.long - 3, side[1], 8);
        deck(build, cx - 1, side[3], cx + 2, side[4], 8);
    }
    build.doorway(sky, self.enter);
    for port in self.taken {
        build.doorway(sky, port);
    }
    base = wake_on(build, float(cx - 2), float(cy - 2), float(cx + 2), float(cy + 2), 8.0);
    build.foe(
        float(cx) - 4.5, float(cy) + 4.5, 0, BOUNCE_FOES.pick(dice, self.danger), 0.0, waits=base
    );
    build.foe(
        float(cx) + 4.5,
        float(cy) - 4.5,
        0,
        BOUNCE_FOES.pick(dice, self.danger, True),
        180.0,
        waits=base,
    );
    build.foe(float(cx) + 0.5, 2.5, 8, BOUNCE_FOES.pick(dice, self.danger), 90.0);
    build.foe(
        3.5,
        float(cy) + 4.5,
        0,
        "monster_army",
        0.0,
        patrol=[[3.5, float(cy) + 4.5], [3.5, float(cy) - 4.5]],
    );
    build.foe(float(cx) + 0.5, float(cy) + 6.5, 4, "monster_wizard", 180.0);
    build.supply(float(cx) + 0.5, float(cy) + 0.5, 8, Q3_ARMOR, "q3");
    build.supply(float(cx) - 4.5, float(cy) - 4.5, 0, Q3_HEALTH, "q3");
}

impl BounceArena.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Bouncy arena";
    self.source = Q3DM16;
    self.district = level_district(Q3DM16);
    self.long = dice.between(30, 32);
    self.wide = dice.between(26, 28);
    self.tall = dice.between(58, 62);
    self.padded = dice.chance(0.4);
    self.low = -15;
    self.high = self.tall + 1;
    cy = float(self.wide // 2);
    cx = float(self.long // 2);
    self.enter = vista(2, cy, 0);
    self.leaves = [
        vista(0, cy, 0),
        Port(face=1, along=cx, floor=8),
        Port(face=3, along=cx, floor=8),
        Port(face=0, along=3.0, floor=0),
    ];
    visitor.place(self);
}

impl BounceArena.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    lo = -14;
    cx = self.long // 2;
    cy = self.wide // 2;
    sky = build.room(
        1, 1, lo, self.long - 1, self.wide - 1, self.tall, variant=dice.below(3), sky=True
    );
    daylight(build, 1, 1, self.long - 1, self.wide - 1, [lo, 0]);
    build.level(sky, 0);
    build.level(sky, 8);
    build.solid(1, 1, lo, 7, self.wide - 1, 0);
    build.solid(self.long - 7, 1, lo, self.long - 1, self.wide - 1, 0);
    build.solid(cx - 4, cy - 4, lo, cx + 4, cy + 4, 0);
    if self.padded {
        pad_to(build, 4.0, float(cy) + 2.5, 0, float(cx) - 2.0, float(cy) + 2.5, 0);
        keep_box(build, sky, 6, cy + 1, 7, cy + 4, 0);
        keep_box(build, sky, cx - 4, cy + 1, cx - 3, cy + 4, 0);
    } else {
        deck(build, 7, cy + 1, cx - 4, cy + 4, 0);
    }
    deck(build, cx + 4, cy + 1, self.long - 7, cy + 4, 0);
    deck(build, 7, 1, self.long - 7, 4, 8);
    deck(build, 7, self.wide - 4, self.long - 7, self.wide - 1, 8);
    pad_to(build, float(cx), float(cy - 1), 0, float(cx), 2.5, 8);
    keep_box(build, sky, cx - 1, 3, cx + 2, 4, 8);
    pad_to(build, 4.0, float(self.wide) - 2.5, 0, 9.0, float(self.wide) - 2.5, 8);
    keep_box(build, sky, 7, self.wide - 4, 8, self.wide - 1, 8);
    keep_box(build, sky, self.long - 8, 1, self.long - 7, 4, 8);
    keep_box(build, sky, self.long - 8, self.wide - 4, self.long - 7, self.wide - 1, 8);
    keep_box(build, sky, 7, 1, 8, 4, 8);
    guards = build.waiting();
    pit_fall(build, 7, 1, self.long - 7, self.wide - 1, lo, "The ground burns", guards);
    pad_to(build, float(cx - 7), float(cy - 2), lo, float(cx) - 1.5, float(cy - 2), 0);
    keep_box(build, sky, cx - 4, cy - 3, cx - 3, cy, 0);
    pad_to(
        build, float(self.long - 10), float(cy - 6), lo, float(self.long) - 3.5, float(cy - 6), 0
    );
    keep_box(build, sky, self.long - 7, cy - 8, self.long - 6, cy - 4, 0);
    build.doorway(sky, self.enter);
    for port in self.taken {
        build.doorway(sky, port);
    }
    middle = build.touch(float(cx - 4), float(cy - 4), 0.0, float(cx + 4), float(cy + 4), 6.0);
    middle +>:Fires:+> guards;
    build.foe(float(cx) + 5.5, 2.5, 8, BOUNCE_FOES.pick(dice, self.danger), 90.0, waits=guards);
    build.foe(
        float(cx) - 5.5,
        float(self.wide) - 2.5,
        8,
        BOUNCE_FOES.pick(dice, self.danger, True),
        270.0,
        waits=guards,
    );
    build.foe(
        float(cx) + 2.5, float(cy) - 2.5, 0, BOUNCE_FOES.pick(dice, self.danger, True), 180.0
    );
    build.foe(
        float(self.long) - 3.5, float(cy) + 0.5, 0, BOUNCE_FOES.pick(dice, self.danger), 180.0
    );
    build.foe(4.5, 4.5, 0, "monster_army", 0.0);
    build.foe(float(cx) + 0.5, float(cy) + 7.5, 4, "monster_wizard", 0.0);
    build.supply(float(cx) - 2.5, float(cy) + 0.5, 0, Q3_ARMOR, "q3");
    build.supply(float(self.long) - 3.0, 3.0, 0, Q3_HEALTH, "q3");
    build.supply(float(cx) - 4.5, 2.5, 8, Q3_HEALTH, "q3");
}

impl BounceVault.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Bouncy vault (" + ("gold" if self.key == "key_gold" else "silver") + ")";
    self.source = Q3DM16;
    self.district = level_district(Q3DM16);
    self.long = dice.between(24, 26);
    self.hall_wide = dice.between(16, 18);
    self.wide = self.hall_wide + 4;
    self.tower = dice.chance(0.5);
    self.tall = dice.between(58, 62);
    self.low = -11;
    self.high = self.tall + 1;
    self.enter = vista(2, float(self.hall_wide // 2), 0);
    self.leaves = [];
    visitor.place(self);
}

impl BounceVault.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    lo = -10;
    side = self.hall_wide - 1;
    cy = side // 2;
    room = build.room(1, 1, lo, self.long - 1, side, self.tall, variant=dice.below(3), sky=True);
    daylight(build, 1, 1, self.long - 1, side, [lo, 0]);
    build.level(room, 0);
    build.level(room, 4);
    build.level(room, 8);
    build.doorway(room, self.enter);
    build.solid(1, 1, lo, 7, side, 0);
    guards = build.waiting();
    taken: Cue | None = None;
    if self.tower {
        build.level(room, 6);
        build.level(room, 12);
        build.solid(8, 1, lo, self.long - 1, side, 6);
        build.pool(7, 1, lo, 8, side, 0, 4, True, False);
        keep_box(build, room, 6, 1, 7, side, 0);
        keep_box(build, room, 8, 1, 9, side, 6);
        pad_to(build, 4.0, float(cy) + 0.5, 0, 12.0, float(cy) + 0.5, 6);
        deck(build, self.long - 6, 1, self.long - 1, side, 12);
        pad_to(
            build,
            float(self.long - 9),
            float(cy) + 0.5,
            6,
            float(self.long) - 3.0,
            float(cy) + 0.5,
            12,
        );
        keep_box(build, room, self.long - 6, cy - 1, self.long - 5, cy + 2, 12);
        keep_box(build, room, self.long - 6, side - 4, self.long - 5, side - 1, 12);
        taken = key_taken(build, self.key, float(self.long) - 3.0, float(side) - 3.0, 12);
        build.foe(
            float(self.long) - 10.5,
            float(side) - 3.5,
            6,
            BOUNCE_FOES.pick(dice, self.danger),
            180.0,
            waits=guards,
        );
    } else {
        build.solid(9, 1, lo, 17, 8, 4);
        build.solid(19, side - 8, lo, self.long - 1, side, 8);
        pad_to(build, 4.0, 4.5, 0, 11.0, 4.5, 4);
        keep_box(build, room, 6, 2, 7, 8, 0);
        keep_box(build, room, 9, 2, 10, 8, 4);
        pad_to(build, 14.0, 5.5, 4, 21.5, float(side) - 4.0, 8);
        keep_box(build, room, 16, 2, 17, 8, 4);
        keep_box(build, room, 19, side - 8, 20, side, 8);
        pit_fall(build, 7, 1, self.long - 1, side, lo, "The ground burns", guards);
        pad_to(build, 10.0, float(side) - 3.0, lo, 4.0, float(side) - 3.0, 0);
        keep_box(build, room, 6, side - 5, 7, side - 1, 0);
        taken = key_taken(build, self.key, float(self.long) - 3.0, float(side) - 3.0, 8);
        build.foe(12.5, 3.5, 4, "monster_army", 0.0);
        build.foe(
            float(self.long) - 3.5,
            float(side) - 6.5,
            8,
            BOUNCE_FOES.pick(dice, self.danger),
            180.0,
            waits=guards,
        );
        build.foe(14.0, float(side) - 3.0, 2, "monster_wizard", 0.0);
    }
    if taken is not None {
        closets(build, taken, side, 0, [2], [BOUNCE_FOES.pick(dice, self.danger, True)]);
    }
    if taken is not None {
        taken +>:Fires:+> guards;
        taken +>:Fires:+> build.summon(
            8, side + 1, 0, BOUNCE_FOES.pick(dice, self.danger), 3.5, float(cy) + 0.5, 0, 0.0
        );
    }
    build.foe(5.5, 2.5, 0, "monster_army", 0.0, waits=guards);
    build.supply(2.5, 2.5, 0, Q3_HEALTH, "q3");
    build.supply(15.0, 2.5, 4, Q3_HEALTH, "q3");
}

impl BounceExit.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Bouncy exit" + (" (" + self.key[4:] + " door)" if self.key else "");
    self.source = Q3DM16;
    self.district = level_district(Q3DM16);
    self.long = dice.between(32, 34);
    self.wide = dice.between(18, 20);
    self.tall = dice.between(58, 62);
    self.zig = dice.chance(0.5);
    self.long_pad = dice.chance(0.5);
    self.low = -11;
    self.high = self.tall + 1;
    self.enter = Port(face=2, along=float(self.wide // 2), floor=0);
    self.leaves = [];
    visitor.place(self);
}

impl BounceExit.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    lo = -10;
    mid = self.wide // 2;
    wall = 8;
    room = gate_into(
        build, dice, self.enter, self.long, self.wide, wall, 0, self.tall, self.key, True
    );
    daylight(build, wall + 1, 1, self.long - 1, self.wide - 1, [lo, 0, 12]);
    build.level(room, 6);
    build.level(room, 12);
    build.widen(room, wall + 1, 1, lo, self.long - 1, self.wide - 1, 0);
    build.solid(wall + 1, 1, lo, 15, self.wide - 1, 0);
    p0 = self.wide - 8 if self.zig else mid - 3;
    py = float(p0) + 3.5;
    build.solid(18, p0, lo, 26, p0 + 7, 6);
    build.solid(28, 1, lo, self.long - 1, self.wide - 1, 12);
    pad_to(build, 12.0, py, 0, 20.0, py, 6);
    keep_box(build, room, 14, p0 + 2, 15, p0 + 5, 0);
    keep_box(build, room, 18, p0 + 2, 19, p0 + 5, 6);
    pad_to(build, 23.0, py, 6, float(self.long) - 3.5, float(mid) + 3.5, 12);
    keep_box(build, room, 25, p0 + 1, 26, p0 + 6, 6);
    if self.long_pad {
        pad_to(
            build,
            11.0,
            float(self.wide) - 3.0 if not self.zig else 6.0,
            0,
            float(self.long) - 3.0,
            float(self.wide) - 3.0 if not self.zig else 3.0,
            12,
        );
    }
    keep_box(build, room, 28, mid - 2, 29, mid + 3, 12);
    build.way_out(float(self.long) - 3.0, float(mid) - 2.0, 12);
    guards = build.waiting();
    pit_fall(build, 15, 1, 28, self.wide - 1, lo, "The ground burns", guards);
    gy = float(self.wide) - 3.0 if not self.zig else 3.0;
    if not self.zig and self.long_pad {
        gy = 3.0;
    }
    pad_to(build, 18.0, gy, lo, 12.0, gy, 0);
    keep_box(build, room, 14, int(gy) - 2, 15, int(gy) + 2, 0);
    inside = build.touch(
        float(wall + 1), float(mid - 2), 0.0, float(wall + 3), float(mid + 2), 6.0
    );
    inside +>:Fires:+> guards;
    build.foe(
        float(self.long) - 3.0,
        3.0,
        12,
        BOUNCE_FOES.pick(dice, self.danger, True),
        180.0,
        waits=guards,
    );
    build.foe(22.0, py - 2.0, 6, BOUNCE_FOES.pick(dice, self.danger), 180.0, waits=guards);
    for index in range(dice.between(2, 3)) {
        build.foe(
            float(wall) - 3.5,
            2.5 + float(index) * 4.0,
            0,
            BOUNCE_FOES.pick(dice, self.danger, index == 0),
            180.0,
        );
    }
    build.foe(21.0, float(self.wide) - 3.0, 4, "monster_wizard", 180.0);
    build.supply(2.5, 2.5, 0, Q3_HEALTH, "q3");
    build.supply(float(self.long) - 3.0, float(self.wide) - 3.0, 12, Q3_HEALTH, "q3");
}

impl make_q3dm16(name: str, key: str) -> Prefab {
    if name == "landing" {
        return BounceLanding();
    }
    if name == "steps" {
        return BounceSteps();
    }
    if name == "ring" {
        return BounceRing();
    }
    if name == "arena" {
        return BounceArena();
    }
    if name == "vault" {
        return BounceVault(key=key or "key_silver");
    }
    return BounceExit(key=key);
}
