impl e1m5_worst(dice: Stream, danger: float) -> str {
    if danger >= 0.6 and dice.chance(0.6) {
        return "monster_shambler";
    }
    return q1_foe(dice, q1_palette(["monster_ogre", "monster_ogre"], ["monster_demon1"], danger));
}

impl crenels(build: Raising, line: int, start: int, finish: int, z: int, along_x: bool) {
    for at in range(start, finish, 2) {
        if along_x {
            build.solid(at, line, z, at + 1, line + 1, z + 2);
        } else {
            build.solid(line, at, z, line + 1, at + 1, z + 2);
        }
    }
}

impl KeepCourtyard.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Keep courtyard";
    self.source = E1M5;
    self.district = level_district(E1M5);
    self.long = dice.between(26, 30);
    self.wide = dice.between(22, 26);
    self.tall = dice.between(36, 40);
    self.walk = dice.between(9, 10);
    self.lifted = dice.chance(0.4);
    self.well = dice.chance(0.8);
    self.low = -11;
    self.high = self.tall + 1;
    middle = float(self.wide // 2);
    self.enter = Port(face=2, along=middle, floor=0);
    self.leaves = [
        Port(face=0, along=middle, floor=0),
        Port(face=1, along=float(self.long // 2), floor=self.walk),
        Port(face=3, along=float(self.long // 2), floor=self.walk),
        Port(face=0, along=float(self.wide - 3), floor=self.walk),
    ];
    visitor.place(self);
}

impl KeepCourtyard.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    court = build.room(
        1, 1, 0, self.long - 1, self.wide - 1, self.tall, variant=dice.below(3), sky=True
    );
    build.level(court, self.walk);
    mid = self.wide // 2;
    y0 = 1 + self.deep;
    y1 = self.wide - 1 - self.deep;
    far_x = self.long - 1 - self.deep;
    build.solid(1, 1, 0, 5, y0, self.walk);
    slab(build, 5, 1, self.long - 1, y0, self.walk);
    slab(build, 1, y1, self.long - 1, self.wide - 1, self.walk);
    slab(build, far_x, y0, self.long - 1, y1, self.walk);
    arcade(build, y0 - 1, 9, far_x - 1, 0, self.walk - 1, 4, False);
    arcade(build, y1, 9, far_x - 1, 0, self.walk - 1, 4, False);
    arcade(build, far_x, y0 + 1, mid - 3, 0, self.walk - 1, 4, True);
    arcade(build, far_x, mid + 4, y1 - 1, 0, self.walk - 1, 4, True);
    crenels(build, y0 - 1, self.walk + 9, far_x, self.walk, True);
    crenels(build, y1, self.walk + 9, far_x, self.walk, True);
    for at in [y0, y1 - 3] {
        if self.lifted {
            lift(build, 5, at, 8, at + 3, 0, self.walk);
            keep_box(build, court, 4, at - 1, 9, at + 4, self.walk);
            keep_box(build, court, 4, at, 9, at + 3, 0);
        } else {
            stair(build, 5, at, 0, 0, self.walk, 3);
            keep_box(build, court, 3 + self.walk, at - 1, 6 + self.walk, at + 4, self.walk);
        }
    }
    if self.well {
        build.pool(self.long // 2 - 4, mid - 3, -5, self.long // 2 + 3, mid + 3, 0, 2);
        sump(build, self.long // 2, mid, -10, -5, 2);
    }
    build.doorway(court, self.enter);
    for port in self.taken {
        build.doorway(court, port);
    }
    stash(build, y0, 1, 0, 3, "item_armor1");
    build.train(
        [3.0, 3.0, 1.0],
        [
            [float(far_x - 3), float(y1 - 6), -1.0],
            [float(far_x - 3), float(y1 - 6), float(self.walk - 1)],
        ],
        100.0,
        2.0,
    );
    keep_box(build, court, far_x - 1, y1 - 7, far_x + 1, y1 - 2, self.walk);
    blocks = [
        [4, y0, 16, y0 + 4],
        [4, y1 - 4, 16, y1],
        [self.long // 2 - 5, mid - 4, self.long // 2 + 4, mid + 6],
        [far_x - 4, mid - 3, far_x, mid + 3],
        [self.long // 2 - 1, mid + 3, self.long // 2 + 8, mid + 6],
        [far_x - 5, y1 - 8, far_x, y1 - 1],
    ];
    low_rocks(build, dice, 9, y0, far_x, y1, 0, dice.between(3, 5), 2, blocks);
    build.start(2.5, float(mid) + 0.5, 0, 0.0);
    build.supply(2.5, float(mid) + 2.5, 0, "item_shells");
    out = build.touch(4.0, float(y0), 0.0, 7.0, float(y1), 6.0);
    guards = build.waiting();
    out +>:Fires:+> guards;
    for index in range(dice.between(2, 3)) {
        build.foe(
            float(far_x) + 2.0,
            float(y0 + 2 + index * 4) + 0.5,
            self.walk,
            E1M5_FOES.pick(dice, self.danger, True),
            180.0,
            waits=guards,
        );
    }
    for index in range(2) {
        out +>:Fires:+> build.summon(
            9 + index * 5,
            1,
            -8,
            "monster_wizard",
            float(self.long // 2 + index * 3) + 0.5,
            float(mid) + 0.5,
            6,
            180.0,
        );
    }
    for index in range(dice.between(2, 3)) {
        build.foe(
            float(self.long // 2 + index * 3) + 0.5,
            float(mid) + 4.5,
            0,
            E1M5_FOES.pick(dice, self.danger),
            180.0,
        );
    }
    build.foe(
        10.5,
        float(self.wide) - 3.0,
        self.walk,
        "monster_knight",
        0.0,
        patrol=[[10.5, float(self.wide) - 3.0], [float(far_x) - 1.5, float(self.wide) - 3.0]],
    );
    build.foe(
        float(far_x) + 2.0,
        float(y0) + 1.0,
        self.walk,
        "monster_army",
        90.0,
        patrol=[[float(far_x) + 2.0, float(y0) + 1.0], [float(far_x) + 2.0, float(y1) - 1.0]],
    );
    build.supply(float(self.long) - 2.5, 2.5, self.walk, "item_health");
}

impl Battlements.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Battlements";
    self.source = E1M5;
    self.district = level_district(E1M5);
    self.long = dice.between(28, 32);
    self.wide = dice.between(18, 22);
    self.tall = dice.between(36, 40);
    self.walk = dice.between(9, 10);
    self.lifted = dice.chance(0.4);
    self.bridge = dice.chance(0.5);
    self.low_spikes = dice.chance(0.5);
    self.low = -15;
    self.high = self.tall + 1;
    wall_y = self.wide - 1 - self.deep;
    self.enter = Port(face=2, along=float(dice.between(3, wall_y - 7)), floor=0);
    self.leaves = [
        Port(face=0, along=float(wall_y + 3), floor=self.walk),
        Port(face=1, along=float(self.long - 6), floor=self.walk),
        Port(face=0, along=float(dice.between(3, wall_y - 4)), floor=0),
    ];
    if self.bridge {
        self.leaves.append(Port(face=3, along=float(self.long // 2 + 1), floor=self.walk));
    }
    visitor.place(self);
}

impl Battlements.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    ward = build.room(
        1, 1, 0, self.long - 1, self.wide - 1, self.tall, variant=dice.below(3), sky=True
    );
    build.level(ward, self.walk);
    wall_y = self.wide - 1 - self.deep;
    bx = self.long // 2 - 1;
    slab(build, 1, wall_y, self.long - 1, self.wide - 1, self.walk);
    arcade(build, wall_y, 8, self.long - 3, 0, self.walk - 1, 4, False);
    if self.bridge {
        crenels(build, wall_y, self.walk + 6, bx - 1, self.walk, True);
        crenels(build, wall_y, bx + 5, self.long - 2, self.walk, True);
        slab(build, bx, 1, bx + 4, wall_y, self.walk);
        keep_box(build, ward, bx - 1, wall_y - 1, bx + 5, wall_y + 2, self.walk);
    } else {
        crenels(build, wall_y, self.walk + 6, self.long - 2, self.walk, True);
    }
    if self.lifted {
        lift(build, 2, wall_y - 3, 5, wall_y, 0, self.walk);
        keep_box(build, ward, 1, wall_y - 4, 6, wall_y + 1, self.walk);
        keep_box(build, ward, 1, wall_y - 4, 6, wall_y, 0);
        top_x = 4;
    } else {
        stair(build, 2, wall_y - 3, 0, 0, self.walk, 3);
        keep_box(build, ward, self.walk - 1, wall_y - 3, self.walk + 3, wall_y + 1, self.walk);
        top_x = self.walk + 1;
    }
    hx = self.long - 7;
    build.train(
        [3.0, 3.0, 1.0],
        [
            [float(hx), float(wall_y - 3), -1.0],
            [float(hx), float(wall_y - 3), float(self.walk - 1)],
        ],
        100.0,
        2.0,
    );
    keep_box(build, ward, hx - 1, wall_y - 1, hx + 4, wall_y + 1, self.walk);
    keep_box(build, ward, hx - 1, wall_y - 4, hx + 4, wall_y, 0);
    build.pool(bx - 5, 1, -5, bx + 7, wall_y - 5, 0, 2);
    sump(build, bx + 2, 5, -10, -5, 2);
    blocks = [
        [bx - 6, 0, bx + 8, wall_y - 4],
        [self.long // 3 - 1, wall_y - 5, self.long // 3 + 10, wall_y],
        [self.long - 9, 0, self.long, wall_y],
        [0, 0, self.walk + 4, wall_y],
    ];
    low_rocks(build, dice, 1, 1, self.long - 1, wall_y, 0, dice.between(3, 5), 2, blocks);
    build.doorway(ward, self.enter);
    for port in self.taken {
        build.doorway(ward, port);
    }
    sx = self.walk + 6;
    if self.low_spikes {
        walking = build.touch(
            float(sx), float(wall_y), 0.0, float(self.long - 4), float(self.wide - 1), 6.0, False
        );
        spike_wall(build, walking, self.wide - 1, sx + 1, self.long - 4, 1.5, 3, False, 3);
    } else {
        walking = build.touch(
            float(sx),
            float(wall_y),
            float(self.walk),
            float(self.long - 4),
            float(self.wide - 1),
            float(self.walk + 6),
            False,
        );
        spike_wall(
            build,
            walking,
            self.wide - 1,
            sx + 1,
            self.long - 4,
            float(self.walk) + 1.5,
            3,
            False,
            3,
        );
    }
    topped = build.touch(
        float(top_x - 2),
        float(wall_y - 1),
        float(self.walk),
        float(top_x + 2),
        float(self.wide - 1),
        float(self.walk + 6),
    );
    guards = build.waiting();
    topped +>:Fires:+> guards;
    for index in range(dice.between(2, 3)) {
        build.foe(
            float(self.long - 4 - index * 6) + 0.5,
            float(wall_y) + 2.5,
            self.walk,
            E1M5_FOES.pick(dice, self.danger, True),
            180.0,
            waits=guards,
        );
    }
    far_end = build.touch(
        float(self.long - 8),
        float(wall_y),
        float(self.walk),
        float(self.long - 4),
        float(self.wide - 1),
        float(self.walk + 6),
    );
    for index in range(2) {
        far_end +>:Fires:+> build.summon(
            4 + index * 5,
            1,
            -12,
            "monster_wizard",
            float(self.long // 2 - 4 + index * 6) + 0.5,
            float(wall_y // 2) + 0.5,
            6,
            0.0,
        );
    }
    for index in range(dice.between(2, 3)) {
        build.foe(
            float(self.long // 3 + index * 4) + 0.5,
            float(wall_y) - 3.5,
            0,
            E1M5_FOES.pick(dice, self.danger),
            0.0,
        );
    }
    build.foe(
        float(sx) + 0.5,
        float(self.wide) - 2.5,
        0,
        "monster_knight",
        0.0,
        patrol=[
            [float(sx) + 0.5, float(self.wide) - 2.5],
            [float(self.long) - 3.5, float(self.wide) - 2.5],
        ],
    );
    build.supply(float(self.long) - 2.5, 2.5, 0, "item_health");
    build.supply(float(self.long) - 2.5, float(self.wide) - 2.5, self.walk, "item_rockets");
}

impl ThroneKeep.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Throne keep";
    self.source = E1M5;
    self.district = level_district(E1M5);
    self.long = dice.between(32, 36);
    self.hw = dice.between(18, 22);
    self.wide = self.hw + 6;
    self.tall = dice.between(22, 26);
    self.dais = dice.between(7, 8);
    self.low = -11;
    self.high = self.tall + 1;
    mid = (5 + self.wide - 1) // 2;
    self.enter = Port(face=2, along=float(mid), floor=0);
    self.leaves = [
        Port(face=0, along=float(mid), floor=self.rise_to),
        Port(face=1, along=float(self.long // 2), floor=self.rise_to),
        Port(face=3, along=float(self.long // 2), floor=self.rise_to),
        Port(face=0, along=8.0, floor=0),
    ];
    visitor.place(self);
}

impl ThroneKeep.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    y0 = 5;
    y1 = self.wide - 1;
    mid = (y0 + y1) // 2;
    r = self.rise_to;
    hall = build.room(1, y0, 0, self.long - 1, y1, self.tall, variant=dice.below(4));
    build.level(hall, r);
    dais_x = self.long - 1 - self.dais;
    slab(build, dais_x, y0, self.long - 1, y1, r);
    slab(build, 6, y0, dais_x, y0 + 4, r);
    slab(build, 6, y1 - 4, dais_x, y1, r);
    arcade(build, dais_x, y0 + 5, y1 - 5, 0, r - 1, 3, True);
    arcade(build, y0 + 3, 9, dais_x - 1, 0, r - 1, 4, False);
    arcade(build, y1 - 4, 9, dais_x - 1, 0, r - 1, 4, False);
    stair(build, dais_x - r, mid - 2, 0, 0, r, 4);
    keep_box(build, hall, dais_x - 2, mid - 3, dais_x + 1, mid + 3, r);
    stash(build, mid + 2, dais_x - 4, 0, 3, "item_artifact_super_damage");
    basin_x1 = max(dais_x - r - 2, 12);
    for at in [mid - 5, mid + 2] {
        build.pool(6, at, -5, basin_x1, at + 3, 0, 2);
        sump(build, basin_x1 - 3, at, -10, -5, 3);
    }
    build.solid(self.long - 3, mid - 7, r, self.long - 2, mid - 3, r + 3);
    press = build.push(float(self.long - 3), float(mid) - 5.0, float(r) + 1.5, 2);
    build.doorway(hall, self.enter);
    for port in self.taken {
        if port.face == 3 {
            low = int(port.along) - 2;
            build.widen(hall, low, 1, r, low + 4, y0, r + 8);
            slab(build, low, 1, low + 4, y0, r);
        }
        build.doorway(hall, port);
    }
    away = self.long // 2;
    starts = [
        x
        for x in [7, 12, 17, 22, 27]
        if x + 3 <= dais_x - 1 and (x + 3 <= away - 3 or x >= away + 3)
    ];
    closets(
        build,
        press,
        y0,
        starts[:3],
        0,
        3,
        [e1m5_worst(dice, self.danger), E1M5_FOES.pick(dice, self.danger, True)],
    );
    for index in range(2) {
        press +>:Fires:+> build.summon(
            dais_x + 1 + index * 3,
            mid - 1,
            -9,
            E1M5_FOES.pick(dice, self.danger, True),
            float(dais_x) - 3.5,
            float(mid + 4 + index * 2) + 0.5,
            0,
            180.0,
        );
    }
    climbing = build.touch(
        float(dais_x - r - 2), float(mid - 2), 0.0, float(dais_x - r + 1), float(mid + 2), 6.0
    );
    guards = build.waiting();
    climbing +>:Fires:+> guards;
    press +>:Fires:+> guards;
    build.foe(
        float(dais_x) - 3.5,
        float(y0) + 2.0,
        r,
        E1M5_FOES.pick(dice, self.danger, True),
        180.0,
        waits=guards,
    );
    build.foe(
        float(dais_x) - 3.5,
        float(y1) - 2.0,
        r,
        E1M5_FOES.pick(dice, self.danger, True),
        180.0,
        waits=guards,
    );
    for index in range(dice.between(3, 4)) {
        build.foe(
            float(8 + index * 4) + 0.5,
            float(mid) + (1.0 if index % 2 == 0 else -1.0),
            0,
            E1M5_FOES.pick(dice, self.danger),
            0.0,
        );
    }
    build.foe(
        3.5,
        float(mid) + 0.5,
        0,
        "monster_knight",
        0.0,
        patrol=[[3.5, float(mid) + 0.5], [float(dais_x) - r - 3.5, float(mid) + 0.5]],
    );
    build.foe(
        float(self.long) - 4.5, float(mid) + 2.5, r, E1M5_FOES.pick(dice, self.danger, True), 180.0
    );
    build.foe(
        8.5,
        float(y1) - 2.0,
        r,
        "monster_knight",
        0.0,
        patrol=[[8.5, float(y1) - 2.0], [float(dais_x) - 2.5, float(y1) - 2.0]],
    );
    build.supply(float(self.long) - 2.5, float(y1) - 2.5, r, "item_health");
    build.supply(2.5, float(y0) + 1.5, 0, "item_spikes");
}

impl KeyTower.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Key tower (" + ("gold" if self.key == "key_gold" else "silver") + ")";
    self.source = E1M5;
    self.district = level_district(E1M5);
    self.long = dice.between(16, 18);
    self.hall_wide = dice.between(16, 18);
    self.wide = self.hall_wide + 4;
    self.landing = dice.between(9, 11);
    self.top = self.landing + dice.between(9, 11);
    self.tall = self.top + 8;
    self.low = -9;
    self.high = self.tall + 1;
    self.enter = Port(face=2, along=float(self.hall_wide // 2), floor=0);
    self.leaves = [];
    visitor.place(self);
}

impl KeyTower.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    step = kit_of(build.district).step;
    cx = self.long // 2;
    cy = self.hall_wide // 2;
    side = self.hall_wide - 1;
    tower = build.room(1, 1, 0, self.long - 1, side, self.tall, variant=dice.below(3));
    build.level(tower, self.landing);
    build.level(tower, self.top);
    build.doorway(tower, self.enter);
    for floor_at in [self.landing, self.top] {
        build.solid(1, 1, floor_at - 1, self.long - 1, 5, floor_at);
        build.solid(1, side - 4, floor_at - 1, self.long - 1, side, floor_at);
        build.solid(1, 5, floor_at - 1, 5, side - 4, floor_at);
        build.solid(self.long - 5, 5, floor_at - 1, self.long - 1, side - 4, floor_at);
    }
    build.put_box(
        {"classname": "func_plat", "height": str(self.landing * 16), "speed": "200"},
        float(cx - 3),
        float(cy - 1),
        float(self.landing) - 0.5,
        float(cx - 1),
        float(cy + 2),
        float(self.landing),
        step,
    );
    build.put_box(
        {"classname": "func_plat", "height": str((self.top - self.landing) * 16), "speed": "200"},
        float(cx + 1),
        float(cy - 1),
        float(self.top) - 0.5,
        float(cx + 3),
        float(cy + 2),
        float(self.top),
        step,
    );
    build.solid(5, cy - 1, self.landing - 1, cx - 3, cy + 2, self.landing);
    build.solid(cx - 1, cy - 1, self.landing - 1, cx + 3, cy + 2, self.landing);
    build.solid(cx + 3, cy - 1, self.top - 1, self.long - 5, cy + 2, self.top);
    for x in range(cx - 4, cx + 4) {
        for y in range(cy - 2, cy + 3) {
            build.keep(tower, x, y, self.landing);
            build.keep(tower, x, y, self.top);
        }
    }
    taken = key_cue(build, self.key, float(self.long) - 3.0, float(cy) + 0.5, self.top);
    closets(
        build,
        taken,
        side,
        [4, self.long - 7],
        self.landing,
        1,
        [E1M5_FOES.pick(dice, self.danger, True), E1M5_FOES.pick(dice, self.danger)],
    );
    taken +>:Fires:+> build.summon(
        cx - 1, cy - 1, -8, E1M5_FOES.pick(dice, self.danger, True), 3.0, 3.0, self.landing, 0.0
    );
    stash(build, side, cx - 1, 0, 1, "item_armor2");
    blocks = [
        [cx - 5, cy - 3, cx + 5, cy + 4],
        [0, cy - 3, 5, cy + 3],
        [cx - 3, side - 3, cx + 3, side],
        [1, 1, self.long - 1, 5],
    ];
    low_rocks(build, dice, 1, 1, self.long - 1, side, 0, dice.between(2, 4), 2, blocks);
    build.foe(3.0, 3.0, self.top, E1M5_FOES.pick(dice, self.danger), 0.0);
    build.foe(
        float(self.long) - 3.0,
        3.0,
        0,
        E1M5_FOES.pick(dice, self.danger),
        90.0,
        patrol=[[float(self.long) - 3.0, 3.0], [3.0, 3.0]],
    );
    build.supply(3.0, float(side) - 2.0, self.landing, "item_health");
}

impl SpikeBridge.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Spike bridge";
    self.source = E1M5;
    self.district = level_district(E1M5);
    self.long = dice.between(30, 36);
    self.quay = dice.between(6, 7);
    self.canal = dice.between(9, 11);
    self.far_quay = dice.between(7, 8);
    self.wide = 1 + self.quay + self.canal + self.far_quay + 1;
    self.tall = dice.between(18, 20);
    self.ridden = dice.chance(0.5);
    self.cross_x = dice.between(self.long // 2 - 3, self.long // 2 + 3);
    self.long = max(self.long, self.cross_x + 17);
    self.low = -12;
    self.high = self.tall + 1;
    q1 = 1 + self.quay + self.canal;
    self.enter = Port(face=2, along=float(1 + self.quay // 2), floor=0);
    self.leaves = [
        Port(face=0, along=float(q1 + 2), floor=0),
        Port(face=1, along=float(self.long - 12), floor=0),
        Port(face=0, along=float(self.wide - 3), floor=9),
    ];
    visitor.place(self);
}

impl SpikeBridge.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    hall = build.room(1, 1, 0, self.long - 1, self.wide - 1, self.tall, variant=dice.below(3));
    build.level(hall, 9);
    q0 = 1 + self.quay;
    q1 = q0 + self.canal;
    cross = self.cross_x;
    build.pool(1, q0, -6, self.long - 1, q1, 0, 2, False, False);
    stair(build, 3, q0 + 5, -6, 3, 6, 2);
    stair(build, self.long - 6, q1 - 6, -6, 1, 6, 2);
    sump(build, 8, q0 + 2, -11, -6, 2);
    sump(build, self.long - 11, q1 - 4, -11, -6, 2);
    build.room(cross - 6, q0 - 2, -6, cross - 4, q0, -3);
    flood(build, cross - 6, q0 - 2, -6, cross - 4, q0, -3);
    build.secret(float(cross - 6), float(q0 - 2), -6.0, float(cross - 4), float(q0), -3.0);
    build.supply(float(cross) - 5.0, float(q0) - 1.0, -6, "item_armor1");
    build.train(
        [3.0, 3.0, 1.0],
        [[float(cross), float(q0), -1.0], [float(cross), float(q1 - 3), -1.0]],
        150.0,
        1.0,
    );
    lanes = [cross];
    if not self.ridden {
        other = cross + 6;
        lanes.append(other);
        shot = build.push(float(self.long - 1), float(q0 + self.canal // 2) + 0.5, 12.0, 2, True);
        shot +>:Fires:+> build.drawn(float(other), float(q0), float(other + 3), float(q1), 0, 7);
        build.touch(1.0, 1.0, 0.0, 4.0, float(q0), 6.0, True, "Shoot the button down the canal");
    }
    for lane in lanes {
        for across in range(3) {
            build.keep(hall, lane + across, q0 - 1, 0);
            build.keep(hall, lane + across, q1, 0);
        }
    }
    crossing = build.touch(
        float(cross - 1), float(q0), -3.0, float(cross + 4), float(q1), 6.0, False
    );
    spike_wall(build, crossing, 1, q0 + 1, q1, 1.5, 3, True, 0);
    spike_wall(build, crossing, self.long - 1, q0 + 2, q1, 1.5, 3, True, 2);
    balcony_x = self.long - 16;
    slab(build, balcony_x, self.wide - 5, self.long - 1, self.wide - 1, 9);
    lift(build, balcony_x - 3, self.wide - 4, balcony_x, self.wide - 1, 0, 9);
    keep_box(build, hall, balcony_x - 4, self.wide - 5, balcony_x + 1, self.wide - 1, 9);
    keep_box(build, hall, balcony_x - 4, self.wide - 5, balcony_x, self.wide - 1, 0);
    build.doorway(hall, self.enter);
    for port in self.taken {
        build.doorway(hall, port);
    }
    landed = build.touch(float(cross - 2), float(q1), 0.0, float(cross + 5), float(q1 + 2), 6.0);
    archers = build.waiting();
    landed +>:Fires:+> archers;
    landed +>:Fires:+> build.summon(
        2,
        2,
        -10,
        E1M5_FOES.pick(dice, self.danger, True),
        float(cross) + 1.5,
        float(q0) - 2.5,
        0,
        0.0,
    );
    for index in range(dice.between(2, 3)) {
        build.foe(
            float(self.long) - 3.5 - float(index) * 4.0,
            float(self.wide) - 3.0,
            9,
            E1M5_FOES.pick(dice, self.danger, index == 0),
            270.0,
            waits=archers,
        );
    }
    for index in range(dice.between(1, 2)) {
        build.foe(
            float(cross) - 4.5 - float(index) * 4.0,
            float(q1) + 3.5,
            0,
            E1M5_FOES.pick(dice, self.danger),
            0.0,
        );
    }
    build.foe(
        3.5, 2.5, 0, "monster_knight", 0.0, patrol=[[3.5, 2.5], [float(self.long) - 3.5, 2.5]]
    );
    if dice.chance(0.5) {
        build.foe(float(self.long // 3), float(q0 + self.canal // 2), -5, "monster_fish", 0.0);
    }
    build.supply(2.5, float(q1) + 2.5, 0, "item_health");
    build.supply(float(self.long) - 2.5, float(self.wide) - 2.5, 9, "item_rockets");
}

impl FloodedCrypt.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Flooded crypt";
    self.source = E1M5;
    self.district = level_district(E1M5);
    self.near = dice.between(6, 7);
    self.span = dice.between(12, 15);
    self.far_side = dice.between(9, 10);
    self.wide = dice.between(18, 22);
    self.tall = dice.between(26, 30);
    self.catwalk = dice.chance(0.6);
    self.long = 1 + self.near + self.span + self.far_side + 1;
    self.low = -14;
    self.high = self.tall + 1;
    mid = self.wide // 2;
    land = 1 + self.near + self.span;
    self.enter = Port(face=2, along=float(dice.between(mid + 5, self.wide - 3)), floor=0);
    self.leaves = [
        Port(face=0, along=float(dice.between(3, mid - 3)), floor=0),
        Port(face=3, along=float(land + 3), floor=0),
        Port(face=0, along=float(self.wide - 3), floor=12),
    ];
    visitor.place(self);
}

impl FloodedCrypt.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    mid = self.wide // 2;
    crypt = build.room(1, 1, 0, self.long - 1, self.wide - 1, self.tall, variant=dice.below(3));
    build.level(crypt, 7);
    build.level(crypt, 12);
    cut = 1 + self.near;
    land = cut + self.span;
    build.pool(cut, 1, -7, land, self.wide - 1, 0, 2, False, False);
    for step in range(7) {
        build.solid(cut + step, 1, -7, cut + step + 1, 3, -step);
        build.solid(land - 1 - step, self.wide - 3, -7, land - step, self.wide - 1, -step);
    }
    sump(build, cut + 4, mid, -13, -7, 3);
    sump(build, land - 7, mid - 4, -13, -7, 3);
    for x in range(cut + 3, land - 2, 4) {
        build.solid(x, 4, -7, x + 1, 5, self.tall);
    }
    raft = self.wide - 7;
    build.train(
        [3.0, 3.0, 1.0],
        [[float(cut), float(raft), -1.0], [float(land - 3), float(raft), -1.0]],
        120.0,
        2.0,
    );
    for across in range(3) {
        build.keep(crypt, cut - 1, raft + across, 0);
        build.keep(crypt, land, raft + across, 0);
    }
    if self.catwalk {
        lift(build, 2, mid - 1, 5, mid + 2, 0, 7);
        keep_box(build, crypt, 1, mid - 2, 6, mid + 3, 0);
        slab(build, 5, mid - 1, land + 2, mid + 2, 7);
        keep_box(build, crypt, 1, mid - 2, 7, mid + 3, 7);
        keep_box(build, crypt, land + 1, mid - 2, land + 2, mid + 3, 7);
        halfway = build.touch(
            float(cut + self.span // 2 - 1),
            float(mid - 1),
            7.0,
            float(cut + self.span // 2 + 2),
            float(mid + 2),
            13.0,
        );
        for index in range(2) {
            halfway +>:Fires:+> build.summon(
                2 + index * 0,
                2 + index * 5,
                -9,
                "monster_wizard",
                float(cut + 3 + index * 6) + 0.5,
                float(mid) + 3.5,
                8,
                0.0,
            );
        }
    } else {
        for x in range(cut + 1, land - 2, 4) {
            build.solid(x, mid - 1, -7, x + 2, mid + 1, 0);
            keep_ring(build, crypt, x, mid - 1, x + 2, mid + 1, 0);
        }
    }
    slab(build, self.long - 5, 1, self.long - 1, self.wide - 1, 12);
    lift(build, self.long - 8, self.wide - 5, self.long - 5, self.wide - 1, 0, 12);
    keep_box(build, crypt, self.long - 9, self.wide - 6, self.long - 4, self.wide - 1, 12);
    keep_box(build, crypt, self.long - 9, self.wide - 6, self.long - 4, self.wide - 1, 0);
    build.doorway(crypt, self.enter);
    for port in self.taken {
        build.doorway(crypt, port);
    }
    out = build.touch(float(land - 2), 1.0, -2.0, float(land + 2), float(self.wide - 1), 6.0);
    guards = build.waiting();
    out +>:Fires:+> guards;
    for index in range(dice.between(2, 3)) {
        build.foe(
            float(self.long) - 6.5,
            3.5 + float(index) * 3.0,
            0,
            E1M5_FOES.pick(dice, self.danger, index == 0),
            180.0,
            waits=guards,
        );
    }
    build.foe(
        float(self.long) - 2.5,
        3.5,
        12,
        E1M5_FOES.pick(dice, self.danger, True),
        180.0,
        waits=guards,
    );
    for index in range(dice.between(1, 2)) {
        build.foe(float(cut + 3 + index * 5) + 0.5, float(mid) + 3.5, -6, "monster_fish", 0.0);
    }
    build.foe(2.5, 2.5, 0, "monster_knight", 90.0, patrol=[[2.5, 2.5], [2.5, float(mid) - 3.5]]);
    build.foe(
        float(self.long) - 2.5,
        float(self.wide) - 6.5,
        12,
        "monster_knight",
        270.0,
        patrol=[[float(self.long) - 2.5, float(self.wide) - 6.5], [float(self.long) - 2.5, 2.5]],
    );
    build.supply(2.5, float(self.wide) - 2.5, 0, "item_health");
    build.supply(float(self.long) - 2.5, float(self.wide) - 2.5, 12, "item_rockets");
}

impl ShamblerVault.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Shambler vault";
    self.source = E1M5;
    self.district = level_district(E1M5);
    self.long = dice.between(32, 35);
    self.hw = dice.between(14, 16);
    self.wide = self.hw + 8;
    self.tall = dice.between(18, 20);
    self.plinth = dice.chance(0.5);
    self.low = -11;
    self.high = self.tall + 1;
    mid = (5 + self.wide - 5) // 2;
    self.enter = Port(face=2, along=float(mid), floor=0);
    self.leaves = [
        Port(face=0, along=float(mid - 2), floor=0),
        Port(face=0, along=float(mid + 3), floor=0),
    ];
    visitor.place(self);
}

impl ShamblerVault.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    y0 = 5;
    y1 = self.wide - 5;
    mid = (y0 + y1) // 2;
    door_x = self.long - 7;
    hall = build.room(1, y0, 0, door_x, y1, self.tall, variant=dice.below(3));
    chamber = build.room(door_x + 1, y0, 0, self.long - 1, y1, 12, variant=dice.below(3));
    build.level(hall, 7);
    build.widen(chamber, door_x, mid - 2, 0, door_x + 1, mid + 2, 8);
    door = build.opened(float(door_x), float(mid - 2), 0.0, float(door_x + 1), float(mid + 2), 8.0);
    for (at, line) in [(y0, y0 + 3), (y1 - 4, y1 - 4)] {
        stair(build, 4, at, 0, 0, 7, 4);
        slab(build, 11, at, door_x, at + 4, 7);
        arcade(build, line, 18, door_x - 1, 0, 6, 4, False);
        keep_box(build, hall, 9, at, 12, at + 4, 7);
    }
    stash(build, y0 + 4, 8, 0, 3, "item_artifact_super_damage");
    build.pool(12, y0, -4, 17, y1, 0, 2, False, True, True);
    build.solid(12, mid - 2, -4, 17, mid + 2, 0);
    keep_box(build, hall, 11, mid - 2, 18, mid + 2, 0);
    sump(build, 15, mid - 5, -9, -4, 2);
    if self.plinth {
        px = door_x - 6;
        build.solid(px, mid - 1, 0, px + 3, mid + 2, 2);
        build.solid(px - 1, mid - 1, 0, px, mid + 2, 1);
        build.solid(px + 1, mid, 2, px + 2, mid + 1, 4);
        press = build.push(float(px + 2), float(mid) + 0.5, 2.5, 0);
    } else {
        slab(build, door_x - 3, y0 + 4, door_x, y1 - 4, 7);
        keep_box(build, hall, door_x - 3, y0 + 3, door_x, y0 + 5, 7);
        keep_box(build, hall, door_x - 3, y1 - 5, door_x, y1 - 3, 7);
        press = build.push(float(door_x), float(mid) + 0.5, 8.2, 2);
    }
    press +>:Fires:+> door;
    blocks = [
        [door_x - 10, mid - 3, door_x + 1, mid + 4],
        [18, mid + 2, door_x, mid + 5],
        [0, mid - 3, 19, mid + 3],
    ];
    low_rocks(build, dice, 18, y0 + 5, door_x - 1, y1 - 5, 0, dice.between(2, 4), 2, blocks);
    starts = [x for x in [19, 24] if x + 3 <= door_x - 1];
    closets(
        build,
        press,
        y0,
        starts,
        0,
        3,
        [e1m5_worst(dice, self.danger), E1M5_FOES.pick(dice, self.danger, True)],
    );
    closets(
        build,
        press,
        y1,
        starts[:2],
        0,
        1,
        [E1M5_FOES.pick(dice, self.danger, True), e1m5_worst(dice, self.danger)],
    );
    press +>:Fires:+> build.summon(
        4, mid - 1, -8, E1M5_FOES.pick(dice, self.danger, True), 9.5, float(mid) + 0.5, 0, 0.0
    );
    build.doorway(hall, self.enter);
    for port in self.taken {
        build.doorway(chamber, port);
    }
    crossing = build.touch(12.0, float(mid - 2), 0.0, 17.0, float(mid + 2), 6.0);
    archers = build.waiting();
    crossing +>:Fires:+> archers;
    build.foe(
        float(door_x) - 2.5,
        float(y0) + 2.0,
        7,
        E1M5_FOES.pick(dice, self.danger, True),
        180.0,
        waits=archers,
    );
    build.foe(
        float(door_x) - 2.5,
        float(y1) - 2.0,
        7,
        E1M5_FOES.pick(dice, self.danger),
        180.0,
        waits=archers,
    );
    build.foe(
        19.5,
        float(mid) + 3.5,
        0,
        "monster_knight",
        0.0,
        patrol=[[19.5, float(mid) + 3.5], [float(door_x) - 2.5, float(mid) + 3.5]],
    );
    build.foe(
        12.5,
        float(y0) + 2.0,
        7,
        "monster_army",
        0.0,
        patrol=[[12.5, float(y0) + 2.0], [float(door_x) - 4.5, float(y0) + 2.0]],
    );
    inside = build.waiting();
    press +>:Fires:+> inside;
    for index in range(dice.between(2, 3)) {
        build.foe(
            float(self.long) - 2.5,
            float(y0) + 2.5 + float(index) * 3.0,
            0,
            E1M5_FOES.pick(dice, self.danger, index == 0),
            180.0,
            waits=inside,
        );
    }
    build.supply(2.5, float(mid) + 3.5, 0, "item_health");
    build.supply(float(self.long) - 2.5, float(y1) - 2.5, 0, "item_rockets");
}

impl PortcullisGate.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Portcullis gate" + (" (" + self.key[4:] + " door)" if self.key else "");
    self.source = E1M5;
    self.district = level_district(E1M5);
    self.long = dice.between(34, 38);
    self.wide = dice.between(16, 18);
    self.tall = dice.between(30, 34);
    self.shot = dice.chance(0.5);
    self.gate_x = dice.between(14, 16);
    self.low = -12;
    self.high = self.tall + 1;
    self.enter = Port(face=2, along=float(self.wide // 2), floor=0);
    self.leaves = [];
    visitor.place(self);
}

impl PortcullisGate.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    mid = self.wide // 2;
    g = self.gate_x;
    hall = build.room(1, 1, 0, g, self.wide - 1, 20, variant=dice.below(3));
    outside = build.room(g + 1, 1, 0, self.long - 1, self.wide - 1, self.tall, sky=True);
    build.level(hall, 7);
    build.doorway(hall, self.enter);
    for at in [1, self.wide - 4] {
        stair(build, 4, at, 0, 0, 7, 3);
        slab(build, 11, at, g, at + 3, 7);
        keep_box(build, hall, 9, at, 12, at + 3, 7);
    }
    build.widen(outside, g, mid - 2, 0, g + 1, mid + 2, 9);
    near = build.touch(float(g - 3), float(mid - 2), 0.0, float(g), float(mid + 2), 6.0);
    if self.key {
        build.rising_door(
            float(g),
            float(mid - 2),
            0.0,
            float(g + 1),
            float(mid + 2),
            9.0,
            {"key": self.key, "wait": "-1"},
        );
    } else {
        near +>:Fires:+> build.opened(
            float(g), float(mid - 2), 0.0, float(g + 1), float(mid + 2), 9.0
        );
    }
    moat_x = g + 4;
    far_x = moat_x + 8;
    build.pool(moat_x, 1, -6, far_x, self.wide - 1, 0, 2, False, False);
    for step in range(6) {
        build.solid(moat_x + step, 1, -6, moat_x + step + 1, 3, -step);
        build.solid(far_x - 1 - step, self.wide - 3, -6, far_x - step, self.wide - 1, -step);
    }
    sump(build, moat_x + 2, 4, -11, -6, 2);
    bridge = build.drawn(float(moat_x), float(mid - 2), float(far_x), float(mid + 2), 0, 7);
    for y in range(mid - 2, mid + 2) {
        build.keep(outside, moat_x - 1, y, 0);
        build.keep(outside, far_x, y, 0);
    }
    if self.shot {
        press = build.push(float(self.long - 1), float(mid) + 3.5, 4.0, 2, True);
        build.touch(
            float(g + 1),
            1.0,
            0.0,
            float(moat_x),
            float(self.wide - 1),
            6.0,
            True,
            "Shoot the button across the moat",
        );
    } else {
        press = build.push(float(g + 1), float(mid) + 3.5, 1.2, 0);
    }
    press +>:Fires:+> bridge;
    build.solid(far_x + 4, 2, 0, self.long - 1, self.wide - 2, 1);
    build.solid(far_x + 5, 2, 1, self.long - 1, self.wide - 2, 2);
    build.way_out(float(self.long) - 4.0, float(mid), 2);
    build.solid(1, 1, 0, 4, 4, self.tall);
    build.room(1, 1, 0, 3, 3, 4);
    build.secret_door(1.0, 3.0, 0.0, 3.0, 4.0, 4.0, 3);
    build.secret(1.0, 1.0, 0.0, 3.0, 3.0, 3.0);
    build.teleporter(2.0, 2.0, 0, float(far_x) + 2.5, float(mid) + 0.5, 0, 0.0);
    guards = build.waiting();
    near +>:Fires:+> guards;
    near +>:Fires:+> build.summon(
        6, mid - 1, -9, E1M5_FOES.pick(dice, self.danger, True), 4.5, float(mid) + 0.5, 0, 0.0
    );
    build.foe(float(g) - 2.5, 2.5, 7, E1M5_FOES.pick(dice, self.danger, True), 180.0, waits=guards);
    build.foe(
        float(g) - 2.5,
        float(self.wide) - 2.5,
        7,
        E1M5_FOES.pick(dice, self.danger, True),
        180.0,
        waits=guards,
    );
    for index in range(dice.between(2, 3)) {
        build.foe(
            float(g) - 4.5, 5.5 + float(index) * 2.5, 0, E1M5_FOES.pick(dice, self.danger), 180.0
        );
    }
    for index in range(dice.between(1, 2)) {
        build.foe(
            float(self.long) - 6.5,
            3.5 + float(index) * 5.0,
            2,
            E1M5_FOES.pick(dice, self.danger, True),
            180.0,
        );
    }
    build.foe(
        float(far_x) + 2.5,
        3.5,
        0,
        "monster_knight",
        90.0,
        patrol=[[float(far_x) + 2.5, 3.5], [float(far_x) + 2.5, float(self.wide) - 3.5]],
    );
    build.supply(2.5, float(self.wide) - 2.5, 0, "item_health");
}

impl make_e1m5(name: str, key: str) -> Prefab {
    if name == "courtyard" {
        return KeepCourtyard();
    }
    if name == "battlements" {
        return Battlements();
    }
    if name == "throne" {
        return ThroneKeep();
    }
    if name == "tower" {
        return KeyTower(key=key or "key_gold");
    }
    if name == "spikes" {
        return SpikeBridge();
    }
    if name == "crypt" {
        return FloodedCrypt();
    }
    if name == "vault" {
        return ShamblerVault();
    }
    return PortcullisGate(key=key);
}
