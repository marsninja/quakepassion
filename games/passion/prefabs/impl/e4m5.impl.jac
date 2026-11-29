impl burst_block(build: Raising, x0: int, y0: int, face: int, cue: Cue, loose: Cue, kind: str) {
    build.solid(x0, y0, 0, x0 + 5, y0 + 5, 8);
    build.room(x0 + 1, y0 + 1, 0, x0 + 4, y0 + 5 if face == 1 else y0 + 4, 7);
    if face == 3 {
        build.room(x0 + 1, y0, 0, x0 + 4, y0 + 1, 6);
    }
    door_y = y0 + 4 if face == 1 else y0;
    cue +>:Fires:+> bursting(
        build, float(x0 + 1), float(door_y), 0.0, float(x0 + 4), float(door_y + 1), 6.0
    );
    build.foe(float(x0) + 2.5, float(y0) + 2.5, 0, kind, 90.0 if face == 1 else 270.0, waits=loose);
}

impl AtriumCourt.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Atrium court";
    self.source = E4M5;
    self.district = level_district(E4M5);
    self.long = dice.between(28, 30);
    self.wide = dice.between(26, 28);
    self.tall = dice.between(18, 22);
    self.fountain = dice.chance(0.8);
    self.low = -6;
    self.high = self.tall + 1;
    middle = float(self.wide // 2);
    self.enter = Port(face=2, along=middle, floor=0);
    self.leaves = [
        Port(face=0, along=middle, floor=0),
        Port(face=1, along=float(self.long // 2), floor=0),
        Port(face=3, along=float(self.long // 2), floor=0),
    ];
    visitor.place(self);
}

impl AtriumCourt.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    long = self.long;
    wide = self.wide;
    cx = long // 2;
    cy = wide // 2;
    court = build.room(1, 1, 0, long - 1, wide - 1, self.tall, variant=dice.below(3), sky=True);
    if self.fountain {
        build.pool(cx - 5, cy - 5, -5, cx + 5, cy + 5, 0, 2, False, True, True);
        build.solid(cx - 1, cy, -5, cx, cy + 1, 5);
    } else {
        build.widen(court, cx - 3, cy - 3, -1, cx + 3, cy + 3, 0);
        build.solid(cx - 1, cy - 1, -1, cx + 1, cy + 1, 7);
    }
    for x in range(cx - 7, cx + 8, 2) {
        for y in [cy - 7, cy + 7] {
            if abs(x - cx) > 2 {
                build.solid(x, y, 0, x + 1, y + 1, 12);
            }
        }
    }
    for y in range(cy - 5, cy + 6, 2) {
        for x in [cx - 7, cx + 7] {
            if abs(y - cy) > 2 {
                build.solid(x, y, 0, x + 1, y + 1, 12);
            }
        }
    }
    near = build.touch(float(cx - 6), float(cy - 6), 0.0, float(cx + 6), float(cy + 6), 6.0);
    burst = relayed(build, near, 0.5);
    loose = build.waiting();
    burst +>:Fires:+> loose;
    burst_block(build, long - 7, 2, 1, burst, loose, "monster_hell_knight");
    burst_block(
        build, long - 7, wide - 7, 3, burst, loose, E4M5_FOES.pick(dice, self.danger, True)
    );
    shot = build.cue([build.button(float(long - 1), float(cy) + 0.5, 9.0, 2, "", True)], "button");
    build.touch(
        1.0, 1.0, 0.0, 4.0, float(wide - 1), 6.0, True, "Shoot the target over the far gate"
    );
    build.doorway(court, self.enter);
    for port in self.taken {
        sealed_way(
            build,
            court,
            long,
            wide,
            port,
            relayed(build, shot, 0.5),
            "This door is opened elsewhere.",
        );
    }
    build.start(2.5, float(cy) + 0.5, 0, 0.0);
    build.supply(2.5, float(cy) - 1.5, 0, "item_shells");
    rounds(
        build,
        "monster_zombie",
        float(cx - 9) + 0.5,
        float(cy - 9) + 0.5,
        float(cx + 4) + 0.5,
        float(cy - 9) + 0.5,
        0,
    );
    rounds(
        build,
        E4M5_FOES.pick(dice, self.danger),
        float(cx + 4) + 0.5,
        float(cy + 9) + 0.5,
        float(cx - 9) + 0.5,
        float(cy + 9) + 0.5,
        0,
    );
    for index in range(dice.between(1, 2)) {
        build.foe(
            float(cx) + 5.5,
            float(cy) + 5.5 - float(index) * 11.0,
            0,
            E4M5_FOES.pick(dice, self.danger),
            180.0,
            waits=loose,
        );
    }
    build.supply(float(long) - 2.5, float(cy) + 0.5, 0, "item_health");
}

impl AtriumStairs.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Atrium stairs";
    self.source = E4M5;
    self.district = level_district(E4M5);
    self.long = dice.between(20, 22);
    self.wide = dice.between(14, 16);
    self.flight = dice.between(4, 5);
    self.tall = 2 * self.flight + 10;
    self.climb = dice.below(2);
    self.low = -1;
    self.high = self.tall + 1;
    middle = self.wide // 2;
    self.enter = Port(face=2, along=float(middle // 2) + 1.0, floor=0);
    self.leaves = [
        Port(face=1, along=4.0, floor=2 * self.flight),
        Port(face=0, along=float(self.wide // 2), floor=self.flight),
    ];
    visitor.place(self);
}

impl AtriumStairs.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    long = self.long;
    wide = self.wide;
    middle = wide // 2;
    top = 2 * self.flight;
    hall = build.room(1, 1, 0, long - 1, wide - 1, self.tall, variant=dice.below(3));
    build.level(hall, self.flight);
    build.level(hall, top);
    lx = 8 + self.flight;
    build.solid(lx, 1, 0, long - 1, wide - 1, self.flight);
    if self.climb == 0 {
        stair(build, lx - self.flight, 1, 0, 0, self.flight, middle - 1);
    } else {
        lift(build, lx - 3, 1, lx, 4, 0, self.flight);
        keep_run(build, hall, lx - 4, 1, lx, 5, 0);
    }
    build.solid(1, middle, 0, lx - self.flight, wide - 1, top);
    stair(build, lx - 1, middle, self.flight, 2, self.flight, wide - 1 - middle);
    keep_run(build, hall, lx, 1, lx + 1, middle, self.flight);
    build.room(3, middle + 1, 0, 6, middle + 4, 4);
    build.secret_door(3.0, float(middle), 0.0, 6.0, float(middle + 1), 4.0, 1);
    build.secret(3.0, float(middle + 1), 0.0, 6.0, float(middle + 4), 3.0);
    build.supply(
        4.5,
        float(middle) + 2.5,
        0,
        "item_artifact_super_damage" if dice.chance(0.3) else "item_armor1",
    );
    top_press = build.push(1.0, float(wide) - 2.5, float(top) + 1.2, 0);
    build.doorway(hall, self.enter);
    for port in self.taken {
        if port.floor == self.flight {
            sealed_way(
                build,
                hall,
                long,
                wide,
                port,
                relayed(build, top_press, 0.5),
                "This door is opened elsewhere.",
            );
        } else {
            build.doorway(hall, port);
        }
    }
    landed = build.touch(
        float(lx), 1.0, float(self.flight), float(lx + 3), float(middle), float(self.flight + 6)
    );
    guard = build.waiting();
    landed +>:Fires:+> guard;
    for index in range(dice.between(2, 3)) {
        build.foe(
            float(long) - 3.5,
            3.5 + float(index) * 3.0,
            self.flight,
            E4M5_FOES.pick(dice, self.danger, index == 0),
            180.0,
            waits=guard,
        );
    }
    rounds(
        build,
        E4M5_FOES.pick(dice, self.danger),
        3.5,
        float(wide) - 3.0,
        float(lx - self.flight) - 2.5,
        float(wide) - 3.0,
        top,
    );
    build.supply(3.5, float(middle) + 2.0, top, "item_health");
    build.supply(2.5, 2.5, 0, "item_spikes");
}

impl AtriumHall.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Atrium hall";
    self.source = E4M5;
    self.district = level_district(E4M5);
    self.long = dice.between(34, 36);
    self.wide = dice.between(24, 26);
    self.gallery = dice.between(9, 10);
    self.tall = self.gallery + 12;
    self.low = -7;
    self.high = self.tall + 1;
    middle = float(self.wide // 2);
    self.enter = Port(face=2, along=middle, floor=0);
    self.leaves = [
        Port(face=1, along=float(self.long // 2), floor=self.gallery),
        Port(face=0, along=middle, floor=0),
        Port(face=3, along=float(self.long // 2), floor=self.gallery),
        Port(face=1, along=4.0, floor=0),
    ];
    visitor.place(self);
}

impl AtriumHall.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    long = self.long;
    wide = self.wide;
    g = self.gallery;
    middle = wide // 2;
    hall = build.room(1, 1, 0, long - 1, wide - 1, self.tall, variant=dice.below(4));
    build.level(hall, g);
    under = g - 1;
    tx1 = long - 7 - g;
    build.solid(1, 1, under, long - 1, 4, g);
    build.solid(1, wide - 4, under, long - 1, wide - 1, g);
    build.solid(1, 4, under, 4, wide - 4, g);
    build.solid(long - 4, 4, under, long - 1, wide - 4, g);
    stair(build, long - 4 - g, middle - 3, 0, 0, g, 6);
    keep_run(build, hall, long - 4, middle - 3, long - 3, middle + 3, g);
    keep_run(build, hall, 8, 3, 12, 4, g);
    clear = [
        [0, middle - 3, 7, middle + 3],
        [long - 6 - g, middle - 4, long, middle + 4],
        [2, wide - 6, 9, wide],
        [6, 5, 12, 10],
        [8, 6, tx1 + 1, wide - 6],
    ];
    pillars(build, 6, 6, long - 5, wide - 5, 0, under, 5, clear);
    build.pool(9, 7, -6, tx1, wide - 7, 0, 2, False, True, True);
    if dice.chance(0.6) {
        build.teleporter(6.5, 7.5, 0, float(long) - 2.5, float(wide) - 2.5, g, 180.0);
        build.teleporter(2.5, float(wide) - 2.5, g, 6.5, float(middle) + 0.5, 0, 0.0);
    } else {
        lift(build, 4, 4, 7, 7, 0, g);
        keep_run(build, hall, 4, 3, 7, 4, g);
        keep_run(build, hall, 3, 4, 8, 8, 0);
    }
    shot = build.cue(
        [build.button(float(long - 1), float(middle) + 0.5, float(g) + 3.0, 2, "", True)], "button"
    );
    build.doorway(hall, self.enter);
    for port in self.taken {
        if port.floor == 0 {
            sealed_way(
                build,
                hall,
                long,
                wide,
                port,
                relayed(build, shot, 0.5),
                "This door is opened elsewhere.",
            );
        } else {
            build.doorway(hall, port);
        }
    }
    come = build.touch(1.0, float(middle - 3), 0.0, 5.0, float(middle + 3), 6.0);
    dead = build.waiting();
    come +>:Fires:+> dead;
    for index in range(dice.between(3, 4)) {
        build.foe(
            float(8 + index * 4) + 0.5,
            float(middle) + (6.5 if index % 2 == 0 else -6.5),
            0,
            E4M5_FOES.pick(dice, self.danger),
            0.0,
            waits=dead,
        );
    }
    rounds(build, "monster_hell_knight", 6.5, 2.5, float(long) - 3.5, 2.5, g);
    rounds(
        build,
        E4M5_FOES.pick(dice, self.danger),
        float(long) - 3.5,
        float(wide) - 2.5,
        6.5,
        float(wide) - 2.5,
        g,
    );
    build.supply(2.5, 2.5, g, "item_health");
    build.supply(float(long) - 6.5, 5.5, 0, "item_rockets");
}

impl AtriumPit.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Atrium pit";
    self.source = E4M5;
    self.district = level_district(E4M5);
    self.long = dice.between(28, 32);
    self.wide = dice.between(24, 26);
    self.deep = dice.between(10, 14);
    self.tall = dice.between(8, 10);
    self.stair_down = dice.chance(0.4);
    self.low = -self.deep - 7;
    self.high = self.tall + 1;
    middle = float(self.wide // 2);
    self.enter = Port(face=2, along=middle, floor=0);
    self.leaves = [
        Port(face=0, along=middle, floor=-self.deep),
        Port(face=1, along=float(self.long - 6), floor=-self.deep),
        Port(face=3, along=float(self.long - 6), floor=-self.deep),
        Port(face=1, along=4.0, floor=0),
    ];
    visitor.place(self);
}

impl AtriumPit.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    long = self.long;
    wide = self.wide;
    middle = wide // 2;
    low = -self.deep;
    pit = build.room(1, 1, low, long - 1, wide - 1, self.tall, variant=dice.below(3));
    build.level(pit, 0);
    build.level(pit, low);
    build.solid(1, 1, low, 7, wide - 1, 0);
    build.solid(7, 1, -1, long - 8, 4, 0);
    build.solid(7, wide - 4, -1, long - 8, wide - 1, 0);
    keep_run(build, pit, 7, 4, long - 8, 5, 0);
    keep_run(build, pit, 7, wide - 5, long - 8, wide - 4, 0);
    if self.stair_down {
        stair(build, 7 + self.deep - 1, middle - 1, low, 2, self.deep, 3);
        mark = [7, middle - 1, 7 + self.deep, middle + 2];
    } else {
        lift(build, 7, middle - 1, 10, middle + 2, low, 0);
        keep_run(build, pit, 6, middle - 1, 7, middle + 2, 0);
        mark = [7, middle - 1, 10, middle + 2];
    }
    build.pool(10, 5, low - 6, long - 8, middle - 2, low, 2, False, False);
    build.pool(10, middle + 3, low - 6, long - 8, wide - 5, low, 2, False, False);
    stair(build, long - 14, 5, low - 6, 0, 6, 2);
    stair(build, long - 14, wide - 7, low - 6, 0, 6, 2);
    build.foe(float(long) - 10.5, float(middle) - 4.5, low - 5, "monster_fish", 0.0);
    build.teleporter(float(long) - 4.5, float(middle) + 0.5, low, 3.5, float(middle) + 0.5, 0, 0.0);
    floor_press = build.push(float(long) - 8.5, float(wide - 1), float(low) + 1.2, 3);
    build.doorway(pit, self.enter);
    for port in self.taken {
        if port.floor == low {
            sealed_way(
                build,
                pit,
                long,
                wide,
                port,
                relayed(build, floor_press, 0.5),
                "This door is opened elsewhere.",
            );
        } else {
            build.doorway(pit, port);
        }
    }
    build.room(3, 2, low, 6, 5, low + 4);
    build.secret_door(6.0, 2.0, float(low), 7.0, 5.0, float(low + 4), 2);
    build.secret(3.0, 2.0, float(low), 6.0, 5.0, float(low + 3));
    build.supply(
        4.5, 3.5, low, "item_artifact_super_damage" if dice.chance(0.4) else "item_armor2"
    );
    down = build.touch(
        float(mark[0]), float(mark[1]), float(low), float(mark[2]), float(mark[3]), float(low + 6)
    );
    below = build.waiting();
    down +>:Fires:+> below;
    for index in range(dice.between(2, 3)) {
        build.foe(
            float(16 + index * 3) + 0.5,
            3.0 if index % 2 == 0 else float(wide) - 3.0,
            low,
            "monster_demon1"
                if index == 0 and self.danger > 0.3
                else E4M5_FOES.pick(dice, self.danger),
            180.0,
            waits=below,
        );
    }
    rounds(
        build, "monster_tarbaby", float(long) - 5.5, 6.5, float(long) - 5.5, float(wide) - 6.5, low
    );
    rounds(build, "monster_zombie", 9.5, 2.5, float(long) - 9.5, 2.5, 0);
    build.supply(float(long) - 2.5, 2.5, low, "item_health");
    build.supply(3.5, 2.5, 0, "item_rockets");
}

impl LavaIsle.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Lava isle (" + ("gold" if self.key == "key_gold" else "silver") + ")";
    self.source = E4M5;
    self.district = level_district(E4M5);
    self.long = dice.between(18, 20);
    self.hall_wide = dice.between(16, 18);
    self.wide = self.hall_wide + 4;
    self.tall = dice.between(13, 15);
    self.drawbridge = dice.chance(0.6);
    self.low = -8;
    self.high = self.tall + 1;
    self.enter = Port(face=2, along=float(self.hall_wide // 2), floor=0);
    self.leaves = [];
    visitor.place(self);
}

impl LavaIsle.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    long = self.long;
    side = self.hall_wide - 1;
    hall = build.room(1, 1, 0, long - 1, side, self.tall, variant=dice.below(3));
    build.doorway(hall, self.enter);
    x0 = 6;
    x1 = long - 3;
    build.pool(x0, 3, -3, x1, side - 2, 0, 4, False, False);
    cx = (x0 + x1) // 2;
    cy = side // 2;
    build.solid(cx - 1, cy - 1, -3, cx + 2, cy + 2, 0);
    if self.drawbridge {
        shot = build.cue([build.button(1.0, float(cy - 4) + 0.5, 2.0, 0, "", True)], "button");
        shot +>:Fires:+> build.drawn(float(x0), float(cy - 1), float(cx - 1), float(cy + 2), 0, 4);
        keep_run(build, hall, x0 - 1, cy - 1, x0, cy + 2, 0);
        build.touch(
            1.0, 1.0, 0.0, 4.0, float(side), 6.0, True, "Shoot the button to let the bridge down"
        );
    } else {
        build.teleporter(3.5, float(cy) + 0.5, 0, float(cx) + 0.5, float(cy) - 0.5, 0, 0.0);
        build.teleporter(float(cx) + 0.5, float(cy) + 1.0, 0, 3.0, 3.0, 0, 180.0);
    }
    key_ambush(
        build,
        self.key,
        float(cx) + 0.5,
        float(cy) + 0.5,
        0,
        side,
        0,
        [2, long - 6],
        [E4M5_FOES.pick(dice, self.danger, True), E4M5_FOES.pick(dice, self.danger)],
    );
    rounds(
        build,
        E4M5_FOES.pick(dice, self.danger),
        float(long) - 2.5,
        2.0,
        float(long) - 2.5,
        float(side) - 2.0,
        0,
    );
    build.foe(3.0, 2.5, 0, "monster_zombie", 0.0);
    build.supply(2.5, float(side) - 2.5, 0, "item_health");
}

impl AtriumExit.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Atrium exit" + (" (" + self.key[4:] + " door)" if self.key else "");
    self.source = E4M5;
    self.district = level_district(E4M5);
    self.long = dice.between(26, 28);
    self.wide = dice.between(21, 23);
    self.tall = dice.between(15, 17);
    self.low = -3;
    self.high = self.tall + 1;
    self.enter = Port(face=2, along=float((self.wide - 5) // 2), floor=0);
    self.leaves = [];
    visitor.place(self);
}

impl AtriumExit.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    long = self.long;
    side = self.wide - 5;
    middle = side // 2;
    wall = 8;
    hall = build.room(1, 1, 0, wall, side, 10, variant=dice.below(3));
    court = build.room(wall + 1, 1, 0, long - 1, side, self.tall, variant=dice.below(3), sky=True);
    build.level(court, -2);
    build.doorway(hall, self.enter);
    build.widen(court, wall, middle - 2, 0, wall + 1, middle + 2, 8);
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
    bx = long - 9;
    build.widen(court, bx, middle - 4, -2, long - 3, middle + 4, 0);
    stair(build, bx + 1, middle - 4, -2, 2, 2, 8);
    build.way_out(float(long) - 5.5, float(middle), -2);
    build.touch(
        float(bx + 2),
        float(middle - 3),
        -2.0,
        float(long - 3),
        float(middle + 3),
        4.0,
        False,
        "Are you sure you want to exit",
    );
    rim = build.touch(float(bx - 3), 1.0, 0.0, float(bx), float(side), 6.0);
    burst = relayed(build, rim, 0.5);
    loose = build.waiting();
    burst +>:Fires:+> loose;
    for at in [wall + 2, bx - 3] {
        build.room(at, side + 1, 0, at + 3, side + 4, 7);
        build.widen(court, at, side, 0, at + 3, side + 1, 6);
        burst +>:Fires:+> bursting(
            build, float(at), float(side), 0.0, float(at + 3), float(side + 1), 6.0
        );
        build.foe(
            float(at) + 1.5,
            float(side) + 2.5,
            0,
            E4M5_FOES.pick(dice, self.danger, at == wall + 2),
            270.0,
            waits=loose,
        );
    }
    hall_in = build.touch(1.0, float(middle - 2), 0.0, 3.0, float(middle + 2), 6.0);
    hall_guard = build.waiting();
    hall_in +>:Fires:+> hall_guard;
    for index in range(dice.between(2, 3)) {
        build.foe(
            float(wall) - 3.5,
            2.5 + float(index) * 4.0,
            0,
            E4M5_FOES.pick(dice, self.danger, index == 0),
            180.0,
            waits=hall_guard,
        );
    }
    if dice.chance(0.7) {
        build.room(2, side + 1, 0, 5, side + 4, 4);
        build.secret_door(2.0, float(side), 0.0, 5.0, float(side + 1), 4.0, 1);
        build.secret(2.0, float(side + 1), 0.0, 5.0, float(side + 4), 3.0);
        build.supply(3.5, float(side) + 2.5, 0, "item_artifact_super_damage");
    }
    rounds(build, "monster_zombie", float(wall) + 2.5, 2.5, float(bx) - 2.5, 2.5, 0);
    build.supply(2.5, 2.5, 0, "item_health");
}

impl make_e4m5(name: str, key: str) -> Prefab {
    if name == "court" {
        return AtriumCourt();
    }
    if name == "stairs" {
        return AtriumStairs();
    }
    if name == "hall" {
        return AtriumHall();
    }
    if name == "pit" {
        return AtriumPit();
    }
    if name == "isle" {
        return LavaIsle(key=key or "key_gold");
    }
    return AtriumExit(key=key);
}
