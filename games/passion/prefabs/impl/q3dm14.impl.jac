impl GrimHall.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Grim hall";
    self.source = Q3DM14;
    self.district = level_district(Q3DM14);
    self.long = dice.between(26, 30);
    self.wide = dice.between(18, 20);
    self.tall = dice.between(24, 28);
    self.stairway = dice.chance(0.5);
    self.vestibule = dice.chance(0.6);
    self.low = -11;
    self.high = self.tall + 1;
    middle = float(self.wide // 2);
    self.enter = Port(face=2, along=middle, floor=0);
    self.leaves = [
        Port(face=0, along=middle, floor=0),
        Port(face=1, along=float(self.long - 7), floor=0),
        Port(face=3, along=6.0, floor=-10),
    ];
    visitor.place(self);
}

impl GrimHall.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    mid = self.wide // 2;
    cx = (9 + self.long - 11) // 2;
    hall = build.room(1, 1, -10, self.long - 1, self.wide - 1, self.tall, variant=dice.below(3));
    build.level(hall, 0);
    build.solid(1, 1, -10, self.long - 1, self.wide - 1, 0);
    build.widen(hall, 4, 3, -10, self.long - 4, self.wide - 3, -1);
    build.widen(hall, 9, 6, -1, self.long - 11, self.wide - 6, 0);
    build.widen(hall, 4, 1, -10, 9, 3, -2);
    keep_box(build, hall, 8, 6, 9, self.wide - 6, 0);
    pad_to(build, float(cx), 9.0, -10, float(cx), 3.5, 0);
    keep_box(build, hall, cx - 1, 5, cx + 2, 6, 0);
    if self.stairway {
        build.widen(hall, self.long - 8, 3, -1, self.long - 5, 12, 0);
        stair(build, self.long - 8, 3, -10, 1, 10, 3);
    }
    if self.vestibule {
        build.solid(self.long - 5, 1, 0, self.long - 4, self.wide - 1, self.tall);
        sliding_pair(build, hall, self.long - 5, mid - 2, mid + 2, 0, 7);
    }
    build.doorway(hall, self.enter);
    for port in self.taken {
        build.doorway(hall, port);
    }
    build.start(2.5, float(mid) + 0.5, 0, 0.0);
    build.supply(2.5, float(mid) - 1.5, 0, "ammo_shells", "q2");
    below = wake_on(build, 9.0, 6.0, float(self.long - 11), float(self.wide - 6), -10.0);
    build.foe(
        5.5, float(self.wide) - 4.5, -10, GRIM_FOES.pick(dice, self.danger), 0.0, waits=below
    );
    build.foe(
        float(self.long) - 5.5,
        4.5,
        -10,
        GRIM_FOES.pick(dice, self.danger, True),
        180.0,
        waits=below,
    );
    build.foe(
        5.5, 4.5, -10, "monster_zombie", 0.0, patrol=[[5.5, 4.5], [5.5, float(self.wide) - 4.5]]
    );
    for index in range(dice.between(1, 2)) {
        build.foe(
            float(cx) + 0.5 + float(index) * 3.0,
            float(self.wide) - 3.5,
            0,
            GRIM_FOES.pick(dice, self.danger),
            270.0,
        );
    }
    build.foe(float(self.long) - 7.5, 2.5, 0, "monster_knight", 90.0);
    build.supply(float(cx) - 2.5, float(mid) + 0.5, -10, Q3_ARMOR, "q3");
    build.supply(float(self.long) - 6.0, float(self.wide) - 2.5, 0, Q3_HEALTH, "q3");
}

impl GrimShaft.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Grim shaft";
    self.source = Q3DM14;
    self.district = level_district(Q3DM14);
    self.long = dice.between(20, 22);
    self.wide = dice.between(16, 18);
    self.tall = dice.between(28, 30);
    self.bobbing = dice.chance(0.6);
    self.lava = dice.chance(0.6);
    self.low = -27;
    self.high = self.tall + 1;
    middle = float(self.wide // 2);
    self.enter = Port(face=2, along=middle, floor=0);
    self.leaves = [
        Port(face=0, along=middle, floor=-24),
        Port(face=0, along=3.0, floor=-8),
        Port(face=1, along=float(self.long - 4), floor=-16),
    ];
    visitor.place(self);
}

impl GrimShaft.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    mid = self.wide // 2;
    shaft = build.room(
        1, 1, -24, self.long - 1, self.wide - 1, self.tall, variant=dice.below(3), sky=True
    );
    daylight(build, 1, 1, self.long - 1, self.wide - 1, [-24, -8]);
    build.level(shaft, 0);
    build.level(shaft, -8);
    build.level(shaft, -16);
    build.solid(1, 1, -24, 6, self.wide - 1, 0);
    deck(build, 6, 1, self.long - 1, 5, -8);
    deck(build, 6, self.wide - 5, self.long - 1, self.wide - 1, -16);
    if self.bobbing {
        build.train(
            [3.0, 3.0, 1.0], [[6.0, float(mid - 1), -1.0], [6.0, float(mid - 1), -24.0]], 80.0, 2.0
        );
        keep_box(build, shaft, 5, mid - 1, 6, mid + 2, 0);
    } else {
        keep_box(build, shaft, 10, 4, 14, 5, -8);
    }
    pad_to(
        build,
        float(self.long - 6),
        float(self.wide - 8),
        -24,
        float(self.long - 6),
        float(self.wide) - 3.0,
        -16,
    );
    keep_box(build, shaft, self.long - 7, self.wide - 5, self.long - 5, self.wide - 4, -16);
    pad_to(build, float(self.long - 10), float(self.wide - 2), -16, float(self.long - 10), 3.0, -8);
    keep_box(build, shaft, self.long - 11, self.wide - 5, self.long - 9, self.wide - 4, -16);
    keep_box(build, shaft, self.long - 11, 4, self.long - 9, 5, -8);
    pad_to(build, 9.0, 3.0, -8, 3.0, 3.0, 0);
    keep_box(build, shaft, 5, 1, 6, 5, 0);
    if self.lava {
        build.pool(self.long - 8, 1, -26, self.long - 1, 5, -24, 4, False, False);
        hurt(build, float(self.long - 8), 1.0, -26.0, float(self.long - 1), 5.0, -24.0);
    }
    build.doorway(shaft, self.enter);
    for port in self.taken {
        build.doorway(shaft, port);
    }
    bottom = wake_on(build, 9.0, 6.0, float(self.long - 1), float(self.wide - 6), -24.0);
    build.foe(
        float(self.long) - 4.5,
        float(mid) + 0.5,
        -24,
        GRIM_FOES.pick(dice, self.danger, True),
        180.0,
        waits=bottom,
    );
    build.foe(12.5, float(mid) + 0.5, -24, "monster_zombie", 0.0);
    build.foe(float(self.long) - 3.5, 3.0, -8, GRIM_FOES.pick(dice, self.danger), 180.0);
    build.foe(
        float(self.long) - 3.5,
        float(self.wide) - 3.0,
        -16,
        GRIM_FOES.pick(dice, self.danger),
        180.0,
        waits=bottom,
    );
    build.foe(3.5, 3.5, 0, "monster_knight", 0.0);
    build.supply(float(self.long) - 6.0, float(self.wide) - 2.5, -16, Q3_ARMOR, "q3");
    build.supply(14.0, 3.0, -8, Q3_HEALTH, "q3");
    build.supply(10.0, float(mid) + 3.0, -24, Q3_HEALTH, "q3");
}

impl GrimCells.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Grim cells";
    self.source = Q3DM14;
    self.district = level_district(Q3DM14);
    self.long = dice.between(28, 30);
    self.wide = dice.between(16, 18);
    self.tall = dice.between(20, 22);
    self.doors = dice.chance(0.6);
    self.low = -11;
    self.high = self.tall + 1;
    middle = float(self.wide // 2);
    self.enter = Port(face=2, along=float(self.wide - 3), floor=0);
    self.leaves = [
        Port(face=0, along=middle, floor=-8),
        Port(face=0, along=3.0, floor=0),
        Port(face=1, along=float(self.long // 2), floor=0),
    ];
    visitor.place(self);
}

impl GrimCells.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    lo = -8;
    mid = self.wide // 2;
    cut = self.long // 2;
    hall = build.room(1, 1, lo, self.long - 1, self.wide - 1, self.tall, variant=dice.below(3));
    build.level(hall, 0);
    deck(build, 1, 1, self.long - 1, 5, 0);
    deck(build, 1, self.wide - 5, self.long - 1, self.wide - 1, 0);
    for x in range(4, self.long - 5, 4) {
        build.solid(x, 1, lo, x + 1, 4, -1);
    }
    build.pool(8, mid, lo - 2, self.long - 10, mid + 1, lo, 4, False, False);
    hurt(build, 8.0, float(mid), float(lo - 2), float(self.long - 10), float(mid + 1), float(lo));
    for bx in [10, self.long - 15] {
        deck(build, bx, 5, bx + 3, self.wide - 5, 0);
        keep_box(build, hall, bx, 4, bx + 3, 5, 0);
        keep_box(build, hall, bx, self.wide - 5, bx + 3, self.wide - 4, 0);
    }
    build.widen(hall, self.long - 11, self.wide - 4, -1, self.long - 4, self.wide - 1, 0);
    stair(build, self.long - 11, self.wide - 4, lo, 0, 8, 3);
    pad_to(build, 6.0, 8.0, lo, 6.0, 3.0, 0);
    keep_box(build, hall, 5, 4, 8, 5, 0);
    if self.doors {
        build.solid(cut, 1, lo, cut + 1, self.wide - 1, -1);
        sliding_pair(build, hall, cut, mid + 1, mid + 5, lo, 7);
    }
    build.doorway(hall, self.enter);
    for port in self.taken {
        build.doorway(hall, port);
    }
    cells = wake_on(
        build,
        float(self.long - 12),
        float(self.wide - 4),
        float(self.long - 8),
        float(self.wide - 1),
        float(lo),
    );
    for x in range(5, self.long - 6, 8) {
        build.foe(float(x) + 1.5, 2.5, lo, "monster_zombie", 90.0, waits=cells);
    }
    build.foe(
        float(cut) + 4.5, float(mid) + 2.5, lo, GRIM_FOES.pick(dice, self.danger, True), 180.0
    );
    build.foe(
        4.5,
        float(mid) + 2.5,
        lo,
        "monster_knight",
        0.0,
        patrol=[[4.5, float(mid) + 2.5], [float(cut) - 2.5, float(mid) + 2.5]],
    );
    build.foe(float(cut) + 0.5, 3.0, 0, GRIM_FOES.pick(dice, self.danger), 180.0);
    build.foe(
        float(self.long) - 6.5, float(self.wide) - 3.0, 0, GRIM_FOES.pick(dice, self.danger), 180.0
    );
    build.supply(10.5, 2.5, lo, Q3_HEALTH, "q3");
    build.supply(float(self.long) - 3.0, 3.0, 0, Q3_ARMOR, "q3");
}

impl GrimUndercroft.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Grim undercroft";
    self.source = Q3DM14;
    self.district = level_district(Q3DM14);
    self.long = dice.between(30, 32);
    self.wide = dice.between(26, 28);
    self.tall = dice.between(32, 36);
    self.bridged = dice.chance(0.6);
    self.lifted = dice.chance(0.4);
    self.low = -15;
    self.high = self.tall + 1;
    cy = float(self.wide // 2);
    self.enter = Port(face=2, along=cy, floor=0);
    self.leaves = [
        Port(face=0, along=cy, floor=0),
        Port(face=1, along=float(self.long // 2), floor=0),
        Port(face=3, along=float(self.long // 2), floor=-10),
        Port(face=3, along=float(self.long - 4), floor=0),
    ];
    visitor.place(self);
}

impl GrimUndercroft.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    cx = self.long // 2;
    cy = self.wide // 2;
    hall = build.room(1, 1, -10, self.long - 1, self.wide - 1, self.tall, variant=dice.below(3));
    build.level(hall, 0);
    deck(build, 1, 1, 6, self.wide - 1, 0);
    deck(build, 6, 1, self.long - 6, 5, 0);
    deck(build, 6, self.wide - 5, self.long - 6, self.wide - 1, 0);
    build.solid(self.long - 6, 1, -10, self.long - 1, self.wide - 1, 0);
    if self.bridged {
        deck(build, 6, cy - 1, self.long - 6, cy + 2, 0);
    }
    build.pool(cx - 4, cy - 4, -14, cx + 4, cy + 4, -10, 4, False, False);
    hurt(build, float(cx - 4), float(cy - 4), -14.0, float(cx + 4), float(cy + 4), -10.0);
    pad_to(
        build, float(cx - 7), float(self.wide - 8), -10, float(cx - 7), float(self.wide) - 3.0, 0
    );
    keep_box(build, hall, cx - 8, self.wide - 5, cx - 6, self.wide - 4, 0);
    pad_to(build, float(cx + 7), 8.0, -10, float(cx + 7), 3.0, 0);
    keep_box(build, hall, cx + 6, 4, cx + 8, 5, 0);
    if self.lifted {
        lift(build, self.long - 9, cy + 4, self.long - 6, cy + 7, -10, 0);
        keep_box(build, hall, self.long - 6, cy + 4, self.long - 5, cy + 7, 0);
    } else {
        stair(build, self.long - 16, cy + 4, -10, 0, 10, 3);
    }
    build.solid(self.long - 5, 1, 0, self.long - 4, self.wide - 1, self.tall);
    sliding_pair(build, hall, self.long - 5, cy - 2, cy + 2, 0, 7);
    build.doorway(hall, self.enter);
    for port in self.taken {
        build.doorway(hall, port);
    }
    bridge = wake_on(build, float(cx - 2), float(cy - 1), float(cx + 2), float(cy + 2), 0.0)
        if self.bridged
        else wake_on(build, 7.0, 6.0, float(cx - 5), float(self.wide - 6), -10.0);
    build.foe(float(cx) + 3.5, 3.0, 0, GRIM_FOES.pick(dice, self.danger), 90.0, waits=bridge);
    build.foe(
        float(cx) - 3.5,
        float(self.wide) - 3.0,
        0,
        GRIM_FOES.pick(dice, self.danger, True),
        270.0,
        waits=bridge,
    );
    for index in range(dice.between(2, 3)) {
        build.foe(
            float(cx - 6 + index * 6) + 0.5,
            float(cy) + (6.5 if index % 2 == 0 else -6.5),
            -10,
            GRIM_FOES.pick(dice, self.danger),
            0.0,
        );
    }
    build.foe(
        8.5, 8.5, -10, "monster_zombie", 0.0, patrol=[[8.5, 8.5], [8.5, float(self.wide) - 8.5]]
    );
    build.foe(float(self.long) - 7.0, 3.5, 0, GRIM_FOES.pick(dice, self.danger, True), 180.0);
    build.supply(float(cx) + 0.5, float(cy) + 0.5, 0, Q3_ARMOR, "q3");
    build.supply(float(cx) - 6.5, float(cy) - 6.0, -10, Q3_HEALTH, "q3");
    build.supply(3.0, 3.0, 0, Q3_HEALTH, "q3");
}

impl GrimOubliette.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Grim oubliette (" + ("gold" if self.key == "key_gold" else "silver") + ")";
    self.source = Q3DM14;
    self.district = level_district(Q3DM14);
    self.long = dice.between(22, 24);
    self.hall_wide = dice.between(16, 18);
    self.wide = self.hall_wide + 4;
    self.bobbing = dice.chance(0.5);
    self.tall = 34;
    self.low = -17;
    self.high = self.tall + 1;
    self.enter = Port(face=2, along=float(self.hall_wide // 2), floor=0);
    self.leaves = [];
    visitor.place(self);
}

impl GrimOubliette.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    side = self.hall_wide - 1;
    cy = side // 2;
    room = build.room(1, 1, 0, self.long - 1, side, self.tall, variant=dice.below(3));
    build.level(room, -16);
    build.doorway(room, self.enter);
    build.widen(room, 6, 4, -16, self.long - 5, side - 3, 0);
    keep_box(build, room, 5, 4, 6, side - 3, 0);
    taken: Cue | None = None;
    if self.bobbing {
        build.train(
            [3.0, 3.0, 1.0], [[6.0, float(cy - 1), -1.0], [6.0, float(cy - 1), -16.0]], 80.0, 2.0
        );
        taken = key_taken(build, self.key, float(self.long) - 8.0, float(cy) + 0.5, -16);
    } else {
        build.level(room, -8);
        build.solid(self.long - 10, 4, -16, self.long - 5, side - 3, -8);
        pad_to(
            build,
            float(self.long - 13),
            float(cy) + 0.5,
            -16,
            float(self.long) - 6.0,
            float(cy) + 0.5,
            -8,
        );
        keep_box(build, room, self.long - 10, cy - 1, self.long - 9, cy + 2, -8);
        pad_to(
            build,
            float(self.long - 8),
            float(cy) + 3.5,
            -8,
            float(self.long) - 3.0,
            float(cy) + 3.5,
            0,
        );
        keep_box(build, room, self.long - 5, cy + 2, self.long - 4, cy + 5, 0);
        taken = key_taken(build, self.key, 8.5, float(cy) + 2.5, -16);
    }
    if taken is not None {
        closets(
            build,
            taken,
            side,
            0,
            [2, 8],
            [GRIM_FOES.pick(dice, self.danger, True), GRIM_FOES.pick(dice, self.danger)],
        );
        late = build.delay(1.5);
        taken +>:Fires:+> late;
        wake = build.waiting();
        late +>:Fires:+> wake;
        build.foe(
            float(self.long) - 3.0, 2.5, 0, GRIM_FOES.pick(dice, self.danger), 180.0, waits=wake
        );
    }
    build.foe(10.5, float(cy) - 1.5, -16, "monster_zombie", 0.0);
    build.supply(2.5, 2.5, 0, Q3_HEALTH, "q3");
    build.supply(12.5, float(cy) + 2.5, -16, Q3_HEALTH, "q3");
}

impl GrimGate.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Grim gate" + (" (" + self.key[4:] + " door)" if self.key else "");
    self.source = Q3DM14;
    self.district = level_district(Q3DM14);
    self.long = dice.between(26, 28);
    self.wide = dice.between(18, 20);
    self.bobbing = dice.chance(0.5);
    self.tall = dice.between(28, 30);
    self.low = -11;
    self.high = self.tall + 1;
    self.enter = Port(face=2, along=float(self.wide // 2), floor=0);
    self.leaves = [];
    visitor.place(self);
}

impl GrimGate.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    mid = self.wide // 2;
    wall = 8;
    room = gate_into(build, dice, self.enter, self.long, self.wide, wall, 0, self.tall, self.key);
    build.level(room, -10);
    build.widen(room, 12, 1, -10, self.long - 1, self.wide - 1, 0);
    build.widen(room, 9, 1, -10, 12, self.wide - 1, -1);
    if self.bobbing {
        build.train(
            [3.0, 3.0, 1.0],
            [[12.0, float(mid - 1), -1.0], [12.0, float(mid - 1), -10.0]],
            80.0,
            2.0,
        );
        keep_box(build, room, 11, mid - 1, 12, mid + 2, 0);
    } else {
        stair(build, 21, 1, -10, 2, 10, 3);
    }
    build.way_out(float(self.long) - 3.0, float(mid), -10);
    below = wake_on(build, 13.0, 4.0, float(self.long - 6), float(self.wide - 4), -10.0);
    build.foe(
        float(self.long) - 4.5,
        3.5,
        -10,
        GRIM_FOES.pick(dice, self.danger, True),
        180.0,
        waits=below,
    );
    build.foe(
        float(self.long) - 4.5,
        float(self.wide) - 3.5,
        -10,
        GRIM_FOES.pick(dice, self.danger),
        180.0,
        waits=below,
    );
    build.foe(10.5, float(mid) + 3.5, -10, "monster_zombie", 0.0);
    for index in range(dice.between(2, 3)) {
        build.foe(
            float(wall) - 3.5,
            2.5 + float(index) * 4.0,
            0,
            GRIM_FOES.pick(dice, self.danger, index == 0),
            180.0,
        );
    }
    build.supply(2.5, 2.5, 0, Q3_HEALTH, "q3");
    build.supply(float(self.long) - 6.0, float(mid) + 3.5, -10, Q3_HEALTH, "q3");
}

impl make_q3dm14(name: str, key: str) -> Prefab {
    if name == "hall" {
        return GrimHall();
    }
    if name == "shaft" {
        return GrimShaft();
    }
    if name == "cells" {
        return GrimCells();
    }
    if name == "undercroft" {
        return GrimUndercroft();
    }
    if name == "oubliette" {
        return GrimOubliette(key=key or "key_silver");
    }
    return GrimGate(key=key);
}
