impl GrottoMouth.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Grotto mouth";
    self.source = E1M4;
    self.district = level_district(E1M4);
    self.top = dice.between(8, 10);
    self.shelf = dice.between(8, 9);
    self.wide = dice.between(16, 20);
    self.tall = self.top + dice.between(18, 22);
    self.lifted = dice.chance(0.4);
    self.plunge = dice.chance(0.8);
    edge_x = 1 + self.shelf;
    self.long = edge_x + self.top + dice.between(18, 20);
    self.low = -15;
    self.high = self.tall + 1;
    mid = self.wide // 2;
    self.enter = Port(face=2, along=float(mid), floor=self.top);
    self.leaves = [
        Port(face=0, along=float(mid), floor=0),
        Port(face=1, along=float(self.long - 6), floor=0),
        Port(face=1, along=4.0, floor=self.top),
    ];
    visitor.place(self);
}

impl GrottoMouth.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    mid = self.wide // 2;
    edge_x = 1 + self.shelf;
    cave = build.room(1, 1, 0, self.long - 1, self.wide - 1, self.tall, variant=dice.below(3));
    build.level(cave, self.top);
    build.solid(1, 1, 0, 4, self.wide - 1, self.top);
    slab(build, 4, 1, edge_x, self.wide - 1, self.top);
    arcade(build, edge_x - 1, 6, self.wide - 6, 0, self.top - 1, 5, True);
    if self.lifted {
        lift(build, edge_x, 1, edge_x + 3, 4, 0, self.top);
        keep_box(build, cave, edge_x - 1, 1, edge_x + 4, 5, self.top);
        keep_box(build, cave, edge_x, 1, edge_x + 4, 5, 0);
    } else {
        ramp(build, edge_x + self.top - 2, 1, 0, 2, self.top - 1, 3);
        keep_box(build, cave, edge_x - 1, 1, edge_x + 1, 4, self.top);
    }
    if self.plunge {
        build.pool(edge_x, 6, -8, edge_x + 8, self.wide - 2, 0, 2);
        sump(build, edge_x + 3, 9, -14, -8, 3);
        keep_box(build, cave, edge_x - 1, 7, edge_x, self.wide - 6, self.top);
    }
    gallery_end = self.long - 10;
    slab(build, edge_x, self.wide - 5, gallery_end, self.wide - 1, self.top);
    arcade(build, self.wide - 5, edge_x + 4, gallery_end - 1, 0, self.top - 1, 5, False);
    keep_box(build, cave, gallery_end - 1, self.wide - 5, gallery_end, self.wide - 1, self.top);
    stream_x = edge_x + self.top + 2;
    build.pool(stream_x, 1, -4, stream_x + 7, self.wide - 1, 0, 2, False, True, True);
    build.solid(stream_x, mid - 2, -4, stream_x + 7, mid + 2, 0);
    keep_box(build, cave, stream_x - 1, mid - 2, stream_x + 8, mid + 2, 0);
    build.room(2, mid + 2, 0, 4, mid + 5, 4);
    rock = build.train(
        [1.0, 3.0, 4.0],
        [[4.0, float(mid + 2), 0.0], [4.0, float(mid + 2), -5.0]],
        120.0,
        -1.0,
        True,
    );
    build.secret(2.0, float(mid + 2), 0.0, 4.0, float(mid + 5), 3.0);
    build.supply(3.0, float(mid) + 3.5, 0, "item_armor2");
    both = build.tally(2, "A secret cave has opened...");
    both +>:Fires:+> rock;
    build.push(2.5, 1.0, float(self.top) + 1.5, 1, True) +>:Fires:+> both;
    build.push(
        float(self.long - 1), float(mid) + 3.5, float(self.top) + 2.0, 2, True
    ) +>:Fires:+> both;
    build.doorway(cave, self.enter);
    for port in self.taken {
        build.doorway(cave, port);
    }
    clear = [
        [0, 0, edge_x + self.top, 5],
        [0, 0, edge_x + 1, self.wide],
        [stream_x - 1, 0, stream_x + 8, self.wide],
        [self.long - 5, mid - 3, self.long, mid + 3],
        [self.long - 9, self.wide - 5, self.long - 3, self.wide],
    ];
    if self.plunge {
        clear.append([edge_x - 1, 5, edge_x + 9, self.wide]);
    }
    boulders(build, dice, edge_x, 1, self.long - 1, self.wide - 1, 0, dice.between(3, 5), clear);
    low_rocks(
        build, dice, edge_x, 1, self.long - 1, self.wide - 1, 0, dice.between(4, 6), 2, clear
    );
    stalactites(
        build, dice, edge_x + 2, 3, self.long - 3, self.wide - 3, self.tall, dice.between(6, 10)
    );
    build.start(2.5, float(mid) + 0.5, self.top, 0.0);
    build.supply(2.5, float(mid) - 1.5, self.top, "item_shells");
    rim = build.touch(
        float(edge_x - 2),
        5.0,
        float(self.top),
        float(edge_x),
        float(self.wide - 1),
        float(self.top + 6),
    );
    below = build.waiting();
    rim +>:Fires:+> below;
    for index in range(dice.between(2, 3)) {
        build.foe(
            float(stream_x) + 8.5 + float(index) * 2.0,
            3.5 + float(index) * 3.0,
            0,
            E1M4_FOES.pick(dice, self.danger, index == 0),
            180.0,
            waits=below,
        );
    }
    build.foe(
        float(stream_x) + 8.5,
        float(self.wide) - 3.5,
        0,
        "monster_knight",
        0.0,
        patrol=[
            [float(stream_x) + 8.5, float(self.wide) - 3.5],
            [float(self.long) - 3.5, float(self.wide) - 3.5],
        ],
    );
    build.foe(
        float(stream_x) + 1.5,
        float(mid) + 0.5,
        6,
        E1M4_FOES.pick(dice, self.danger, False, True),
        180.0,
    );
    build.supply(float(edge_x) + 1.5, float(self.wide) - 2.5, 0, "item_health");
}

impl FloodedCaverns.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Flooded caverns";
    self.source = E1M4;
    self.district = level_district(E1M4);
    self.long = dice.between(28, 32);
    self.wide = dice.between(18, 22);
    self.tall = dice.between(24, 28);
    self.mode = dice.below(3);
    self.low = -15;
    self.high = self.tall + 1;
    far = float(self.long - 1 - self.shore) + float(self.shore) * 0.5;
    self.enter = Port(face=2, along=float(self.wide // 2), floor=0);
    self.leaves = [
        Port(face=0, along=float(self.wide // 2 - 2), floor=0),
        Port(face=3, along=far, floor=0),
        Port(face=0, along=float(self.wide - 3), floor=6),
    ];
    visitor.place(self);
}

impl FloodedCaverns.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    middle = self.wide // 2;
    cave = build.room(1, 1, 0, self.long - 1, self.wide - 1, self.tall, variant=dice.below(3));
    build.level(cave, 6);
    lake_x0 = 1 + self.shore;
    lake_x1 = self.long - 1 - self.shore;
    cx = (lake_x0 + lake_x1) // 2;
    build.pool(lake_x0, 1, -12, lake_x1, self.wide - 1, 0, 2);
    sump(build, lake_x0 + 3, 13, -14, -12, 3);
    stair(build, lake_x1 - 12, 1, -12, 0, 12, 2);
    x = lake_x0 + 2;
    index = 0;
    while x + 3 <= lake_x1 - 2 and self.mode != 1 {
        y = middle - 1 + (dice.between(-3, 3) if index > 0 else 0);
        y = max(4, min(self.wide - 8, y));
        build.solid(x, y, -12, x + 3, y + 3, 0);
        keep_ring(build, cave, x, y, x + 3, y + 3, 0);
        x += 5;
        index += 1;
    }
    stair(build, lake_x0 - 6, self.wide - 5, 0, 0, 6, 4);
    slab(build, lake_x0, self.wide - 5, self.long - 1, self.wide - 1, 6);
    stair(build, lake_x1, self.wide - 11, 0, 1, 6, 3);
    keep_box(build, cave, lake_x0 - 2, self.wide - 5, lake_x0 + 1, self.wide - 1, 6);
    keep_box(build, cave, lake_x1, self.wide - 7, lake_x1 + 3, self.wide - 4, 6);
    keep_box(build, cave, cx - 1, self.wide - 5, cx + 3, self.wide - 4, 6);
    if self.mode > 0 {
        build.solid(cx, 1, -3, cx + 1, self.wide - 5, self.tall);
        build.solid(cx, self.wide - 5, -3, cx + 1, self.wide - 1, 5);
        build.touch(
            float(lake_x0 - 3),
            1.0,
            0.0,
            float(lake_x0),
            float(self.wide - 6),
            6.0,
            True,
            "The way on is under the rock",
        );
    }
    build.doorway(cave, self.enter);
    for port in self.taken {
        build.doorway(cave, port);
    }
    near = [
        [0, middle - 3, lake_x0, middle + 3],
        [lake_x0 - 1, 0, lake_x0 + 1, self.wide],
        [0, self.wide - 6, lake_x0, self.wide],
    ];
    boulders(build, dice, 1, 1, lake_x0, self.wide - 1, 0, dice.between(2, 4), near);
    far_clear = [
        [lake_x1 - 1, 0, lake_x1 + 4, self.wide],
        [self.long - 5, middle - 5, self.long, middle + 3],
        [lake_x1, self.wide - 5, self.long, self.wide],
        [lake_x1, 0, self.long, 5],
    ];
    boulders(
        build, dice, lake_x1, 1, self.long - 1, self.wide - 1, 0, dice.between(2, 4), far_clear
    );
    stalactites(build, dice, lake_x0, 2, lake_x1, self.wide - 6, self.tall, dice.between(8, 12));
    for index in range(dice.between(1, 2)) {
        build.foe(float(lake_x0 + 3 + index * 5), float(middle) + 3.5, -6, "monster_fish", 90.0);
    }
    for index in range(dice.between(1, 2)) {
        build.foe(
            float(lake_x0 + 4 + index * 4),
            float(middle) + 0.5,
            7,
            E1M4_FOES.pick(dice, self.danger, False, True),
            180.0,
        );
    }
    halfway = build.touch(float(cx - 1), 1.0, -12.0, float(cx + 2), float(self.wide - 1), 6.0);
    halfway +>:Fires:+> build.summon(
        2,
        2,
        -8,
        E1M4_FOES.pick(dice, self.danger, False, True),
        float(lake_x0) + 1.5,
        float(middle) + 0.5,
        5,
        0.0,
    );
    out = build.touch(float(lake_x1 - 1), 1.0, -2.0, float(lake_x1 + 2), float(self.wide - 1), 6.0);
    guards = build.waiting();
    out +>:Fires:+> guards;
    for index in range(dice.between(2, 3)) {
        build.foe(
            float(lake_x1) + 3.5,
            3.5 + float(index) * 3.0,
            0,
            E1M4_FOES.pick(dice, self.danger, index == 0),
            180.0,
            waits=guards,
        );
    }
    build.foe(
        float(lake_x1) + 4.5,
        2.5,
        0,
        "monster_knight",
        90.0,
        patrol=[[float(lake_x1) + 4.5, 2.5], [float(lake_x1) + 4.5, float(self.wide) - 7.5]],
    );
    build.supply(2.5, 2.5, 0, "item_health");
    build.supply(float(self.long) - 2.5, 2.5, 0, "item_spikes");
}

impl TeleportGrotto.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Teleport grotto";
    self.source = E1M4;
    self.district = level_district(E1M4);
    self.long = dice.between(22, 26);
    self.wide = dice.between(22, 26);
    self.tall = dice.between(28, 32);
    self.ledge = dice.between(10, 12);
    self.bridge = dice.chance(0.5);
    self.low = -15;
    self.high = self.tall + 1;
    cx = float(self.long // 2);
    cy = float(self.wide // 2);
    self.enter = Port(face=2, along=cy, floor=0);
    self.leaves = [
        Port(face=1, along=cx, floor=self.ledge),
        Port(face=0, along=cy, floor=self.ledge),
        Port(face=3, along=cx, floor=self.ledge),
        Port(face=0, along=cy - 6.0, floor=0),
    ];
    visitor.place(self);
}

impl TeleportGrotto.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    cx = self.long // 2;
    cy = self.wide // 2;
    cave = build.room(1, 1, 0, self.long - 1, self.wide - 1, self.tall, variant=dice.below(3));
    build.level(cave, self.ledge);
    pool_x = max(4, cx - 8);
    build.pool(pool_x, cy - 4, -10, cx + 2, cy + 4, 0, 2, False, False);
    stair(build, pool_x, cy - 4, -4, 1, 4, 2);
    sump(build, cx - 2, cy - 1, -14, -10, 2);
    build.pool(cx + 3, 2, -5, self.long - 5, cy - 3, 0, 2);
    build.pool(cx + 3, cy + 3, -5, self.long - 5, self.wide - 2, 0, 2);
    under = self.ledge - 1;
    build.solid(6, self.wide - 5, under, self.long - 6, self.wide - 1, self.ledge);
    build.solid(self.long - 5, 6, under, self.long - 1, self.wide - 6, self.ledge);
    build.solid(6, 1, under, self.long - 6, 5, self.ledge);
    for x in range(cx - 5, cx - 1) {
        build.keep(cave, x, self.wide - 6, self.ledge);
        build.keep(cave, x, 5, self.ledge);
    }
    for y in range(cy + 2, cy + 6) {
        build.keep(cave, self.long - 6, y, self.ledge);
    }
    if self.bridge {
        slab(build, cx - 1, 5, cx + 2, self.wide - 5, self.ledge);
        keep_box(build, cave, cx - 2, 4, cx + 3, 6, self.ledge);
        keep_box(build, cave, cx - 2, self.wide - 6, cx + 3, self.wide - 4, self.ledge);
    }
    build.teleporter(
        float(cx) + 0.5,
        float(self.wide) - 5.5,
        0,
        float(cx) + 0.5,
        float(self.wide) - 3.0,
        self.ledge,
        90.0,
    );
    build.teleporter(
        float(self.long) - 7.5,
        float(cy) + 0.5,
        0,
        float(self.long) - 3.0,
        float(cy) + 0.5,
        self.ledge,
        0.0,
    );
    build.teleporter(float(cx) + 0.5, 5.5, 0, float(cx) + 0.5, 3.0, self.ledge, 270.0);
    build.doorway(cave, self.enter);
    for port in self.taken {
        build.doorway(cave, port);
    }
    stalactites(build, dice, 6, 6, self.long - 6, self.wide - 6, self.tall, dice.between(6, 10));
    clear = [
        [0, cy - 3, 5, cy + 3],
        [cx - 11, cy - 6, cx + 3, cy + 6],
        [cx - 2, self.wide - 10, self.long, self.wide],
        [cx - 2, 0, self.long, 10],
        [self.long - 10, cy - 9, self.long, cy + 3],
        [2, 2, 5, self.wide - 2],
    ];
    low_rocks(build, dice, 2, 2, self.long - 2, self.wide - 2, 0, dice.between(5, 8), 2, clear);
    for index in range(dice.between(2, 3)) {
        build.foe(
            4.5 + float(index) * 3.0, float(cy) + 4.5, 0, E1M4_FOES.pick(dice, self.danger), 0.0
        );
    }
    build.foe(
        3.5, 3.5, 0, "monster_knight", 90.0, patrol=[[3.5, 3.5], [3.5, float(self.wide) - 3.5]]
    );
    for index in range(dice.between(1, 2)) {
        build.foe(
            float(cx) + 0.5,
            float(cy) + 0.5,
            self.ledge + 4,
            E1M4_FOES.pick(dice, self.danger, False, True),
            0.0,
        );
    }
    nearing = build.touch(float(cx - 10), float(cy - 5), 0.0, float(cx - 8), float(cy + 6), 6.0);
    guards = build.waiting();
    nearing +>:Fires:+> guards;
    build.foe(
        float(self.long) - 3.0,
        float(cy) - 3.5,
        self.ledge,
        E1M4_FOES.pick(dice, self.danger, True),
        180.0,
        waits=guards,
    );
    build.foe(
        float(cx) + 4.5,
        float(self.wide) - 3.0,
        self.ledge,
        E1M4_FOES.pick(dice, self.danger, True),
        270.0,
        waits=guards,
    );
    build.foe(
        float(cx) - 4.5, 3.0, self.ledge, E1M4_FOES.pick(dice, self.danger), 90.0, waits=guards
    );
    build.supply(float(cx) - 2.5, float(self.wide) - 3.0, self.ledge, "item_health");
    build.supply(float(cx) + 3.5, 3.0, self.ledge, "item_spikes");
}

impl SilverGrotto.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Silver grotto (" + ("gold" if self.key == "key_gold" else "silver") + ")";
    self.source = E1M4;
    self.district = level_district(E1M4);
    self.long = dice.between(24, 28);
    self.hall_wide = dice.between(18, 20);
    self.wide = self.hall_wide + 4;
    self.tall = dice.between(26, 30);
    self.raised = dice.chance(0.5);
    self.low = -15;
    self.high = self.tall + 1;
    self.enter = Port(face=2, along=float(self.hall_wide // 2), floor=0);
    self.leaves = [];
    visitor.place(self);
}

impl SilverGrotto.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    side = self.hall_wide - 1;
    cave = build.room(1, 1, 0, self.long - 1, side, self.tall, variant=dice.below(3));
    build.doorway(cave, self.enter);
    lake_x = 8;
    build.pool(lake_x, 2, -12, self.long - 2, side - 1, 0, 2);
    sump(build, self.long - 6, 2, -14, -12, 3);
    ix = (lake_x + self.long - 2) // 2 + 1;
    iy = side // 2;
    top = 8 if self.raised else 0;
    build.solid(ix - 3, iy - 3, -12, ix + 3, iy + 3, top);
    build.level(cave, 8);
    ramp(build, 1, side - 4, 0, 0, 8, 4);
    slab(build, lake_x + 1, side - 4, self.long - 1, side, 8);
    keep_box(build, cave, lake_x - 1, side - 4, lake_x + 2, side, 8);
    if self.raised {
        slab(build, ix - 1, iy + 3, ix + 2, side - 4, 8);
        keep_box(build, cave, ix - 1, iy + 2, ix + 2, iy + 4, 8);
        keep_box(build, cave, ix - 1, side - 5, ix + 2, side - 3, 8);
    } else {
        keep_ring(build, cave, ix - 3, iy - 3, ix + 3, iy + 3, 0);
    }
    taken = key_cue(build, self.key, float(ix) + 0.5, float(iy) + 0.5, top);
    starts = [x for x in [lake_x + 2, lake_x + 7, lake_x + 12] if x + 3 < self.long - 2];
    closets(build, taken, side, starts, 8, 1, [E1M4_FOES.pick(dice, self.danger, False, True)]);
    taken +>:Fires:+> build.summon(
        2, 2, -8, E1M4_FOES.pick(dice, self.danger, True), 4.5, float(side) - 6.5, 0, 0.0
    );
    stalactites(build, dice, lake_x, 2, self.long - 2, side - 1, self.tall, dice.between(6, 10));
    build.foe(
        float(ix) + 2.5, float(iy) + 2.5, top, E1M4_FOES.pick(dice, self.danger, True), 180.0
    );
    build.foe(float(ix) - 5.0, float(iy) + 0.5, -6, "monster_fish", 0.0);
    build.foe(
        float(lake_x) + 2.5,
        float(side) - 2.5,
        8,
        E1M4_FOES.pick(dice, self.danger),
        0.0,
        patrol=[
            [float(lake_x) + 2.5, float(side) - 2.5],
            [float(self.long) - 3.5, float(side) - 2.5],
        ],
    );
    build.foe(3.5, 3.5, 0, "monster_knight", 0.0, patrol=[[3.5, 3.5], [3.5, float(side) - 6.5]]);
    build.supply(2.5, float(side) - 2.5, 0, "item_health");
}

impl WaterfallClimb.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Waterfall climb";
    self.source = E1M4;
    self.district = level_district(E1M4);
    self.n = dice.between(6, 8);
    self.lifted = dice.chance(0.4);
    self.long = self.n + 9;
    self.wide = dice.between(15, 17);
    top = 3 * self.n;
    self.tall = top + dice.between(8, 10);
    self.low = -13;
    self.high = self.tall + 1;
    self.enter = Port(face=2, along=float(self.wide - 5), floor=0);
    self.leaves = [
        Port(face=0, along=4.0, floor=top),
        Port(face=0, along=4.0, floor=self.n),
        Port(face=1, along=float(self.long // 2), floor=0),
    ];
    visitor.place(self);
}

impl WaterfallClimb.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    shaft = build.room(1, 1, 0, self.long - 1, self.wide - 1, self.tall, variant=dice.below(3));
    n = self.n;
    top = 3 * n;
    a = 4;
    land = a + n;
    build.pool(5, 7, -10, self.long - 1, self.wide - 3, 0, 2, False, False);
    stair(build, 5, 7, -4, 0, 4, 2);
    sump(build, 9, 9, -12, -10, 2);
    build.room(self.long - 5, self.wide - 3, -10, self.long - 3, self.wide - 1, -7);
    flood(build, self.long - 5, self.wide - 3, -10, self.long - 3, self.wide - 1, -7);
    build.secret(
        float(self.long - 5),
        float(self.wide - 3),
        -10.0,
        float(self.long - 3),
        float(self.wide - 1),
        -7.0,
    );
    build.supply(float(self.long) - 4.0, float(self.wide) - 2.0, -10, "item_armor1");
    ramp(build, a, 1, 0, 0, n, 3);
    build.solid(land, 1, max(0, n - 3), self.long - 1, 7, n);
    if self.lifted {
        lift(build, 1, 1, a, 4, 0, top);
        slab(build, a, 1, self.long - 1, 7, top);
        keep_box(build, shaft, 1, 1, a + 2, 5, top);
        keep_box(build, shaft, 1, 1, a + 1, 5, 0);
    } else {
        ramp(build, land - 1, 4, n, 2, n, 3);
        build.solid(1, 1, 2 * n - 3, a, 7, 2 * n);
        ramp(build, a, 1, 2 * n, 0, n, 3);
        build.solid(land, 1, top - 3, self.long - 1, 7, top);
        keep_box(build, shaft, land - 1, 1, land + 1, 8, n);
        keep_box(build, shaft, a - 1, 1, a + 1, 8, 2 * n);
        keep_box(build, shaft, land - 1, 1, land + 1, 5, top);
    }
    slab(build, land, 7, self.long - 1, 10, top);
    keep_box(build, shaft, land, 9, self.long - 2, 10, top);
    for index in range(4) {
        build.level(shaft, index * n);
    }
    build.doorway(shaft, self.enter);
    for port in self.taken {
        build.doorway(shaft, port);
    }
    foot = build.touch(float(a), 1.0, 0.0, float(a + 3), 4.0, 6.0);
    landing = build.waiting();
    foot +>:Fires:+> landing;
    build.foe(
        float(self.long) - 2.5, 5.5, n, E1M4_FOES.pick(dice, self.danger), 180.0, waits=landing
    );
    for index in range(dice.between(2, 3)) {
        build.foe(
            float(self.long // 2) + 0.5,
            float(self.wide) - 6.5,
            6 + index * 6,
            E1M4_FOES.pick(dice, self.danger, False, True),
            float(index * 120),
        );
    }
    build.foe(float(self.long) - 2.5, 3.5, top, E1M4_FOES.pick(dice, self.danger, True), 180.0);
    build.foe(
        6.5,
        float(self.wide) - 2.5,
        0,
        "monster_knight",
        0.0,
        patrol=[[6.5, float(self.wide) - 2.5], [float(self.long) - 3.5, float(self.wide) - 2.5]],
    );
    build.supply(float(self.long) - 2.5, 2.5, n, "item_health");
}

impl SecretCave.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Secret cave";
    self.source = E1M4;
    self.district = level_district(E1M4);
    self.long = dice.between(28, 32);
    self.wide = dice.between(16, 20);
    self.tall = dice.between(22, 25);
    self.island = dice.chance(0.5);
    self.wall_x = self.long - 9;
    self.low = -15;
    self.high = self.tall + 1;
    mid = self.wide // 2;
    self.enter = Port(face=2, along=float(mid), floor=0);
    self.leaves = [
        Port(face=0, along=float(mid), floor=0),
        Port(face=1, along=float(self.wall_x + 5), floor=0),
        Port(face=0, along=3.0, floor=2),
    ];
    visitor.place(self);
}

impl SecretCave.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    mid = self.wide // 2;
    w = self.wall_x;
    cave = build.room(1, 1, 0, w, self.wide - 1, self.tall, variant=dice.below(3));
    beyond = build.room(
        w + 1, 1, 0, self.long - 1, self.wide - 1, self.tall - 2, variant=dice.below(3)
    );
    build.widen(beyond, w, mid - 2, 0, w + 1, mid + 2, 8);
    count = build.tally(2, "A secret cave has opened...");
    count +>:Fires:+> build.opened(
        float(w), float(mid - 2), 0.0, float(w + 1), float(mid + 2), 8.0
    );
    ramp(build, 2, 1, 0, 0, 7, 4);
    slab(build, 9, 1, w, 5, 7);
    keep_box(build, cave, 7, 1, 10, 5, 7);
    build.level(cave, 7);
    bx = dice.between(10, w - 6);
    build.push(float(bx) + 0.5, 1.0, 1.2, 1) +>:Fires:+> count;
    kept: list[list[int]] = [
        [0, mid - 3, 5, mid + 3],
        [0, 0, w, 6],
        [w - 4, mid - 4, w + 1, mid + 4],
    ];
    px = 10;
    build.pool(px, mid - 4, -6, w - 4, mid + 4, 0, 2);
    sump(build, w - 7, mid - 3, -12, -6, 2);
    kept.append([px - 1, mid - 5, w - 3, mid + 5]);
    if self.island {
        build.solid(px + 3, mid - 1, -6, px + 6, mid + 2, 0);
        keep_ring(build, cave, px + 3, mid - 1, px + 6, mid + 2, 0);
        build.solid(px + 4, mid, 0, px + 5, mid + 1, 3);
        build.push(float(px + 5), float(mid) + 0.5, 1.2, 0) +>:Fires:+> count;
    } else {
        lx = dice.between(9, w - 8);
        slab(build, lx, self.wide - 5, lx + 6, self.wide - 1, 5);
        stair(build, lx - 5, self.wide - 4, 0, 0, 5, 3);
        keep_box(build, cave, lx - 2, self.wide - 5, lx + 1, self.wide - 1, 5);
        build.push(float(lx) + 5.5, float(self.wide - 1), 6.2, 3) +>:Fires:+> count;
        kept.append([lx - 6, self.wide - 6, lx + 7, self.wide]);
    }
    for index in range(2) {
        count +>:Fires:+> build.summon(
            3 + index * 5,
            2,
            -14,
            E1M4_FOES.pick(dice, self.danger, False, True),
            float(w) - 3.5 - float(index) * 3.0,
            float(mid) + 0.5,
            4,
            180.0,
        );
    }
    build.solid(w + 1, 1, 0, self.long - 1, 5, 2);
    build.solid(w + 3, 5, 0, w + 6, 6, 1);
    build.doorway(cave, self.enter);
    for port in self.taken {
        build.doorway(beyond, port);
    }
    boulders(build, dice, 1, 1, w, self.wide - 1, 0, dice.between(2, 4), kept);
    low_rocks(build, dice, 1, 1, w, self.wide - 1, 0, dice.between(3, 5), 2, kept);
    stalactites(build, dice, 3, 3, w - 2, self.wide - 3, self.tall, dice.between(5, 8));
    for index in range(dice.between(2, 3)) {
        build.foe(
            float(w) - 4.5 - float(index) * 3.0,
            3.5 + float(index) * 3.0,
            0,
            E1M4_FOES.pick(dice, self.danger, index == 0),
            180.0,
        );
    }
    build.foe(
        4.5,
        float(self.wide) - 3.5,
        0,
        "monster_knight",
        0.0,
        patrol=[[4.5, float(self.wide) - 3.5], [float(w) - 3.5, float(self.wide) - 6.5]],
    );
    build.foe(float(w) - 2.5, 3.0, 7, E1M4_FOES.pick(dice, self.danger, True), 180.0);
    inside = build.waiting();
    count +>:Fires:+> inside;
    for index in range(dice.between(2, 3)) {
        build.foe(
            float(self.long) - 3.5,
            6.5 + float(index) * 3.0,
            0,
            E1M4_FOES.pick(dice, self.danger, True),
            180.0,
            waits=inside,
        );
    }
    build.supply(float(self.long) - 2.5, 2.5, 2, "item_rockets");
    build.supply(2.5, 2.5, 0, "item_health");
}

impl SunkenTunnel.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Sunken tunnel";
    self.source = E1M4;
    self.district = level_district(E1M4);
    self.cave_a = dice.between(16, 19);
    self.rock = dice.between(6, 8);
    self.cave_b = dice.between(13, 15);
    self.wide = dice.between(15, 18);
    self.tall = dice.between(20, 23);
    self.lane = self.wide - 6;
    self.shelf = dice.chance(0.4);
    self.long = 1 + self.cave_a + self.rock + self.cave_b + 1;
    self.low = -15;
    self.high = self.tall + 1;
    self.enter = Port(face=2, along=float(dice.between(3, self.wide - 10)), floor=0);
    far = float(self.long - 1 - self.cave_b // 2);
    self.leaves = [
        Port(face=0, along=4.0, floor=0),
        Port(face=0, along=float(self.wide - 3), floor=8),
        Port(face=3, along=far, floor=0),
    ];
    visitor.place(self);
}

impl SunkenTunnel.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    wall_x = 1 + self.cave_a;
    far_x = wall_x + self.rock;
    first = build.room(1, 1, 0, wall_x, self.wide - 1, self.tall, variant=dice.below(3));
    second = build.room(
        far_x, 1, 0, self.long - 1, self.wide - 1, self.tall, variant=dice.below(3)
    );
    pool_y = self.lane - 3;
    build.pool(3, pool_y, -7, 11, self.lane + 4, 0, 2, False, False);
    build.pool(far_x, pool_y, -7, far_x + 8, self.lane + 4, 0, 2, False, False);
    stair(build, 3, pool_y, -7, 0, 7, 2);
    stair(build, far_x, pool_y, -7, 0, 7, 2);
    sump(build, 6, self.lane + 1, -13, -7, 3);
    sump(build, far_x + 3, self.lane + 1, -13, -7, 3);
    build.room(11, self.lane - 1, -7, far_x, self.lane + 4, -3);
    flood(build, 11, self.lane - 1, -7, far_x, self.lane + 4, -3);
    px = wall_x + self.rock // 2 - 1;
    build.room(px, self.lane - 1, -7, px + 3, self.lane + 4, 1);
    flood(build, px, self.lane, -7, px + 3, self.lane + 3, -4);
    build.solid(px, self.lane + 3, -7, px + 3, self.lane + 4, -4);
    build.solid(px, self.lane - 1, -7, px + 3, self.lane, -4);
    build.secret(float(px), float(self.lane - 1), -4.0, float(px + 3), float(self.lane + 4), 0.0);
    build.supply(float(px) + 1.5, float(self.lane) - 0.5, -4, "item_health");
    build.touch(
        1.0, 1.0, 0.0, 3.0, float(self.wide - 1), 6.0, True, "The way on is under the water"
    );
    build.level(first, 8);
    slab(build, 3, self.wide - 5, wall_x, self.wide - 1, 8);
    lift(build, 12, self.wide - 9, 15, self.wide - 5, 0, 8);
    keep_box(build, first, 11, self.wide - 10, 16, self.wide - 4, 8);
    keep_box(build, first, 11, self.wide - 10, 16, self.wide - 5, 0);
    keep_box(build, first, 4, self.wide - 5, 9, self.wide - 4, 8);
    if self.shelf {
        slab(build, wall_x, self.wide - 4, far_x, self.wide - 1, 8);
        build.widen(first, wall_x, self.wide - 4, 8, far_x, self.wide - 1, 13);
    }
    build.foe(
        float(wall_x) - 2.5, float(self.wide) - 3.0, 8, E1M4_FOES.pick(dice, self.danger), 180.0
    );
    build.level(second, 8);
    slab(build, far_x, self.wide - 5, self.long - 1, self.wide - 1, 8);
    lift(build, self.long - 4, self.wide - 9, self.long - 1, self.wide - 5, 0, 8);
    keep_box(build, second, self.long - 5, self.wide - 10, self.long - 1, self.wide - 4, 8);
    keep_box(build, second, self.long - 5, self.wide - 10, self.long - 1, self.wide - 5, 0);
    keep_box(build, second, far_x + 9, self.wide - 5, far_x + 12, self.wide - 4, 8);
    build.foe(
        float(far_x) + 4.5,
        float(self.wide) - 2.5,
        8,
        E1M4_FOES.pick(dice, self.danger),
        0.0,
        patrol=[
            [float(far_x) + 4.5, float(self.wide) - 2.5],
            [float(self.long) - 6.5, float(self.wide) - 2.5],
        ],
    );
    build.doorway(first, self.enter);
    for port in self.taken {
        build.doorway(second, port);
    }
    clear_a = [[0, 0, 5, self.wide], [0, self.wide - 11, wall_x, self.wide]];
    boulders(build, dice, 1, 1, wall_x, self.wide - 1, 0, dice.between(2, 3), clear_a);
    low_rocks(build, dice, 1, 1, wall_x, self.wide - 1, 0, dice.between(3, 5), 2, clear_a);
    clear_b = [
        [far_x - 1, self.wide - 11, self.long, self.wide],
        [self.long - 6, 0, self.long, 7],
        [self.long - 1 - self.cave_b // 2 - 3, 0, self.long - 1 - self.cave_b // 2 + 3, 5],
    ];
    boulders(build, dice, far_x, 1, self.long - 1, self.wide - 1, 0, dice.between(2, 4), clear_b);
    low_rocks(
        build, dice, far_x, 1, self.long - 1, self.wide - 1, 0, dice.between(2, 4), 2, clear_b
    );
    for index in range(dice.between(1, 2)) {
        build.foe(float(13 + index * 4), float(self.lane) + 1.5, -6, "monster_fish", 0.0);
    }
    build.foe(float(wall_x) - 3.5, 2.5, 0, E1M4_FOES.pick(dice, self.danger, True), 180.0);
    out = build.touch(
        float(far_x), float(self.lane - 1), -2.0, float(far_x + 8), float(self.lane + 4), 6.0
    );
    guards = build.waiting();
    out +>:Fires:+> guards;
    for index in range(dice.between(2, 3)) {
        build.foe(
            float(self.long) - 3.5,
            2.5 + float(index) * 3.0,
            0,
            E1M4_FOES.pick(dice, self.danger, index == 0),
            180.0,
            waits=guards,
        );
    }
    build.foe(
        float(self.long) - 6.5,
        2.5,
        0,
        "monster_knight",
        90.0,
        patrol=[[float(self.long) - 6.5, 2.5], [float(self.long) - 6.5, float(self.wide) - 8.5]],
    );
    build.supply(float(self.long) - 2.5, float(self.wide) - 2.5, 0, "item_spikes");
}

impl GrottoExit.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Grotto exit" + (" (" + self.key[4:] + " door)" if self.key else "");
    self.source = E1M4;
    self.district = level_district(E1M4);
    self.long = dice.between(28, 31);
    self.wide = dice.between(15, 17);
    self.tall = dice.between(26, 30);
    self.causeway = dice.chance(0.85);
    self.ledge_x = self.long - 1 - 6;
    self.low = -15;
    self.high = self.tall + 1;
    self.enter = Port(face=2, along=float(self.wide // 2), floor=0);
    self.leaves = [];
    visitor.place(self);
}

impl GrottoExit.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    middle = self.wide // 2;
    cave = build.room(1, 1, 0, self.long - 1, self.wide - 1, self.tall, variant=dice.below(3));
    build.level(cave, 7);
    build.doorway(cave, self.enter);
    wall = self.ledge_x - 1;
    build.solid(self.ledge_x, 1, 0, self.long - 1, self.wide - 1, 3);
    build.solid(wall, 1, 0, wall + 1, middle - 2, self.tall);
    build.solid(wall, middle + 2, 0, wall + 1, self.wide - 1, self.tall);
    build.solid(wall, middle - 2, 11, wall + 1, middle + 2, self.tall);
    stair(build, wall - 3, middle - 2, 0, 0, 3, 4);
    build.solid(wall, middle - 2, 0, wall + 1, middle + 2, 3);
    if self.key {
        build.rising_door(
            float(wall),
            float(middle - 2),
            3.0,
            float(wall + 1),
            float(middle + 2),
            11.0,
            {"key": self.key, "wait": "-1"},
        );
    }
    build.way_out(float(self.ledge_x) + 3.0, float(middle), 3);
    slab(build, 9, 1, wall, 5, 7);
    stair(build, 2, 1, 0, 0, 7, 3);
    keep_box(build, cave, 7, 1, 10, 5, 7);
    clear = [
        [0, middle - 3, 5, middle + 3],
        [wall - 5, middle - 3, wall + 1, middle + 3],
        [0, 0, wall, 6],
    ];
    if self.causeway {
        px = 10;
        build.pool(px, 1, -5, px + 7, self.wide - 1, 0, 2, False, True, True);
        sump(build, px + 3, 2, -10, -5, 3);
        build.solid(px, middle - 1, -5, px + 7, middle + 2, 0);
        keep_box(build, cave, px - 1, middle - 1, px + 8, middle + 2, 0);
        clear.append([px - 1, 0, px + 8, self.wide]);
    }
    boulders(build, dice, 1, 6, wall, self.wide - 1, 0, dice.between(2, 3), clear);
    low_rocks(build, dice, 1, 6, wall, self.wide - 1, 0, dice.between(3, 5), 2, clear);
    stalactites(build, dice, 3, 3, wall - 1, self.wide - 3, self.tall, dice.between(5, 8));
    nearing = build.touch(
        float(wall - 6), float(middle - 2), 0.0, float(wall - 3), float(middle + 2), 6.0
    );
    guards = build.waiting();
    nearing +>:Fires:+> guards;
    nearing +>:Fires:+> build.summon(
        2, middle - 1, -8, E1M4_FOES.pick(dice, self.danger, True), 3.5, float(middle) + 0.5, 0, 0.0
    );
    for index in range(dice.between(2, 3)) {
        build.foe(
            float(wall) - 2.5 - float(index) * 3.0,
            3.0,
            7,
            E1M4_FOES.pick(dice, self.danger, True),
            270.0,
            waits=guards,
        );
    }
    for index in range(dice.between(2, 3)) {
        build.foe(
            float(wall) - 5.5 - float(index % 2) * 3.0,
            float(self.wide) - 2.5 - float(index),
            0,
            E1M4_FOES.pick(dice, self.danger, index == 0),
            180.0,
        );
    }
    build.foe(
        4.5,
        float(self.wide) - 2.5,
        0,
        "monster_knight",
        0.0,
        patrol=[[4.5, float(self.wide) - 2.5], [float(wall) - 6.5, float(self.wide) - 2.5]],
    );
    build.supply(2.5, float(self.wide) - 2.5, 0, "item_health");
}

impl make_e1m4(name: str, key: str) -> Prefab {
    if name == "mouth" {
        return GrottoMouth();
    }
    if name == "caverns" {
        return FloodedCaverns();
    }
    if name == "teleports" {
        return TeleportGrotto();
    }
    if name == "silver" {
        return SilverGrotto(key=key or "key_silver");
    }
    if name == "waterfall" {
        return WaterfallClimb();
    }
    if name == "secret" {
        return SecretCave();
    }
    if name == "tunnel" {
        return SunkenTunnel();
    }
    return GrottoExit(key=key);
}
