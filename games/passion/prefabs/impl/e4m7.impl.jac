impl counted_foe(
    build: Raising,
    x: float,
    y: float,
    z: int,
    kind: str,
    angle: float,
    slain: Cue,
    waits: Cue | None = None,
) {
    if waits is None {
        build.foe(x, y, z, kind, angle, waits=slain);
        return;
    }
    build.foe(x, y, z, kind, angle, waits=waits);
    slain.items.append(waits.items[-1]);
}

impl AzureLagoon.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Azure lagoon";
    self.source = E4M7;
    self.district = level_district(E4M7);
    self.deep = dice.between(7, 8);
    self.gh = dice.between(7, 8);
    self.by_lift = dice.chance(0.5);
    self.x0 = 6 if self.by_lift else self.gh + 3;
    self.crossing = dice.below(2);
    self.secret_here = dice.chance(0.7);
    self.long = self.x0 + dice.between(20, 23);
    self.wide = dice.between(20, 24);
    self.tall = self.gh + dice.between(9, 11);
    self.low = -self.deep - 1;
    self.high = self.tall + 1;
    middle = float(self.wide // 2);
    self.enter = Port(face=2, along=middle, floor=0);
    self.leaves = [
        Port(face=0, along=middle, floor=0),
        Port(face=1, along=float(self.long - 6), floor=self.gh),
        Port(face=3, along=float(self.long // 2 + 2), floor=0),
        Port(face=0, along=float(self.wide - 4), floor=self.gh),
    ];
    visitor.place(self);
}

impl AzureLagoon.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    middle = self.wide // 2;
    hall = build.room(1, 1, 0, self.long - 1, self.wide - 1, self.tall, variant=dice.below(3));
    build.level(hall, self.gh);
    x0 = self.x0;
    x1 = self.long - 6;
    build.pool(x0, 4, -self.deep, x1, self.wide - 4, 0, 2, False, True, True);
    gy = self.wide - 7;
    bx = (x0 + x1) // 2 - 1;
    build.solid(x0 - 1, gy, self.gh - 1, self.long - 1, self.wide - 1, self.gh);
    for x in range(x0 + 4, x1 - 2, 5) {
        if self.crossing == 0 or x < bx - 1 or x > bx + 3 {
            build.solid(x, gy, -self.deep, x + 1, gy + 1, self.gh - 1);
        }
    }
    if self.by_lift {
        build.put_box(
            {"classname": "func_plat", "height": str(self.gh * 16), "speed": "150"},
            float(x0 - 4),
            float(self.wide - 4),
            float(self.gh) - 0.5,
            float(x0 - 1),
            float(self.wide - 1),
            float(self.gh),
            kit_of(build.district).step,
        );
        for y in range(self.wide - 5, self.wide - 1) {
            build.keep(hall, x0 - 5, y, 0);
        }
    } else {
        stair(build, x0 - 1 - self.gh, self.wide - 4, 0, 0, self.gh, 3);
    }
    for y in range(self.wide - 4, self.wide - 1) {
        build.keep(hall, x0 - 1, y, self.gh);
    }
    if self.crossing == 0 {
        for rock in [[x0 + 5, middle - 2], [x1 - 7, middle]] {
            build.solid(rock[0], rock[1], -self.deep, rock[0] + 2, rock[1] + 2, 1);
        }
    } else {
        build.solid(bx, 4, -1, bx + 3, self.wide - 4, 0);
        for dx in range(3) {
            build.keep(hall, bx + dx, 3, 0);
            build.keep(hall, bx + dx, self.wide - 4, 0);
        }
    }
    build.doorway(hall, self.enter);
    for port in self.taken {
        build.doorway(hall, port);
    }
    if self.secret_here {
        build.solid(1, 1, 0, 5, 5, 8);
        build.room(1, 1, 0, 4, 3, 5);
        press = build.push(float(x1), float(middle) + 0.5, float(2 - self.deep), 2);
        press.items[0]["message"] = "A secret lurks in the hall";
        press +>:Fires:+> fired_secret_door(build, 1.0, 3.0, 0.0, 4.0, 5.0, 5.0, 3);
        build.secret(1.0, 1.0, 0.0, 4.0, 3.0, 3.0);
        build.supply(2.5, 2.0, 0, "item_artifact_super_damage");
    }
    build.start(2.5, float(middle) + 0.5, 0, 0.0);
    build.supply(2.5, float(middle) - 1.5, 0, "item_shells");
    build.touch(1.0, float(middle - 2), 0.0, 4.0, float(middle + 2), 6.0, True, "Azure Agony");
    climb = build.touch(
        float(x0 - 5), float(self.wide - 5), 0.0, float(x0), float(self.wide - 1), 6.0
    );
    under = build.waiting();
    climb +>:Fires:+> under;
    for index in range(dice.between(2, 3)) {
        build.foe(
            float(x0 + 4 + index * 4) + 0.5,
            float(self.wide) - 2.5,
            0,
            E4M7_FOES.pick(dice, self.danger),
            270.0,
            waits=under,
        );
    }
    for index in range(dice.between(1, 2)) {
        build.foe(
            float(x1) + 2.5, 3.5 + float(index) * 5.0, 0, E4M7_FOES.pick(dice, self.danger), 180.0
        );
    }
    build.foe(
        float(x0) + 1.5,
        2.5,
        0,
        "monster_hell_knight" if self.danger > 0.3 else "monster_zombie",
        0.0,
        patrol=[[float(x0) + 1.5, 2.5], [float(x1) - 1.5, 2.5]],
    );
    build.foe(
        float(self.long) - 3.5,
        float(self.wide) - 3.5,
        self.gh,
        E4M7_FOES.pick(dice, self.danger, True),
        180.0,
    );
    for index in range(dice.between(1, 2)) {
        build.foe(
            float(x0 + 3 + index * 6) + 0.5, float(middle) + 3.5, 1 - self.deep, "monster_fish", 0.0
        );
    }
    build.supply(float(self.long) - 2.5, 2.5, 0, "item_health");
    build.supply(float(x1) - 2.5, float(self.wide) - 2.5, self.gh, "item_rockets");
}

impl DrownedPassage.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Drowned passage";
    self.source = E4M7;
    self.district = level_district(E4M7);
    self.near = dice.between(10, 12);
    self.mid = dice.between(9, 12);
    self.far = dice.between(10, 12);
    self.slain_door = dice.chance(0.6);
    self.shot_second = dice.chance(0.6);
    self.breath = dice.chance(0.5);
    self.long = 1 + self.near + 1 + self.mid + 1 + self.far + 1;
    self.wide = dice.between(16, 18);
    self.tall = dice.between(11, 13);
    self.low = -13;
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

impl DrownedPassage.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    middle = self.wide // 2;
    wa = 1 + self.near;
    wb = wa + 1 + self.mid;
    first = build.room(1, 1, 0, wa, self.wide - 1, self.tall, variant=dice.below(3));
    hall = build.room(wa + 1, 1, 0, wb, self.wide - 1, self.tall, variant=dice.below(3));
    last = build.room(wb + 1, 1, 0, self.long - 1, self.wide - 1, self.tall, variant=dice.below(3));
    build.widen(first, wa, middle - 2, 0, wa + 1, middle + 2, 8);
    build.widen(hall, wb, middle - 2, 0, wb + 1, middle + 2, 8);
    build.doorway(first, self.enter);
    for port in self.taken {
        build.doorway(last, port);
    }
    door_a = build.opened(float(wa), float(middle - 2), 0.0, float(wa + 1), float(middle + 2), 8.0);
    if self.slain_door {
        count = build.tally(2, "The door is open");
        slain = build.cue([], "slain");
        slain +>:Fires:+> count;
        count +>:Fires:+> door_a;
        for index in range(2) {
            counted_foe(
                build,
                float(wa) - 3.5,
                float(middle) + (3.5 if index == 0 else -2.5),
                0,
                E4M7_FOES.pick(dice, self.danger, True),
                180.0,
                slain,
            );
        }
        build.touch(
            1.0,
            float(middle - 2),
            0.0,
            4.0,
            float(middle + 2),
            6.0,
            True,
            "Its guards hold the door",
        );
    } else {
        shot = build.push(float(wa), float(middle) + 0.5, 9.0, 2, True);
        shot +>:Fires:+> door_a;
        build.foe(
            float(wa) - 3.5, float(middle) + 3.5, 0, E4M7_FOES.pick(dice, self.danger, True), 180.0
        );
    }
    if self.shot_second {
        door_b = build.opened(
            float(wb), float(middle - 2), 0.0, float(wb + 1), float(middle + 2), 8.0
        );
        build.push(float(wb), float(middle) + 0.5, 9.0, 2, True) +>:Fires:+> door_b;
    } else {
        build.rising_door(
            float(wb), float(middle - 2), 0.0, float(wb + 1), float(middle + 2), 8.0, {"wait": "-1"}
        );
    }
    s1 = 1 + self.near // 2 - 2;
    s2 = wb + 1 + self.far // 2 - 2;
    for sx in [s1, s2] {
        build.room(sx, 1, -12, sx + 4, 5, 0);
        flood(build, sx, 1, -12, sx + 4, 5, -1);
        for x in range(sx - 1, sx + 5) {
            build.keep(first if sx == s1 else last, x, 5, 0);
        }
        for y in range(1, 6) {
            build.keep(first if sx == s1 else last, sx - 1, y, 0);
            build.keep(first if sx == s1 else last, sx + 4, y, 0);
        }
    }
    tunnel_y1 = middle - 3;
    build.room(s1, 1, -12, s2 + 4, tunnel_y1, -7);
    flood(build, s1, 1, -12, s2 + 4, tunnel_y1, -7);
    hx = (wa + wb) // 2;
    build.secret(float(hx - 1), 1.0, -12.0, float(hx + 2), float(tunnel_y1), -8.0);
    build.supply(float(hx) + 0.5, 2.5, -12, "item_armor2" if dice.chance(0.4) else "item_health");
    if self.breath {
        wx = wa + 1 + self.mid // 2 - 1;
        build.room(wx, 1, -7, wx + 3, 4, 0);
        flood(build, wx, 1, -7, wx + 3, 4, -1);
        for x in range(wx - 1, wx + 4) {
            build.keep(hall, x, 4, 0);
        }
        for y in range(1, 5) {
            build.keep(hall, wx - 1, y, 0);
            build.keep(hall, wx + 3, y, 0);
        }
    }
    for index in range(dice.between(1, 2)) {
        build.foe(float(wa + 2 + index * 4) + 0.5, 3.0, -11, "monster_fish", 0.0);
    }
    into = build.touch(
        float(wa + 1), float(middle - 3), 0.0, float(wa + 3), float(middle + 3), 6.0
    );
    stirred = build.waiting();
    into +>:Fires:+> stirred;
    for index in range(dice.between(2, 3)) {
        build.foe(
            float(wb) - 2.5 - float(index) * 2.0,
            float(self.wide) - 3.5,
            0,
            E4M7_FOES.pick(dice, self.danger),
            180.0,
            waits=stirred,
        );
    }
    build.foe(
        float(self.long) - 3.5,
        float(middle) + 4.5,
        0,
        E4M7_FOES.pick(dice, self.danger, True),
        180.0,
    );
    build.foe(
        float(wb) + 2.5,
        float(self.wide) - 2.5,
        0,
        "monster_hell_knight" if self.danger > 0.3 else "monster_demon1",
        0.0,
        patrol=[
            [float(wb) + 2.5, float(self.wide) - 2.5],
            [float(self.long) - 2.5, float(self.wide) - 2.5],
        ],
    );
    build.supply(2.5, float(self.wide) - 2.5, 0, "item_health");
    build.supply(
        float(s2) + 2.0,
        3.0,
        -12,
        "item_artifact_super_damage" if dice.chance(0.3) else "item_rockets",
    );
    build.supply(float(self.long) - 2.5, 2.5, 0, "item_spikes");
}

impl AzureCistern.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Azure cistern";
    self.source = E4M7;
    self.district = level_district(E4M7);
    self.long = dice.between(26, 30);
    self.wide = dice.between(24, 26);
    self.deep = dice.between(7, 8);
    self.gallery = dice.between(8, 9);
    self.bridge_here = dice.chance(0.6);
    self.by_lift = dice.chance(0.5);
    self.tall = self.gallery + 11;
    self.low = -self.deep - 1;
    self.high = self.tall + 1;
    middle = float(self.wide // 2);
    self.enter = Port(face=2, along=4.0, floor=0);
    self.leaves = [
        Port(face=1, along=float(self.long // 2), floor=self.gallery),
        Port(face=0, along=middle, floor=0),
        Port(face=3, along=float(self.long // 2), floor=self.gallery if self.bridge_here else 0),
        Port(face=0, along=float(self.wide - 3), floor=self.gallery),
    ];
    visitor.place(self);
}

impl AzureCistern.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    middle = self.wide // 2;
    g = self.gallery;
    cistern = build.room(1, 1, 0, self.long - 1, self.wide - 1, self.tall, variant=dice.below(3));
    build.level(cistern, g);
    build.pool(6, 6, -self.deep, self.long - 6, self.wide - 6, 0, 2, False, True, True);
    stair(build, self.long - 6 - self.deep, 6, -self.deep, 0, self.deep, 2);
    build.solid(1, self.wide - 6, g - 1, self.long - 1, self.wide - 1, g);
    build.solid(self.long - 6, 1, g - 1, self.long - 1, self.wide - 6, g);
    step = kit_of(build.district).step;
    if self.by_lift {
        build.put_box(
            {"classname": "func_plat", "height": str(g * 16), "speed": "200"},
            2.0,
            float(self.wide - 9),
            float(g) - 0.5,
            5.0,
            float(self.wide - 6),
            float(g),
            step,
        );
    } else {
        stair(build, 2, self.wide - 6 - g, 0, 1, g, 3);
    }
    for x in range(1, 6) {
        build.keep(cistern, x, self.wide - 6, g);
    }
    build.put_box(
        {"classname": "func_plat", "height": str(g * 16), "speed": "200"},
        float(self.long - 9),
        2.0,
        float(g) - 0.5,
        float(self.long - 6),
        5.0,
        float(g),
        step,
    );
    for y in range(1, 6) {
        build.keep(cistern, self.long - 6, y, g);
    }
    bx = self.long // 2 - 2;
    if self.bridge_here {
        build.solid(bx, 1, g - 1, bx + 4, self.wide - 6, g);
        for x in range(bx, bx + 4) {
            build.keep(cistern, x, self.wide - 6, g);
        }
    }
    build.solid(1, 1, g + 3, 5, 5, g + 4);
    for at in range(1, 5) {
        build.keep(cistern, at, 4, g + 4);
        build.keep(cistern, 4, at, g + 4);
    }
    build.teleporter(
        float(self.long // 2) + 2.5, float(middle) + 0.5, -self.deep, 2.5, 2.5, g + 4, 45.0
    );
    build.secret(1.0, 1.0, float(g + 4), 5.0, 5.0, float(g + 7));
    build.supply(
        2.5, 2.5, g + 4, "item_artifact_super_damage" if dice.chance(0.5) else "item_armor2"
    );
    build.doorway(cistern, self.enter);
    for port in self.taken {
        build.doorway(cistern, port);
    }
    topped = build.touch(
        1.0, float(self.wide - 6), float(g), 6.0, float(self.wide - 1), float(g + 6)
    );
    guards = build.waiting();
    topped +>:Fires:+> guards;
    build.foe(
        float(self.long // 2) + 0.5,
        float(self.wide) - 3.5,
        g,
        E4M7_FOES.pick(dice, self.danger, True),
        270.0,
        waits=guards,
    );
    build.foe(
        float(self.long) - 3.5,
        float(middle) + 0.5,
        g,
        E4M7_FOES.pick(dice, self.danger),
        180.0,
        waits=guards,
    );
    for index in range(dice.between(2, 3)) {
        build.foe(3.5, 7.5 + float(index) * 3.0, 0, E4M7_FOES.pick(dice, self.danger), 0.0);
    }
    build.foe(
        7.5,
        2.5,
        0,
        "monster_hell_knight" if self.danger > 0.3 else "monster_demon1",
        0.0,
        patrol=[[7.5, 2.5], [float(self.long - 11) + 0.5, 2.5]],
    );
    build.foe(float(self.long // 2) + 0.5, float(middle) + 3.5, 1 - self.deep, "monster_fish", 0.0);
    if self.bridge_here {
        build.foe(float(bx) + 2.0, 3.5, g, E4M7_FOES.pick(dice, self.danger), 90.0);
    }
    build.supply(float(self.long) - 2.5, float(self.wide) - 2.5, g, "item_health");
    build.supply(2.5, float(self.wide) - 12.5, 0, "item_rockets");
}

impl VoreHall.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Vore hall";
    self.source = E4M7;
    self.district = level_district(E4M7);
    self.deep = dice.between(7, 9);
    self.perch = dice.between(6, 9);
    self.lane = 4;
    self.long = dice.between(30, 34);
    self.wide = dice.between(26, 30);
    self.cross = self.long // 2 + dice.between(-3, 3);
    self.tall = self.perch + dice.between(10, 13);
    self.low = -self.deep - 1;
    self.high = self.tall + 8;
    middle = float(self.wide // 2);
    self.enter = Port(face=2, along=middle, floor=0);
    self.leaves = [
        Port(face=0, along=middle, floor=0),
        Port(face=1, along=float(self.cross) + float(self.lane) * 0.5, floor=0),
        Port(face=3, along=float(self.cross) + float(self.lane) * 0.5, floor=0),
    ];
    visitor.place(self);
}

impl VoreHall.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    long = self.long;
    wide = self.wide;
    middle = wide // 2;
    half = self.lane // 2;
    lane0 = middle - half;
    lane1 = lane0 + self.lane;
    cx0 = self.cross;
    cx1 = cx0 + self.lane;
    shore = 6;
    far = long - 4;
    hall = build.room(1, 1, 0, long - 1, wide - 1, self.tall, variant=dice.below(3));
    build.level(hall, self.perch);
    towers: list[list[float]] = [];
    waters: list[list[float]] = [];
    for (x0, x1) in [(shore, cx0), (cx1, far)] {
        for (y0, y1, both_ways) in [(1, lane0, False), (lane1, wide - 1, False)] {
            build.pool(x0, y0, -self.deep, x1, y1, 0, 2, False, True, both_ways);
            tx = (x0 + x1) // 2 + 1;
            ty = (y0 + y1) // 2 - 1;
            build.solid(tx - 1, ty - 1, -self.deep, tx + 2, ty + 2, self.perch);
            towers.append([float(tx) + 0.5, float(ty) + 0.5]);
            waters.append([float(x1) - 1.5, float(y0) + 1.5 if y0 > 1 else float(y1) - 1.5]);
        }
    }
    for across in range(self.lane) {
        build.keep(hall, shore - 1, lane0 + across, 0);
        build.keep(hall, far, lane0 + across, 0);
    }
    build.doorway(hall, self.enter);
    for port in self.taken {
        build.doorway(hall, port);
    }
    into = build.touch(1.0, float(lane0 - 1), 0.0, 5.0, float(lane1 + 1), 6.0);
    roused = build.waiting();
    into +>:Fires:+> roused;
    count = build.tally(4, "The way on is open");
    slain = build.cue([], "slain");
    slain +>:Fires:+> count;
    for (index, at) in enumerate(towers) {
        kind = "monster_shalrath"
            if self.danger > 0.25
            else ("monster_hell_knight" if index % 2 == 0 else "monster_demon1");
        counted_foe(build, at[0], at[1], self.perch, kind, 180.0, slain, roused);
    }
    for port in onward_ports(self) {
        count +>:Fires:+> port_door(build, self, port);
    }
    for index in range(1 + (1 if self.danger > 0.4 else 0)) {
        into +>:Fires:+> build.summon(
            3 + index * 4,
            1,
            self.tall + 1,
            "monster_tarbaby",
            float(shore) + 1.5 + float(index) * 2.0,
            float(middle) + 0.5,
            0,
            0.0,
        );
    }
    build.foe(
        float(cx0) + float(self.lane) * 0.5,
        3.5,
        0,
        "monster_hell_knight" if self.danger > 0.3 else "monster_zombie",
        90.0,
        patrol=[
            [float(cx0) + float(self.lane) * 0.5, 3.5],
            [float(cx0) + float(self.lane) * 0.5, float(wide) - 3.5],
        ],
    );
    for index in range(dice.between(2, 3)) {
        build.foe(waters[index][0], waters[index][1], 1 - self.deep, "monster_fish", 0.0);
    }
    build.supply(2.5, 2.5, 0, "item_health");
    build.supply(2.5, float(wide) - 2.5, 0, "item_rockets");
    build.supply(float(long) - 2.5, float(middle) + 0.5, 0, "item_health");
}

impl RisingStair.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Rising stair";
    self.source = E4M7;
    self.district = level_district(E4M7);
    self.near = dice.between(5, 7);
    self.deep = dice.between(6, 8);
    self.up = dice.between(6, 8);
    self.shot_button = dice.chance(0.6);
    self.alcove_here = dice.chance(0.6);
    self.wide = dice.between(16, 20);
    self.lane = dice.between(4, self.wide - 9);
    count = self.up + 3;
    self.long = 1 + self.near + count + dice.between(4, 6) + 6 + 1;
    self.tall = self.up + dice.between(10, 12);
    self.low = -self.up - 8;
    self.high = self.tall + 1;
    fx = self.long - 7;
    self.enter = Port(face=2, along=float(dice.between(4, self.wide - 4)), floor=0);
    self.leaves = [
        Port(face=0, along=float(self.wide // 2), floor=self.up),
        Port(face=1, along=float(fx + 3), floor=self.up),
        Port(face=3, along=float(fx + 3), floor=self.up),
    ];
    visitor.place(self);
}

impl RisingStair.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    middle = self.wide // 2;
    hall = build.room(1, 1, 0, self.long - 1, self.wide - 1, self.tall, variant=dice.below(3));
    build.level(hall, self.up);
    fx = self.long - 7;
    x0 = 1 + self.near;
    build.pool(x0, 1, -self.deep, fx, self.wide - 1, 0, 2, False, True, True);
    build.solid(fx, 1, -self.deep, self.long - 1, self.wide - 1, self.up);
    count = self.up + 3;
    sx = fx - count;
    steps = build.rising_steps(sx, self.lane, -3, 0, count, 4);
    for item in steps.items {
        item["speed"] = str(18 + dice.below(10));
    }
    for y in range(self.lane, self.lane + 4) {
        build.keep(hall, fx, y, self.up);
    }
    button_y = self.lane + 6 if self.lane + 7 < self.wide - 1 else self.lane - 2;
    button = build.push(
        float(fx),
        float(button_y) + 0.5,
        2.0 if self.shot_button else float(2 - self.deep),
        2,
        self.shot_button,
    );
    button +>:Fires:+> steps;
    build.touch(
        1.0,
        1.0,
        0.0,
        float(x0),
        float(self.wide - 1),
        6.0,
        True,
        "Shoot the button on the far ledge"
            if self.shot_button
            else "A button lies deep under the water",
    );
    climbing = build.touch(
        float(fx - 4),
        float(self.lane),
        float(self.up - 4),
        float(fx),
        float(self.lane + 4),
        float(self.up + 4),
        False,
    );
    climbing +>:Fires:+> build.spikes(
        float(fx) - 2.0, float(self.wide - 1) - 0.1, float(self.up) + 1.5, 3
    );
    if self.lane + 4 < self.wide - 5 {
        build.solid(x0, self.wide - 5, self.up - 1, fx, self.wide - 1, self.up);
        build.foe(
            float(x0) + 2.5,
            float(self.wide) - 3.0,
            self.up,
            E4M7_FOES.pick(dice, self.danger, True),
            0.0,
        );
        build.supply(
            float(x0) + 1.5,
            float(self.wide) - 2.0,
            self.up,
            "item_armor2" if dice.chance(0.3) else "item_rockets",
        );
        for y in range(self.wide - 5, self.wide - 1) {
            build.keep(hall, x0, y, self.up);
        }
    }
    if self.alcove_here {
        ay = 1 if abs(button_y - 1) > abs(button_y - (self.wide - 4)) else self.wide - 4;
        build.room(fx, ay, -self.deep, fx + 3, ay + 3, 3 - self.deep);
        flood(build, fx, ay, -self.deep, fx + 3, ay + 3, 3 - self.deep);
        build.secret(
            float(fx),
            float(ay),
            float(-self.deep),
            float(fx + 3),
            float(ay + 3),
            float(3 - self.deep),
        );
        build.supply(float(fx) + 2.0, float(ay) + 1.5, -self.deep, "item_artifact_super_damage");
    }
    build.doorway(hall, self.enter);
    for port in self.taken {
        build.doorway(hall, port);
    }
    guards = build.waiting();
    button +>:Fires:+> guards;
    for index in range(dice.between(2, 3)) {
        build.foe(
            float(self.long) - 3.5,
            2.5 + float(index) * 4.0,
            self.up,
            E4M7_FOES.pick(dice, self.danger, index == 0),
            180.0,
            waits=guards,
        );
    }
    for index in range(dice.between(1, 2)) {
        build.foe(
            float(x0 + 3 + index * 4) + 0.5, float(middle) + 0.5, 1 - self.deep, "monster_fish", 0.0
        );
    }
    build.foe(
        2.5,
        2.5,
        0,
        "monster_hell_knight" if self.danger > 0.3 else "monster_zombie",
        90.0,
        patrol=[[2.5, 2.5], [2.5, float(self.wide) - 2.5]],
    );
    build.supply(2.5, float(self.wide) - 2.5, 0, "item_health");
    build.supply(float(self.long) - 2.5, float(self.wide) - 2.5, self.up, "item_health");
}

impl AzureIsle.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Azure isle (" + ("gold" if self.key == "key_gold" else "silver") + ")";
    self.source = E4M7;
    self.district = level_district(E4M7);
    self.long = dice.between(22, 24);
    self.hall_wide = dice.between(16, 18);
    self.wide = self.hall_wide + 4;
    self.deep = dice.between(6, 7);
    self.gh = dice.between(6, 7);
    self.gallery_here = dice.chance(0.8);
    self.tall = self.gh + dice.between(8, 9);
    self.low = -self.deep - 1;
    self.high = self.tall + 1;
    self.enter = Port(face=2, along=float(self.hall_wide // 2), floor=0);
    self.leaves = [];
    visitor.place(self);
}

impl AzureIsle.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    side = self.hall_wide - 1;
    cy = side // 2 + 1;
    hall = build.room(1, 1, 0, self.long - 1, side, self.tall, variant=dice.below(3));
    build.level(hall, self.gh);
    build.doorway(hall, self.enter);
    x0 = 6;
    build.pool(x0, 1, -self.deep, self.long - 1, side, 0, 2);
    ix = self.long - 6;
    build.solid(ix - 2, cy - 2, -self.deep, ix + 2, cy + 2, 0);
    stair(build, ix - 2 - self.deep, cy - 1, -self.deep, 0, self.deep, 2);
    if self.gallery_here {
        stair(build, 1, 1, 0, 0, self.gh, 3);
        build.solid(1 + self.gh, 1, self.gh - 1, ix + 2, 4, self.gh);
        build.solid(ix - 2, 4, self.gh - 1, ix + 2, cy - 1, self.gh);
        for x in range(ix - 2, ix + 2) {
            build.keep(hall, x, cy - 2, self.gh);
        }
        build.foe(float(ix) - 6.5, 2.5, self.gh, E4M7_FOES.pick(dice, self.danger), 0.0);
        build.supply(float(ix) + 0.5, 2.5, self.gh, "item_rockets");
    }
    key_ambush(
        build,
        self.key,
        float(ix),
        float(cy),
        0,
        side,
        0,
        [1],
        [E4M7_FOES.pick(dice, self.danger, True)],
    );
    for index in range(dice.between(1, 2)) {
        build.foe(
            float(x0 + 3 + index * 4) + 0.5, float(cy) + 3.5, 1 - self.deep, "monster_fish", 0.0
        );
    }
    build.foe(3.0, float(side) - 2.5, 0, E4M7_FOES.pick(dice, self.danger), 0.0);
    build.supply(2.5, float(side) - 4.5, 0, "item_health");
}

impl AzureExit.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Azure exit" + (" (" + self.key[4:] + " door)" if self.key else "");
    self.source = E4M7;
    self.district = level_district(E4M7);
    self.long = dice.between(28, 30);
    self.wide = dice.between(16, 18);
    self.tall = dice.between(13, 15);
    self.targets = dice.chance(0.65);
    self.spiked = dice.chance(0.5);
    self.low = -8;
    self.high = self.tall + 8;
    self.enter = Port(face=2, along=float(self.wide // 2), floor=0);
    self.leaves = [];
    visitor.place(self);
}

impl AzureExit.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    middle = self.wide // 2;
    wall = 8;
    alcove_x = self.long - 6;
    hall = build.room(1, 1, 0, wall, self.wide - 1, 10, variant=dice.below(3));
    room = build.room(wall + 1, 1, 0, alcove_x, self.wide - 1, self.tall, variant=dice.below(3));
    alcove = build.room(
        alcove_x + 1, middle - 3, 0, self.long - 1, middle + 3, 9, variant=dice.below(3)
    );
    build.doorway(hall, self.enter);
    build.widen(room, wall, middle - 2, 0, wall + 1, middle + 2, 8);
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
    x0 = wall + 3;
    build.pool(x0, 1, -7, alcove_x, self.wide - 1, 0, 2, False, False);
    pool_steps(build, x0, 1, 7, 2);
    pool_steps(build, x0, self.wide - 3, 7, 2);
    build.solid(x0, middle - 2, -1, alcove_x, middle + 1, 0);
    for x in range(x0 + 3, alcove_x - 1, 4) {
        build.solid(x, middle - 2, -7, x + 1, middle - 1, -1);
        build.solid(x, middle, -7, x + 1, middle + 1, -1);
    }
    for y in range(middle - 2, middle + 1) {
        build.keep(room, x0 - 1, y, 0);
    }
    build.widen(alcove, alcove_x, middle - 2, 0, alcove_x + 1, middle + 1, 8);
    build.way_out(float(self.long) - 3.0, float(middle), 0);
    if self.targets {
        door = build.opened(
            float(alcove_x), float(middle - 2), 0.0, float(alcove_x + 1), float(middle + 1), 8.0
        );
        count = build.tally(2, "The way out is open");
        count +>:Fires:+> door;
        for y in [3, self.wide - 4] {
            build.push(float(alcove_x), float(y) + 0.5, 5.0, 2, True) +>:Fires:+> count;
        }
        build.touch(
            float(wall + 1),
            1.0,
            0.0,
            float(x0),
            float(self.wide - 1),
            6.0,
            True,
            "Shoot the targets on the far wall",
        );
    } else {
        build.rising_door(
            float(alcove_x),
            float(middle - 2),
            0.0,
            float(alcove_x + 1),
            float(middle + 1),
            8.0,
            {"wait": "-1"},
        );
    }
    if self.spiked {
        on_pier = build.touch(
            float(x0 + 2),
            float(middle - 2),
            0.0,
            float(alcove_x - 2),
            float(middle + 1),
            6.0,
            False,
        );
        on_pier +>:Fires:+> build.spikes(float(x0 + 4), float(self.wide - 1) - 0.1, 1.5, 3);
        on_pier +>:Fires:+> build.spikes(float(alcove_x - 4), 1.1, 1.5, 1);
    }
    into = build.touch(
        float(alcove_x + 1), float(middle - 3), 0.0, float(alcove_x + 3), float(middle + 3), 6.0
    );
    into +>:Fires:+> build.summon(
        alcove_x + 1,
        1,
        self.tall + 1,
        "monster_hell_knight",
        float(x0) + 2.5,
        float(middle) - 0.5,
        0,
        0.0,
    );
    for index in range(dice.between(2, 3)) {
        build.foe(
            float(wall) - 3.5,
            2.5 + float(index) * 4.0,
            0,
            E4M7_FOES.pick(dice, self.danger, index == 0),
            180.0,
        );
    }
    build.foe(float(x0) + 3.5, 3.5, -6, "monster_fish", 0.0);
    build.foe(
        float(wall) + 1.5,
        2.5,
        0,
        "monster_zombie",
        90.0,
        patrol=[[float(wall) + 1.5, 2.5], [float(wall) + 1.5, float(self.wide) - 2.5]],
    );
    build.supply(2.5, 2.5, 0, "item_health");
}

impl make_e4m7(name: str, key: str) -> Prefab {
    if name == "lagoon" {
        return AzureLagoon();
    }
    if name == "drowned" {
        return DrownedPassage();
    }
    if name == "cistern" {
        return AzureCistern();
    }
    if name == "vores" {
        return VoreHall();
    }
    if name == "stair" {
        return RisingStair();
    }
    if name == "isle" {
        return AzureIsle(key=key or "key_silver");
    }
    return AzureExit(key=key);
}
