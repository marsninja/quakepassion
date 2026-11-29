impl deva_traps(build: Raising, fired: Cue, xs: list[int], line: float, z: float, out: int) {
    for (index, x) in enumerate(xs) {
        late = build.delay(0.4 + 0.6 * float(index));
        fired +>:Fires:+> late;
        late +>:Fires:+> build.spikes(float(x) + 0.5, line, z, out);
    }
}

impl DevaDock.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Deva dock";
    self.source = Q3DM11;
    self.district = level_district(Q3DM11);
    self.long = dice.between(24, 28);
    self.wide = dice.between(18, 20);
    self.tall = dice.between(20, 24);
    self.lifted = dice.chance(0.4);
    self.grated = dice.chance(0.7);
    self.low = -7;
    self.high = self.tall + 1;
    middle = float(self.wide // 2);
    self.enter = Port(face=2, along=middle, floor=0);
    self.leaves = [
        Port(face=0, along=middle, floor=5),
        Port(face=1, along=float(self.long - 4), floor=5),
        Port(face=3, along=6.0, floor=-6),
        Port(face=1, along=8.0, floor=0),
    ];
    visitor.place(self);
}

impl DevaDock.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    mid = self.wide // 2;
    p = 5;
    bay = build.room(1, 1, 0, self.long - 1, self.wide - 1, self.tall, variant=dice.below(3));
    build.level(bay, p);
    build.level(bay, -6);
    build.solid(self.long - 6, 1, 0, self.long - 1, self.wide - 1, p);
    if self.lifted {
        lift(build, self.long - 9, mid - 1, self.long - 6, mid + 2, 0, p);
        keep_box(build, bay, self.long - 6, mid - 1, self.long - 5, mid + 2, p);
    } else {
        stair(build, self.long - 11, mid - 2, 0, 0, p, 4);
        keep_box(build, bay, self.long - 6, mid - 2, self.long - 5, mid + 2, p);
    }
    build.widen(bay, 4, 1, -6, self.long - 7, 5, 0);
    stair(build, self.long - 13, 1, -6, 0, 6, 4);
    if self.grated and self.long - 14 - 8 >= 3 {
        deck(build, 8, 1, self.long - 14, 5, 0);
    }
    keep_box(build, bay, 4, 5, 8, 6, 0);
    build.doorway(bay, self.enter);
    for port in self.taken {
        build.doorway(bay, port);
    }
    build.start(2.5, float(mid) + 0.5, 0, 0.0);
    build.supply(2.5, float(mid) - 1.5, 0, "ammo_shells", "q2");
    guards = wake_on(
        build, float(self.long - 12), float(mid - 3), float(self.long - 7), float(mid + 3), 0.0
    );
    build.foe(
        float(self.long) - 3.5, 3.5, p, DEVA_FOES.pick(dice, self.danger), 180.0, waits=guards
    );
    build.foe(
        float(self.long) - 3.5,
        float(self.wide) - 3.5,
        p,
        DEVA_FOES.pick(dice, self.danger, True),
        180.0,
        waits=guards,
    );
    for index in range(dice.between(1, 2)) {
        build.foe(
            float(self.long // 2 + index * 3) + 0.5,
            float(mid) + 3.5,
            0,
            DEVA_FOES.pick(dice, self.danger),
            180.0,
        );
    }
    build.foe(
        5.5, 2.5, -6, "monster_enforcer", 0.0, patrol=[[5.5, 2.5], [float(self.long) - 15.5, 2.5]]
    );
    build.supply(float(self.long) - 3.0, float(mid) + 0.5, p, Q3_ARMOR, "q3");
    build.supply(6.0, 2.5, -6, Q3_HEALTH, "q3");
}

impl DevaGlassDoors.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Deva glass doors";
    self.source = Q3DM11;
    self.district = level_district(Q3DM11);
    self.long = dice.between(30, 32);
    self.wide = dice.between(16, 18);
    self.tall = dice.between(20, 22);
    self.lifted = dice.chance(0.4);
    self.hidden = dice.chance(0.5);
    self.traps = dice.between(2, 3);
    self.low = -1;
    self.high = self.tall + 1;
    middle = float(self.wide // 2);
    self.enter = Port(face=2, along=middle, floor=0);
    self.leaves = [
        Port(face=0, along=middle, floor=0),
        Port(face=1, along=float(self.long - 4), floor=0),
        Port(face=3, along=float(self.long - 5), floor=0),
    ];
    visitor.place(self);
}

impl DevaGlassDoors.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    mid = self.wide // 2;
    gx = self.long // 2;
    hall = build.room(1, 1, 0, self.long - 1, self.wide - 1, self.tall, variant=dice.below(3));
    build.level(hall, 8);
    build.solid(gx, 1, 0, gx + 1, self.wide - 1, self.tall);
    build.widen(hall, gx, mid - 2, 0, gx + 1, mid + 2, 7);
    doors = build.opened(float(gx), float(mid - 2), 0.0, float(gx + 1), float(mid + 2), 7.0);
    press = build.push(float(gx), float(mid) + 3.5, 3.0, 2, True);
    press +>:Fires:+> doors;
    deva_traps(build, press, [gx - 2 - index * 2 for index in range(self.traps)], 1.2, 2.0, 1);
    far = build.waiting();
    late = build.delay(1.0);
    press +>:Fires:+> late;
    late +>:Fires:+> far;
    build.widen(hall, gx, self.wide - 4, 8, gx + 1, self.wide - 1, self.tall);
    deck(build, gx - 6, self.wide - 4, gx + 7, self.wide - 1, 8);
    if self.lifted {
        lift(build, gx - 9, self.wide - 4, gx - 6, self.wide - 1, 0, 8);
    } else {
        stair(build, gx - 14, self.wide - 4, 0, 0, 8, 3);
    }
    keep_box(build, hall, gx - 6, self.wide - 4, gx - 5, self.wide - 1, 8);
    keep_box(build, hall, gx + 6, self.wide - 4, gx + 7, self.wide - 1, 8);
    over = build.touch(
        float(gx + 3), float(self.wide - 4), 8.0, float(gx + 7), float(self.wide - 1), 14.0
    );
    over +>:Fires:+> far;
    if self.hidden {
        build.solid(3, 1, 0, 9, 4, self.tall);
        build.room(5, 1, 0, 7, 3, 4);
        build.secret_door(5.0, 3.0, 0.0, 7.0, 4.0, 4.0, 3);
        build.secret(5.0, 1.0, 0.0, 7.0, 3.0, 3.0);
        build.supply(6.0, 2.0, 0, Q3_ARMOR, "q3");
    }
    build.doorway(hall, self.enter);
    for port in self.taken {
        build.doorway(hall, port);
    }
    build.foe(float(gx) - 4.5, float(mid) + 3.5, 0, DEVA_FOES.pick(dice, self.danger), 180.0);
    for index in range(dice.between(2, 3)) {
        build.foe(
            float(gx + 4 + index * 3) + 0.5,
            float(mid) + (2.5 if index % 2 == 0 else -2.5),
            0,
            DEVA_FOES.pick(dice, self.danger, index == 2),
            180.0,
            waits=far,
        );
    }
    build.foe(float(gx) + 1.5, float(self.wide) - 2.5, 8, "monster_enforcer", 180.0);
    build.foe(
        float(self.long) - 4.5,
        3.5,
        0,
        "monster_army",
        90.0,
        patrol=[[float(self.long) - 4.5, 3.5], [float(gx) + 3.5, 3.5]],
    );
    build.supply(float(self.long) - 3.0, float(mid) + 0.5, 0, Q3_HEALTH, "q3");
}

impl DevaCatwalks.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Deva catwalks";
    self.source = Q3DM11;
    self.district = level_district(Q3DM11);
    self.long = dice.between(26, 30);
    self.wide = dice.between(18, 22);
    self.tall = dice.between(24, 28);
    self.upper = dice.chance(0.7);
    self.crossed = dice.chance(0.5);
    self.pools = dice.between(1, 2);
    self.low = -11;
    self.high = self.tall + 1;
    middle = float(self.wide // 2);
    self.enter = vista(2, middle, 0);
    self.leaves = [
        vista(0, middle, 0),
        Port(face=1, along=float(self.long - 4), floor=0),
        Port(face=3, along=float(self.long // 2), floor=-8),
    ];
    visitor.place(self);
}

impl DevaCatwalks.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    lo = -8;
    mid = self.wide // 2;
    cx = self.long // 2;
    hall = build.room(1, 1, lo, self.long - 1, self.wide - 1, self.tall, variant=dice.below(3));
    build.level(hall, 0);
    build.solid(1, 1, lo, 6, self.wide - 1, 0);
    build.solid(self.long - 6, 1, lo, self.long - 1, self.wide - 1, 0);
    deck(build, 6, 2, self.long - 6, 5, 0);
    deck(build, 6, self.wide - 5, self.long - 6, self.wide - 2, 0);
    if self.crossed {
        deck(build, cx - 1, 5, cx + 2, self.wide - 5, 0);
    }
    keep_box(build, hall, cx + 3, 4, cx + 6, 5, 0);
    if self.upper {
        uc = mid + 2;
        build.level(hall, 7);
        deck(build, 6, uc, self.long - 6, uc + 3, 7);
        lift(build, self.long - 6, uc, self.long - 3, uc + 3, 0, 7);
        keep_box(build, hall, 6, uc, 7, uc + 3, 7);
        keep_box(build, hall, self.long - 7, uc, self.long - 6, uc + 3, 7);
        build.foe(
            float(cx) + 0.5, float(uc) + 1.5, 7, DEVA_FOES.pick(dice, self.danger, True), 180.0
        );
    }
    for index in range(self.pools) {
        px = 8 + index * 7;
        build.pool(px, 7, lo - 2, px + 4, 11, lo, 3);
        hurt(build, float(px), 7.0, float(lo - 2), float(px + 4), 11.0, float(lo));
    }
    build.teleporter(float(self.long) - 9.0, 4.0, lo, 3.5, 3.5, 0, 0.0);
    build.doorway(hall, self.enter);
    for port in self.taken {
        build.doorway(hall, port);
    }
    below = wake_on(build, float(cx + 2), 5.0, float(cx + 7), 7.0, float(lo));
    build.foe(
        float(self.long) - 10.5,
        float(self.wide) - 6.5,
        lo,
        DEVA_FOES.pick(dice, self.danger),
        180.0,
        waits=below,
    );
    build.foe(
        9.5, 5.5, lo, "monster_army", 0.0, patrol=[[9.5, 5.5], [float(self.long) - 9.5, 5.5]]
    );
    for index in range(dice.between(2, 3)) {
        build.foe(
            float(8 + index * 5) + 0.5,
            3.5 if index % 2 == 0 else float(self.wide) - 3.5,
            0,
            DEVA_FOES.pick(dice, self.danger),
            0.0,
        );
    }
    build.supply(float(self.long) - 3.0, 3.0, 0, Q3_HEALTH, "q3");
    build.supply(float(self.long) - 11.0, float(mid) + 2.5, lo, Q3_ARMOR, "q3");
}

impl DevaAtrium.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Deva atrium";
    self.source = Q3DM11;
    self.district = level_district(Q3DM11);
    self.long = dice.between(30, 32);
    self.wide = dice.between(26, 28);
    self.tall = dice.between(32, 36);
    self.lifted = dice.chance(0.4);
    self.bridged = dice.chance(0.5);
    self.low = -11;
    self.high = self.tall + 1;
    cy = float(self.wide // 2);
    self.enter = vista(2, cy, 0);
    self.leaves = [
        vista(0, cy, 0),
        Port(face=1, along=float(self.long - 6), floor=8),
        Port(face=3, along=float(self.long - 6), floor=8),
        Port(face=0, along=3.0, floor=8),
    ];
    visitor.place(self);
}

impl DevaAtrium.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    cx = self.long // 2;
    cy = self.wide // 2;
    gal = 8;
    px = cx - 3;
    hall = build.room(
        1, 1, 0, self.long - 1, self.wide - 1, self.tall, variant=dice.below(3), sky=True
    );
    daylight(build, 1, 1, self.long - 1, self.wide - 1, [0, gal]);
    build.level(hall, gal);
    build.level(hall, -10);
    deck(build, 1, 1, self.long - 1, 5, gal);
    deck(build, 1, self.wide - 5, self.long - 1, self.wide - 1, gal);
    for x in range(4, self.long - 3, 4) {
        if x < px - 2 or x > px + 2 {
            build.solid(x, 4, 0, x + 1, 5, gal - 1);
            build.solid(x, self.wide - 5, 0, x + 1, self.wide - 4, gal - 1);
        }
    }
    guards = build.waiting();
    build.widen(hall, cx - 5, cy - 4, -10, cx + 5, cy + 4, 0);
    pit_fall(build, cx - 5, cy - 4, cx + 5, cy + 4, -10, "The pit drains your strength", guards);
    pad_to(
        build, float(px) + 0.5, float(cy + 1), -10, float(px) + 0.5, float(self.wide) - 3.0, gal
    );
    keep_box(build, hall, px - 1, self.wide - 5, px + 2, self.wide - 4, gal);
    if self.bridged {
        deck(build, cx - 1, cy - 4, cx + 2, cy + 4, 0);
        keep_box(build, hall, cx - 1, cy - 5, cx + 2, cy - 4, 0);
        keep_box(build, hall, cx - 1, cy + 4, cx + 2, cy + 5, 0);
    }
    if self.lifted {
        lift(build, 4, 5, 7, 8, 0, gal);
        keep_box(build, hall, 4, 4, 7, 5, gal);
    } else {
        stair(build, 3, 5, 0, 0, gal, 3);
        keep_box(build, hall, 9, 4, 12, 5, gal);
    }
    build.teleporter(float(self.long - 10), 3.0, gal, 3.5, float(cy) + 3.5, 0, 0.0);
    build.teleporter(
        float(self.long - 10), float(self.wide) - 3.0, gal, 3.5, float(cy) - 2.5, 0, 0.0
    );
    build.doorway(hall, self.enter);
    for port in self.taken {
        build.doorway(hall, port);
    }
    build.foe(
        float(cx) + 5.5,
        float(self.wide) - 2.5,
        gal,
        DEVA_FOES.pick(dice, self.danger),
        180.0,
        waits=guards,
    );
    build.foe(
        float(cx) + 5.5, 2.5, gal, DEVA_FOES.pick(dice, self.danger, True), 180.0, waits=guards
    );
    up = wake_on(build, 3.0, 1.0, 12.0, 5.0, float(gal));
    build.foe(float(self.long) - 4.5, 3.5, gal, DEVA_FOES.pick(dice, self.danger), 180.0, waits=up);
    for index in range(dice.between(2, 3)) {
        build.foe(
            float(cx - 6 + index * 6) + 0.5,
            float(cy) + (6.5 if index % 2 == 0 else -6.5),
            0,
            DEVA_FOES.pick(dice, self.danger),
            0.0,
        );
    }
    build.foe(
        4.5,
        float(cy) + 6.5,
        0,
        "monster_enforcer",
        0.0,
        patrol=[[4.5, float(cy) + 6.5], [float(self.long) - 4.5, float(cy) + 6.5]],
    );
    build.foe(float(cx) + 2.5, float(cy) - 1.5, -10, DEVA_FOES.pick(dice, self.danger), 180.0);
    build.supply(float(cx) + 0.5, float(cy) + 0.5, -10, Q3_ARMOR, "q3");
    build.supply(3.0, float(self.wide) - 3.0, gal, Q3_HEALTH, "q3");
    build.supply(float(self.long) - 3.0, float(cy) + 3.5, 0, Q3_HEALTH, "q3");
}

impl DevaReactor.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Deva reactor";
    self.source = Q3DM11;
    self.district = level_district(Q3DM11);
    self.long = dice.between(20, 22);
    self.wide = self.long;
    self.tall = dice.between(42, 44);
    self.lifted = dice.chance(0.4);
    self.open_side = dice.chance(0.5);
    self.low = -1;
    self.high = self.tall + 1;
    cx = self.long // 2;
    cy = self.wide // 2;
    self.enter = Port(face=2, along=float(cy), floor=0);
    self.leaves = [
        Port(face=0, along=float(cy), floor=14),
        Port(face=3, along=float(cx + 4), floor=7),
        Port(face=1, along=5.0, floor=0),
    ];
    visitor.place(self);
}

impl DevaReactor.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    cx = self.long // 2;
    cy = self.wide // 2;
    hall = build.room(1, 1, 0, self.long - 1, self.wide - 1, self.tall, variant=dice.below(3));
    build.level(hall, 7);
    build.level(hall, 14);
    build.solid(cx - 3, cy - 3, 0, cx + 3, cy + 3, self.tall);
    for z in [7, 14] {
        deck(build, cx - 6, cy - 6, cx + 6, cy - 3, z);
        deck(build, cx - 6, cy + 3, cx + 6, cy + 6, z);
        deck(build, cx + 3, cy - 3, cx + 6, cy + 3, z);
        if z == 7 or not self.open_side {
            deck(build, cx - 6, cy - 3, cx - 3, cy + 3, z);
        }
    }
    if self.open_side {
        keep_box(build, hall, cx - 6, cy + 3, cx - 3, cy + 4, 14);
    }
    stair(build, cx - 6, cy - 9, 0, 0, 7, 3);
    keep_box(build, hall, cx - 1, cy - 6, cx + 2, cy - 5, 7);
    if self.lifted {
        lift(build, cx + 2, cy + 6, cx + 5, cy + 9, 7, 14);
        keep_box(build, hall, cx + 2, cy + 5, cx + 5, cy + 6, 7);
        keep_box(build, hall, cx + 2, cy + 5, cx + 5, cy + 6, 14);
    } else {
        stair(build, cx + 5, cy + 6, 7, 2, 7, 3);
        keep_box(build, hall, cx + 3, cy + 5, cx + 6, cy + 6, 7);
        keep_box(build, hall, cx - 2, cy + 5, cx + 1, cy + 6, 14);
    }
    deck(build, cx + 6, cy - 2, self.long - 1, cy + 2, 14);
    deck(build, cx + 2, 1, cx + 6, cy - 6, 7);
    build.doorway(hall, self.enter);
    for port in self.taken {
        build.doorway(hall, port);
    }
    lower = wake_on(build, float(cx - 1), float(cy - 6), float(cx + 2), float(cy - 3), 7.0);
    build.foe(
        float(cx) + 4.5, float(cy) + 4.5, 7, DEVA_FOES.pick(dice, self.danger), 180.0, waits=lower
    );
    build.foe(
        float(cx) - 4.5, float(cy) + 4.5, 14, DEVA_FOES.pick(dice, self.danger), 0.0, waits=lower
    );
    build.foe(float(cx) + 4.5, float(cy) - 0.5, 14, DEVA_FOES.pick(dice, self.danger, True), 180.0);
    build.foe(
        float(cx) - 4.5,
        float(cy) - 4.5,
        0,
        "monster_army",
        0.0,
        patrol=[
            [float(cx) - 4.5, float(cy) - 4.5],
            [float(cx) + 4.5, float(cy) - 4.5],
            [float(cx) + 4.5, float(cy) + 4.5],
            [float(cx) - 4.5, float(cy) + 4.5],
        ],
    );
    build.supply(float(cx) + 4.5, float(cy) + 1.5, 14, Q3_ARMOR, "q3");
    build.supply(float(cx) - 4.5, float(cy) - 1.5, 7, Q3_HEALTH, "q3");
}

impl DevaControl.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Deva control (" + ("gold" if self.key == "key_gold" else "silver") + ")";
    self.source = Q3DM11;
    self.district = level_district(Q3DM11);
    self.long = dice.between(21, 23);
    self.hall_wide = dice.between(16, 18);
    self.wide = self.hall_wide + 4;
    self.glass = dice.chance(0.6);
    self.lifted = dice.chance(0.5);
    self.tall = 22;
    self.low = -1;
    self.high = self.tall + 1;
    self.enter = Port(face=2, along=float(self.hall_wide // 2), floor=0);
    self.leaves = [];
    visitor.place(self);
}

impl DevaControl.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    side = self.hall_wide - 1;
    cy = side // 2;
    dh = 6;
    dx = self.long - 9;
    room = build.room(1, 1, 0, self.long - 1, side, self.tall, variant=dice.below(3));
    build.level(room, dh);
    build.doorway(room, self.enter);
    build.solid(dx, 1, 0, self.long - 1, side, dh);
    if self.lifted {
        lift(build, dx - 3, cy - 1, dx, cy + 2, 0, dh);
        keep_box(build, room, dx, cy - 1, dx + 1, cy + 2, dh);
    } else {
        stair(build, dx - dh, 1, 0, 0, dh, 3);
        keep_box(build, room, dx, 1, dx + 1, 4, dh);
    }
    taken: Cue | None = None;
    if self.glass {
        build.solid(self.long - 5, 1, dh, self.long - 4, side, self.tall);
        build.widen(room, self.long - 5, cy - 2, dh, self.long - 4, cy + 2, dh + 7);
        doors = build.opened(
            float(self.long - 5),
            float(cy - 2),
            float(dh),
            float(self.long - 4),
            float(cy + 2),
            float(dh + 7),
        );
        press = build.push(float(self.long - 5), float(cy) + 3.5, float(dh) + 3.0, 2, True);
        press +>:Fires:+> doors;
        taken = key_taken(build, self.key, float(self.long) - 2.5, float(cy) + 0.5, dh);
    } else {
        taken = key_taken(build, self.key, float(self.long) - 3.0, float(cy) + 0.5, dh);
    }
    if taken is not None {
        closets(
            build,
            taken,
            side,
            0,
            [2, 7],
            [DEVA_FOES.pick(dice, self.danger, True), DEVA_FOES.pick(dice, self.danger)],
        );
        deva_traps(build, taken, [3, 7, 11], float(side) - 0.2, 9.0, 3);
    }
    build.foe(float(dx) + 2.5, 3.5, dh, DEVA_FOES.pick(dice, self.danger), 180.0);
    build.foe(float(dx) - 5.5, float(cy) + 3.5, 0, DEVA_FOES.pick(dice, self.danger), 180.0);
    build.supply(2.5, 2.5, 0, Q3_HEALTH, "q3");
    build.supply(float(dx) + 1.5, float(side) - 2.5, dh, Q3_ARMOR, "q3");
}

impl DevaAirlock.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Deva airlock" + (" (" + self.key[4:] + " door)" if self.key else "");
    self.source = Q3DM11;
    self.district = level_district(Q3DM11);
    self.long = dice.between(26, 28);
    self.wide = dice.between(18, 20);
    self.gantry = dice.chance(0.5);
    self.tall = dice.between(24, 28);
    self.low = -1;
    self.high = self.tall + 1;
    self.enter = Port(face=2, along=float(self.wide // 2), floor=0);
    self.leaves = [];
    visitor.place(self);
}

impl DevaAirlock.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    mid = self.wide // 2;
    wall = 8;
    room = gate_into(build, dice, self.enter, self.long, self.wide, wall, 0, self.tall, self.key);
    inside = build.touch(
        float(wall + 1), float(mid - 2), 0.0, float(wall + 3), float(mid + 2), 6.0
    );
    guards = build.waiting();
    late = build.delay(0.8);
    inside +>:Fires:+> late;
    late +>:Fires:+> guards;
    deva_traps(build, inside, [wall + 4, wall + 7, wall + 10], 1.2, 2.0, 1);
    if self.gantry {
        gx = self.long - 6;
        build.level(room, 8);
        deck(build, gx, 1, self.long - 1, self.wide - 1, 8);
        for y in range(3, self.wide - 2, 4) {
            build.solid(gx, y, 0, gx + 1, y + 1, 7);
        }
        pad_to(build, float(gx - 3), float(mid), 0, float(gx) + 2.5, 3.0, 8);
        keep_box(build, room, gx, mid - 2, gx + 1, mid + 2, 8);
        build.way_out(float(self.long) - 3.0, float(mid), 8);
        build.foe(
            float(self.long) - 3.0,
            float(self.wide) - 3.0,
            8,
            DEVA_FOES.pick(dice, self.danger, True),
            180.0,
            waits=guards,
        );
    } else {
        dx = self.long - 10;
        build.solid(dx, mid - 4, 0, self.long - 2, mid + 4, 3);
        stair(build, dx - 3, mid - 2, 0, 0, 3, 4);
        build.way_out(float(dx) + 4.0, float(mid), 3);
        build.foe(
            float(self.long) - 3.5,
            2.5,
            0,
            DEVA_FOES.pick(dice, self.danger, True),
            180.0,
            waits=guards,
        );
    }
    for index in range(dice.between(2, 3)) {
        build.foe(
            float(wall) - 3.5,
            2.5 + float(index) * 4.0,
            0,
            DEVA_FOES.pick(dice, self.danger, index == 0),
            180.0,
        );
    }
    build.foe(
        float(self.long) - 8.5,
        float(self.wide) - 3.5,
        0,
        DEVA_FOES.pick(dice, self.danger),
        180.0,
        waits=guards,
    );
    build.supply(2.5, 2.5, 0, Q3_HEALTH, "q3");
}

impl make_q3dm11(name: str, key: str) -> Prefab {
    if name == "dock" {
        return DevaDock();
    }
    if name == "glass" {
        return DevaGlassDoors();
    }
    if name == "catwalks" {
        return DevaCatwalks();
    }
    if name == "reactor" {
        return DevaReactor();
    }
    if name == "atrium" {
        return DevaAtrium();
    }
    if name == "control" {
        return DevaControl(key=key or "key_silver");
    }
    return DevaAirlock(key=key);
}
