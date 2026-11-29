impl rounds(build: Raising, kind: str, x0: float, y0: float, x1: float, y1: float, z: int) {
    build.foe(x0, y0, z, kind, 0.0, patrol=[[x0, y0], [x1, y1]]);
}

impl TormentYard.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Torment yard";
    self.source = E3M6;
    self.district = level_district(E3M6);
    self.long = dice.between(26, 30);
    self.wide = dice.between(19, 22);
    self.tall = dice.between(21, 25);
    self.sunk = dice.between(6, 7);
    self.climb = dice.below(2);
    self.closets = dice.between(1, 2);
    self.quad = dice.chance(0.6);
    self.side = self.wide - 5;
    self.low = -2 * self.sunk - 1;
    self.high = self.tall + 1;
    self.enter = Port(face=2, along=float(self.side // 2), floor=0);
    self.leaves = [
        Port(face=0, along=float(6 + self.side) * 0.5, floor=-self.sunk),
        Port(face=3, along=float(self.long - 5), floor=0),
        Port(face=0, along=3.5, floor=0),
    ];
    visitor.place(self);
}

impl TormentYard.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    long = self.long;
    low = -self.sunk;
    side = self.side;
    mid = (6 + side) // 2;
    yard = build.room(1, 1, 0, long - 1, side, self.tall, variant=dice.below(3));
    build.level(yard, low);
    build.widen(yard, 7, 6, low, long - 1, side, 0);
    if self.climb == 0 {
        stair(build, 6 + self.sunk, mid - 2, low, 2, self.sunk, 4);
        keep_run(build, yard, 6, mid - 2, 7, mid + 2, 0);
    } else {
        lift(build, 7, mid - 2, 10, mid + 2, low, 0);
        keep_run(build, yard, 6, mid - 3, 7, mid + 3, 0);
        keep_run(build, yard, 6, 6, 10, 7, 0);
    }
    fx = 10 + self.sunk;
    build.solid(fx, 6, -1, fx + 3, side, 0);
    keep_run(build, yard, fx, side - 2, fx + 3, side, 0);
    build.supply(float(fx) + 1.5, float(side) - 1.5, 0, "item_rockets");
    clear = [
        [6, mid - 4, 12 + self.sunk, mid + 4],
        [long - 4, mid - 4, long, mid + 4],
        [fx - 1, 6, fx + 4, side],
    ];
    pillars(build, 12 + self.sunk, 8, long - 3, side - 1, low, low + 7, 4, clear);
    build.doorway(yard, self.enter);
    for port in self.taken {
        build.doorway(yard, port);
    }
    build.start(2.5, float(side // 2) + 0.5, 0, 0.0);
    build.supply(2.5, 2.5, 0, "item_shells");
    foot = build.touch(
        7.0, float(mid - 3), float(low), float(9 + self.sunk), float(mid + 3), float(low + 6)
    );
    burst = build.delay(0.5);
    foot +>:Fires:+> burst;
    loose = build.waiting();
    burst +>:Fires:+> loose;
    for index in range(self.closets) {
        at = long - 8 - index * 7;
        build.room(at, side + 1, low, at + 3, side + 4, low + 7);
        build.widen(yard, at, side, low, at + 3, side + 1, low + 6);
        burst +>:Fires:+> bursting(
            build,
            float(at),
            float(side),
            float(low),
            float(at + 3),
            float(side + 1),
            float(low + 6),
        );
        build.foe(
            float(at) + 1.5,
            float(side) + 2.5,
            low,
            "monster_demon1" if index == 0 else E3M6_FOES.pick(dice, self.danger, True),
            270.0,
            waits=loose,
        );
    }
    rounds(build, "monster_ogre", 9.5, 3.5, float(long) - 3.5, 3.5, 0);
    rounds(build, "monster_ogre", 3.5, 3.5, 3.5, float(side) - 2.5, 0);
    build.foe(
        float(long // 2) + 0.5,
        float(mid) + 0.5,
        4,
        "monster_wizard",
        180.0,
        patrol=[[float(long // 2) + 0.5, float(mid) + 0.5], [float(long) - 4.5, float(mid) + 0.5]],
    );
    build.foe(
        float(long) - 3.5,
        float(mid) + 2.5,
        low,
        E3M6_FOES.pick(dice, self.danger),
        180.0,
        waits=loose,
    );
    if self.quad {
        qx = 14 + dice.below(max(1, long - 20));
        build.room(qx, 2, low, qx + 3, 6, -1);
        press = build.push(float(long - 1), float(side) - 2.5, float(low) + 1.5, 2);
        press +>:Fires:+> build.sinking(float(qx), 5.0, float(qx + 3), 6.0, -1, self.sunk - 1);
        build.secret(float(qx), 2.0, float(low), float(qx + 3), 5.0, float(low + 3));
        build.supply(float(qx) + 1.5, 3.5, low, "item_artifact_super_damage");
        press +>:Fires:+> build.summon(
            1, 7, low - 4, E3M6_FOES.pick(dice, self.danger, True), 3.5, float(side) - 3.5, 0, 0.0
        );
    }
    build.supply(float(long) - 2.5, float(side) - 2.5, low, "item_health");
}

impl TormentBridge.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Torment bridge";
    self.source = E3M6;
    self.district = level_district(E3M6);
    self.deep = dice.between(15, 18);
    self.long = dice.between(28, 32) + self.deep - 11;
    self.wide = dice.between(15, 17);
    self.tall = dice.between(15, 18);
    self.island = dice.chance(0.5);
    self.low = -self.deep - 1;
    self.high = self.tall + 1;
    middle = float(self.wide // 2);
    self.enter = Port(face=2, along=middle, floor=0);
    self.leaves = [
        Port(face=0, along=middle, floor=0),
        Port(face=1, along=float(self.long - 4), floor=0),
        Port(face=3, along=float(self.long - 4), floor=0),
        Port(face=1, along=float(self.long // 2 + 3), floor=-self.deep),
    ];
    visitor.place(self);
}

impl TormentBridge.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    long = self.long;
    wide = self.wide;
    middle = wide // 2;
    low = -self.deep;
    hall = build.room(1, 1, low, long - 1, wide - 1, self.tall, variant=dice.below(3));
    build.level(hall, 0);
    x0 = 6;
    x1 = long - 7;
    build.solid(1, 1, low, x0, wide - 1, 0);
    build.solid(x1, 1, low, long - 1, wide - 1, 0);
    lane = middle - 1;
    m = (x0 + x1) // 2;
    if self.island {
        build.solid(m - 2, lane - 1, low, m + 3, lane + 4, 0);
        build.solid(x0, lane, -1, m - 2, lane + 3, 0);
        build.solid(m + 3, lane, -1, x1, lane + 3, 0);
        lift(build, m - 2, lane + 4, m + 1, lane + 7, low, 0);
        keep_run(build, hall, m - 2, lane + 3, m + 1, lane + 4, 0);
        keep_run(build, hall, m - 3, lane + 4, m + 2, lane + 8, low);
    } else {
        build.solid(x0, lane, -1, x1, lane + 3, 0);
    }
    keep_run(build, hall, x0 - 1, lane, x0, lane + 3, 0);
    keep_run(build, hall, x1, lane, x1 + 1, lane + 3, 0);
    stair(build, x0 + self.deep - 1, 1, low, 2, self.deep, 3);
    keep_run(build, hall, x0 - 1, 1, x0, 4, 0);
    build.doorway(hall, self.enter);
    for port in self.taken {
        build.doorway(hall, port);
    }
    rounds(
        build,
        "monster_ogre",
        float(x0 + self.deep) + 1.5,
        float(wide) - 3.5,
        float(x1) - 1.5,
        float(wide) - 3.5,
        low,
    );
    rounds(
        build,
        E3M6_FOES.pick(dice, self.danger, True),
        float(x1) - 1.5,
        5.5,
        float(x0 + self.deep) + 1.5,
        5.5,
        low,
    );
    crossing = build.touch(float(m - 1), float(lane), 0.0, float(m + 2), float(lane + 3), 6.0);
    guard = build.waiting();
    crossing +>:Fires:+> guard;
    crossing +>:Fires:+> build.summon(
        1, 1, low - 1, E3M6_FOES.pick(dice, self.danger), 3.5, float(middle) + 0.5, 0, 0.0
    );
    if not self.island {
        build.teleporter(
            float(x1) - 2.5, float(middle) + 0.5, low, 3.0, float(middle) + 2.5, 0, 0.0
        );
    }
    build.room(3, wide - 5, low, 5, wide - 2, low + 4);
    build.secret_door(5.0, float(wide - 5), float(low), 6.0, float(wide - 2), float(low + 4), 2);
    build.secret(3.0, float(wide - 5), float(low), 5.0, float(wide - 2), float(low + 3));
    build.supply(
        4.0,
        float(wide) - 3.5,
        low,
        "item_artifact_super_damage" if dice.chance(0.4) else "item_armor2",
    );
    for index in range(dice.between(2, 3)) {
        build.foe(
            float(x1) + 3.5,
            3.5 + float(index) * 4.0,
            0,
            E3M6_FOES.pick(dice, self.danger, index == 0),
            180.0,
            waits=guard,
        );
    }
    build.foe(float(m) + 0.5, float(middle) + 3.5, 3, "monster_wizard", 180.0, waits=guard);
    build.supply(float(x0 + self.deep + 2) + 0.5, 3.0, low, "item_health");
    build.supply(float(long) - 2.5, 2.5, 0, "item_spikes");
}

impl TrainPit.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Train pit";
    self.source = E3M6;
    self.district = level_district(E3M6);
    self.deep = dice.between(12, 14);
    self.long = dice.between(28, 32) + self.deep - 9;
    self.wide = dice.between(16, 18);
    self.tall = dice.between(18, 21);
    self.fired = dice.chance(0.5);
    self.riser = dice.chance(0.4);
    self.low = -self.deep - 1;
    self.high = self.tall + 1;
    middle = float(self.wide // 2);
    self.enter = Port(face=2, along=middle, floor=0);
    self.leaves = [
        Port(face=0, along=middle, floor=0),
        Port(face=1, along=float(self.long - 4), floor=0),
        Port(face=3, along=float(self.long - 4), floor=0),
        Port(face=1, along=float(self.long // 2), floor=-self.deep),
    ];
    visitor.place(self);
}

impl TrainPit.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    long = self.long;
    wide = self.wide;
    low = -self.deep;
    hall = build.room(1, 1, low, long - 1, wide - 1, self.tall, variant=dice.below(3));
    build.level(hall, 0);
    x0 = 7;
    x1 = long - 8;
    build.solid(1, 1, low, x0, wide - 1, 0);
    build.solid(x1, 1, low, long - 1, wide - 1, 0);
    ty = wide // 2 - 1 + dice.between(-2, 0);
    ride = build.train(
        [3.0, 3.0, 1.0],
        [[float(x0), float(ty), -1.0], [float(x1 - 3), float(ty), -1.0]],
        100.0,
        2.0,
        self.fired,
    );
    keep_run(build, hall, x0 - 1, ty - 1, x0, ty + 4, 0);
    keep_run(build, hall, x1, ty - 1, x1 + 1, ty + 4, 0);
    if self.fired {
        build.touch(
            1.0, 1.0, 0.0, 4.0, float(wide - 1), 6.0, True, "Press the button to call the platform"
        );
        build.push(4.5, 1.0, 1.5, 1) +>:Fires:+> ride;
    }
    stair(build, x0 + self.deep - 1, 1, low, 2, self.deep, 3);
    keep_run(build, hall, x0 - 1, 1, x0, 4, 0);
    py = wide - 5;
    if self.riser {
        build.train(
            [3.0, 3.0, 1.0],
            [[float(x1 - 3), float(py), float(low - 1)], [float(x1 - 3), float(py), -1.0]],
            80.0,
            3.0,
        );
    } else {
        lift(build, x1 - 3, py, x1, py + 3, low, 0);
    }
    keep_run(build, hall, x1, py - 1, x1 + 1, py + 4, 0);
    keep_run(build, hall, x1 - 4, py - 1, x1, py + 4, low);
    build.teleporter(
        float(x0 + self.deep) + 3.5, 7.5, low, float(long) - 3.5, float(wide // 2) + 0.5, 0, 0.0
    );
    build.doorway(hall, self.enter);
    for port in self.taken {
        build.doorway(hall, port);
    }
    rounds(
        build,
        E3M6_FOES.pick(dice, self.danger, True),
        float(x0 + self.deep) + 1.5,
        4.5,
        float(x1) - 5.5,
        4.5,
        low,
    );
    rounds(
        build,
        "monster_hell_knight",
        float(x1) - 5.5,
        float(wide) - 3.5,
        float(x0 + self.deep) + 1.5,
        float(wide) - 3.5,
        low,
    );
    over = build.touch(float(x0 + 3), float(ty), -1.0, float(x1 - 3), float(ty + 3), 5.0);
    guard = build.waiting();
    over +>:Fires:+> guard;
    for index in range(dice.between(2, 3)) {
        build.foe(
            float(x1) + 3.5,
            3.5 + float(index) * 4.0,
            0,
            E3M6_FOES.pick(dice, self.danger, index == 0),
            180.0,
            waits=guard,
        );
    }
    build.foe(float(long // 2) + 0.5, float(ty) + 1.5, 4, "monster_wizard", 180.0, waits=guard);
    build.supply(3.5, float(wide) - 3.5, 0, "item_spikes");
    build.supply(float(x1) + 2.5, float(wide) - 2.5, 0, "item_health");
}

impl SpikeCage.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Spike cage";
    self.source = E3M6;
    self.district = level_district(E3M6);
    self.long = dice.between(24, 28);
    self.wide = dice.between(16, 18);
    self.gallery = dice.between(9, 10);
    self.tall = self.gallery + dice.between(17, 20);
    self.climb = dice.below(2);
    self.niche = dice.chance(0.7);
    self.low = -9;
    self.high = self.tall + 1;
    g = self.gallery;
    self.enter = Port(face=2, along=float(self.wide // 2), floor=0);
    self.leaves = [
        Port(face=0, along=float(self.wide - 3), floor=g),
        Port(face=1, along=float(self.long - 11), floor=g),
        Port(face=3, along=float(self.long - 11), floor=g),
        Port(face=0, along=float(self.wide // 2), floor=0),
    ];
    visitor.place(self);
}

impl SpikeCage.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    long = self.long;
    wide = self.wide;
    g = self.gallery;
    mid = wide // 2;
    cage = build.room(1, 1, 0, long - 1, wide - 1, self.tall, variant=dice.below(3));
    build.level(cage, g);
    start = 4 + g if self.climb == 0 else 8;
    build.solid(start, 1, g - 1, long - 1, 5, g);
    build.solid(8, wide - 5, g - 1, long - 1, wide - 1, g);
    build.solid(long - 7, 5, g - 1, long - 1, wide - 5, g);
    if self.climb == 0 {
        stair(build, 4, 1, 0, 0, g, 4);
        keep_run(build, cage, start - 2, 1, start + 1, 5, g);
    } else {
        lift(build, 5, 1, 8, 5, 0, g);
        build.solid(8, 1, g - 1, 9, 5, g);
        keep_run(build, cage, 7, 1, 9, 5, g);
        keep_run(build, cage, 4, 1, 8, 6, 0);
    }
    keep_run(build, cage, 10, wide - 6, 13, wide - 5, g);
    cross_wall(build, 8, 5 if self.climb == 0 else 1, wide - 1, 0, g - 1, mid - 2);
    cross_wall(build, long - 8, 1, wide - 1, 0, g - 1, mid - 2);
    sunken(build, cage, 10, 6, long - 9, wide - 6, 0, 2);
    zone = build.touch(7.0, 1.0, 0.0, float(long - 8), float(wide - 1), float(g + 5), False);
    for x in range(9, long - 11, 4) {
        zone +>:Fires:+> build.spikes(float(x) + 0.5, 1.2, 1.2, 1);
        zone +>:Fires:+> build.spikes(float(x) + 2.5, float(wide) - 1.2, 1.2, 3);
    }
    zone +>:Fires:+> build.spikes(float(start) + 0.2, 3.0, float(g) + 2.5, 0);
    zone +>:Fires:+> build.spikes(8.2, float(wide) - 3.0, float(g) + 2.5, 0);
    build.doorway(cage, self.enter);
    for port in self.taken {
        build.doorway(cage, port);
    }
    if self.niche {
        build.solid(long - 4, mid - 3, g, long - 1, mid + 3, self.tall);
        build.room(long - 3, mid - 2, g, long - 1, mid + 2, g + 6);
        build.widen(cage, long - 4, mid - 2, g, long - 3, mid + 2, g + 6);
        shot = build.cue(
            [build.button(float(long - 4), float(mid) + 0.5, float(g) + 8.0, 2, "", True)], "button"
        );
        shot +>:Fires:+> build.opened(
            float(long - 4), float(mid - 2), float(g), float(long - 3), float(mid + 2), float(g + 6)
        );
        build.secret(
            float(long - 3), float(mid - 2), float(g), float(long - 1), float(mid + 2), float(g + 4)
        );
        inside = build.waiting();
        shot +>:Fires:+> inside;
        shot +>:Fires:+> build.summon(
            1,
            1,
            -8,
            E3M6_FOES.pick(dice, self.danger, True),
            float(long) - 5.5,
            float(wide) - 3.0,
            g,
            180.0,
        );
        build.foe(
            float(long) - 2.0, float(mid) - 0.5, g, "monster_hell_knight", 180.0, waits=inside
        );
        build.supply(float(long) - 2.0, float(mid) + 1.0, g, "item_armor2");
    }
    rounds(build, "monster_ogre", 9.5, float(mid) + 0.5, float(long) - 9.5, float(mid) + 0.5, 0);
    rounds(
        build,
        E3M6_FOES.pick(dice, self.danger),
        float(long) - 4.5,
        7.5,
        float(long) - 4.5,
        float(wide) - 7.5,
        g,
    );
    guard = build.waiting();
    zone +>:Fires:+> guard;
    for index in range(dice.between(2, 3)) {
        build.foe(
            float(12 + index * 5) + 0.5,
            float(wide) - 2.5 if index % 2 == 0 else 3.0,
            g,
            E3M6_FOES.pick(dice, self.danger, index == 0),
            270.0,
            waits=guard,
        );
    }
    build.supply(2.5, float(wide) - 2.5, 0, "item_health");
    build.supply(float(long) - 3.0, 3.0, g, "item_spikes");
}

impl ButtonHall.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Button hall";
    self.source = E3M6;
    self.district = level_district(E3M6);
    self.long = dice.between(28, 32);
    self.wide = dice.between(22, 26);
    self.balcony = dice.between(7, 8);
    self.pit = dice.between(5, 7);
    self.tall = self.balcony + dice.between(18, 22);
    self.climb = dice.below(2);
    self.alcove_x = dice.between(5, 8);
    self.low = -self.pit - 2;
    self.high = self.tall + 1;
    b = self.balcony;
    self.enter = Port(face=2, along=float(dice.between(5, 9)), floor=0);
    self.leaves = [
        Port(face=0, along=float(self.wide // 2), floor=0),
        Port(face=0, along=float(self.wide - 3), floor=b),
        Port(face=1, along=float(self.long // 3), floor=b),
        Port(face=3, along=float(self.long // 3), floor=0),
    ];
    visitor.place(self);
}

impl ButtonHall.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    long = self.long;
    wide = self.wide;
    b = self.balcony;
    low = -self.pit;
    bal_y = wide - 6;
    hall = build.room(1, 1, 0, long - 1, wide - 1, self.tall, variant=dice.below(3));
    build.level(hall, b);
    build.level(hall, low);
    build.solid(1, bal_y, b - 1, long - 1, wide - 1, b);
    if self.climb == 0 {
        stair(build, 4, bal_y - 3, 0, 0, b, 3);
        keep_run(build, hall, b + 1, bal_y, b + 5, bal_y + 1, b);
    } else {
        lift(build, 4, bal_y - 3, 7, bal_y, 0, b);
        keep_run(build, hall, 3, bal_y, 8, bal_y + 1, b);
        keep_run(build, hall, 3, bal_y - 4, 8, bal_y, 0);
    }
    keep_run(build, hall, long - 10, bal_y, long - 7, bal_y + 1, b);
    px0 = long - 13;
    build.widen(hall, px0, 1, low, long - 1, 9, 0);
    stair(build, px0 + self.pit - 1, 6, low, 2, self.pit, 3);
    keep_run(build, hall, px0 - 1, 6, px0, 9, 0);
    cross_wall(build, 13, 1, wide - 1, 0, b - 1, wide - 12);
    count = build.tally(3, "The bars are open");
    build.push(float(long // 2) + 0.5, float(wide - 1), float(b) + 1.2, 3) +>:Fires:+> count;
    build.push(float(long - 1), 4.5, float(low) + 1.2, 2) +>:Fires:+> count;
    ax = self.alcove_x;
    build.solid(ax, bal_y - 6, 0, ax + 2, bal_y - 4, 6);
    build.push(float(ax) + 1.0, float(bal_y - 6), 1.2, 3) +>:Fires:+> count;
    build.touch(1.0, 1.0, 0.0, 4.0, float(wide - 1), 6.0, True, "Three buttons open the bars");
    build.doorway(hall, self.enter);
    for port in self.taken {
        if port.face == 0 {
            sealed_way(build, hall, long, wide, port, count, "These bars are opened elsewhere");
        } else {
            build.doorway(hall, port);
        }
    }
    count +>:Fires:+> build.summon(
        1,
        1,
        low - 2,
        E3M6_FOES.pick(dice, self.danger, True),
        float(long) - 4.5,
        float(wide // 2) + 0.5,
        0,
        180.0,
    );
    dropped = build.touch(float(px0), 1.0, float(low), float(long - 1), 9.0, float(low + 4));
    pit_guard = build.waiting();
    dropped +>:Fires:+> pit_guard;
    build.foe(
        float(long) - 3.5, 7.5, low, E3M6_FOES.pick(dice, self.danger, True), 180.0, waits=pit_guard
    );
    build.foe(float(px0) + 2.5, 2.5, low, E3M6_FOES.pick(dice, self.danger), 0.0, waits=pit_guard);
    rounds(build, "monster_ogre", 3.5, float(wide) - 3.5, float(long) - 3.5, float(wide) - 3.5, b);
    rounds(
        build,
        "monster_hell_knight",
        15.5,
        float(bal_y) - 3.5,
        float(long) - 4.5,
        float(bal_y) - 3.5,
        0,
    );
    rounds(build, E3M6_FOES.pick(dice, self.danger), 3.5, 3.5, 11.5, 3.5, 0);
    build.foe(float(long // 2) + 0.5, float(wide // 2) + 0.5, 6, "monster_wizard", 90.0);
    build.supply(3.5, float(wide) - 2.5, b, "item_rockets");
    build.supply(float(long) - 2.5, 2.5, low, "item_health");
}

impl TormentPillar.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Torment pillar (" + ("gold" if self.key == "key_gold" else "silver") + ")";
    self.source = E3M6;
    self.district = level_district(E3M6);
    self.long = dice.between(22, 24);
    self.hall_wide = dice.between(17, 19);
    self.wide = self.hall_wide + 4;
    self.deep = dice.between(11, 13);
    self.tall = dice.between(18, 21);
    self.drawn_in = dice.chance(0.5);
    self.low = -2 * self.deep - 4;
    self.high = self.tall + 1;
    self.enter = Port(face=2, along=float(self.hall_wide // 2), floor=0);
    self.leaves = [];
    visitor.place(self);
}

impl TormentPillar.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    side = self.hall_wide - 1;
    long = self.long;
    cy = side // 2;
    low = -self.deep;
    hall = build.room(1, 1, 0, long - 1, side, self.tall, variant=dice.below(3));
    build.level(hall, low);
    build.doorway(hall, self.enter);
    x0 = 6;
    x1 = long - 2;
    build.widen(hall, x0, 4, low, x1, side - 3, 0);
    cx = (x0 + x1) // 2 + 1;
    build.solid(cx - 2, cy - 2, low, cx + 1, cy + 2, 0);
    keep_run(build, hall, cx - 2, cy - 2, cx + 1, cy + 2, 0);
    lift(build, x0 + 1, 4, x0 + 4, 7, low, 0);
    keep_run(build, hall, x0, 3, x0 + 5, 4, 0);
    keep_run(build, hall, x0, 4, x0 + 5, 8, low);
    if self.drawn_in {
        shot = build.cue(
            [build.button(float(long - 1), float(cy) + 0.5, 6.0, 2, "", True)], "button"
        );
        shot +>:Fires:+> build.drawn(
            float(x0), float(cy - 1), float(cx - 2), float(cy + 2), 0, self.deep + 1
        );
        keep_run(build, hall, x0 - 1, cy - 1, x0, cy + 2, 0);
        build.touch(
            1.0, 1.0, 0.0, 4.0, float(side), 6.0, True, "Shoot the button to draw out the bridge"
        );
    } else {
        build.teleporter(3.5, float(cy) + 0.5, 0, float(cx) - 1.0, float(cy) - 1.0, 0, 0.0);
        build.teleporter(float(cx) - 0.5, float(cy) + 1.0, 0, 3.0, 3.0, 0, 180.0);
    }
    key_ambush(
        build,
        self.key,
        float(cx) - 0.5,
        float(cy) - 1.0,
        0,
        side,
        0,
        [2, long - 6],
        [E3M6_FOES.pick(dice, self.danger, True), E3M6_FOES.pick(dice, self.danger)],
    );
    dropped = build.touch(float(x0), 4.0, float(low), float(x1), float(side - 3), float(low + 4));
    below = build.waiting();
    dropped +>:Fires:+> below;
    build.foe(
        float(x1) - 2.5,
        float(cy) + 0.5,
        low,
        E3M6_FOES.pick(dice, self.danger, True),
        180.0,
        waits=below,
    );
    rounds(build, "monster_hell_knight", float(x0) + 6.5, 5.5, float(x1) - 1.5, 5.5, low);
    rounds(
        build,
        E3M6_FOES.pick(dice, self.danger),
        float(x1) - 1.5,
        float(side) - 4.5,
        float(x0) + 6.5,
        float(side) - 4.5,
        low,
    );
    rounds(
        build,
        "monster_ogre",
        float(x0) + 1.5,
        float(side) - 1.5,
        float(x1) - 1.5,
        float(side) - 1.5,
        0,
    );
    build.foe(float(cx) + 0.5, float(cy) + 0.5, 5, "monster_wizard", 180.0);
    build.supply(2.5, float(side) - 2.5, 0, "item_health");
}

impl TormentExit.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Torment exit" + (" (" + self.key[4:] + " door)" if self.key else "");
    self.source = E3M6;
    self.district = level_district(E3M6);
    self.long = dice.between(30, 33);
    self.wide = dice.between(16, 18);
    self.balcony = dice.between(7, 8);
    self.tall = self.balcony + dice.between(14, 18);
    self.shot = dice.chance(0.5);
    self.low = -9;
    self.high = self.tall + 1;
    self.enter = Port(face=2, along=float(self.wide // 2), floor=0);
    self.leaves = [];
    visitor.place(self);
}

impl TormentExit.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    long = self.long;
    wide = self.wide;
    middle = wide // 2;
    b = self.balcony;
    wall = 8;
    hall = build.room(1, 1, 0, wall, wide - 1, 10, variant=dice.below(3));
    chamber = build.room(wall + 1, 1, 0, long - 1, wide - 1, self.tall, variant=dice.below(3));
    build.level(chamber, b);
    build.doorway(hall, self.enter);
    build.widen(chamber, wall, middle - 2, 0, wall + 1, middle + 2, 8);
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
    bx0 = wall + 1 + b;
    build.solid(bx0, wide - 5, b - 1, long - 8, wide - 1, b);
    stair(build, wall + 1, wide - 5, 0, 0, b, 4);
    keep_run(build, chamber, bx0 - 2, wide - 5, bx0 + 1, wide - 1, b);
    keep_run(build, chamber, long - 12, wide - 5, long - 9, wide - 4, b);
    for x in range(wall + 3, long - 9, 4) {
        build.solid(x, 1, 0, x + 2, 3, 2);
    }
    gate_x = long - 7;
    build.solid(gate_x, 1, 0, gate_x + 1, wide - 1, self.tall);
    build.widen(chamber, gate_x, middle - 2, 0, gate_x + 1, middle + 2, 8);
    opener = build.sinking(
        float(gate_x), float(middle - 2), float(gate_x + 1), float(middle + 2), 8, 8
    );
    if self.shot {
        build.cue(
            [build.button(float(gate_x), float(middle) + 3.5, 9.0, 2, "", True)], "button"
        ) +>:Fires:+> opener;
    } else {
        build.push(float(gate_x), float(middle) + 3.5, 1.5, 2) +>:Fires:+> opener;
    }
    build.way_out(float(long) - 3.5, float(middle), 0);
    build.touch(
        float(gate_x - 2),
        float(middle - 2),
        0.0,
        float(gate_x),
        float(middle + 2),
        6.0,
        True,
        "This door is opened elsewhere.",
    );
    through = build.touch(
        float(wall + 1), float(middle - 2), 0.0, float(wall + 3), float(middle + 2), 6.0
    );
    guard = build.waiting();
    through +>:Fires:+> guard;
    through +>:Fires:+> build.summon(
        1, 1, -9, E3M6_FOES.pick(dice, self.danger, True), 4.5, float(middle) + 0.5, 0, 0.0
    );
    for index in range(dice.between(2, 3)) {
        build.foe(
            float(bx0 + 1 + index * 3) + 0.5,
            float(wide) - 2.5,
            b,
            "monster_ogre" if index > 0 else E3M6_FOES.pick(dice, self.danger, True),
            270.0,
            waits=guard,
        );
    }
    rounds(
        build,
        E3M6_FOES.pick(dice, self.danger),
        float(wall) + 3.5,
        float(middle) - 3.5,
        float(gate_x) - 2.5,
        float(middle) - 3.5,
        0,
    );
    rounds(build, "monster_ogre", 3.5, 2.5, 3.5, float(wide) - 3.5, 0);
    build.supply(2.5, 2.5, 0, "item_health");
    build.supply(float(long) - 9.5, float(wide) - 2.5, b, "item_rockets");
}

impl make_e3m6(name: str, key: str) -> Prefab {
    if name == "yard" {
        return TormentYard();
    }
    if name == "bridge" {
        return TormentBridge();
    }
    if name == "trains" {
        return TrainPit();
    }
    if name == "spikes" {
        return SpikeCage();
    }
    if name == "buttons" {
        return ButtonHall();
    }
    if name == "pillar" {
        return TormentPillar(key=key or "key_gold");
    }
    return TormentExit(key=key);
}
