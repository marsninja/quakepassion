impl PrisonApproach.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Prison approach";
    self.source = JAIL1;
    self.district = level_district(JAIL1);
    self.plateau = dice.between(6, 8);
    self.blocks = dice.between(9, 11);
    self.wide = dice.between(22, 25);
    self.rows = (self.wide - 2) // 3;
    self.wall = dice.between(10, 12);
    self.drawbridge = dice.chance(0.45);
    self.long = 1 + 2 * self.blocks + 7 + 9 + 5 + 1;
    self.tall = self.plateau + self.wall + 20;
    self.low = self.plateau - 31;
    self.high = self.tall + 1;
    lane = self.rows // 2;
    self.heights = [];
    for row in range(self.rows) {
        line: list[int] = [];
        offset = 0;
        last = 0;
        for block in range(self.blocks) {
            rise = int(round(float(self.plateau) * float(block) / float(self.blocks - 1)));
            if row != lane and 0 < block < self.blocks - 1 {
                room = min(3, block, self.blocks - 1 - block);
                choices = [
                    step
                    for step in [-2, -1, 0, 1, 2]
                    if abs(offset + step) <= room and abs(max(0, rise + offset + step) - last) <= 2
                ];
                offset += choices[dice.below(len(choices))] if choices else 0;
            } else {
                offset = 0;
            }
            last = max(0, rise + offset);
            line.append(last);
        }
        self.heights.append(line);
    }
    tx = 1 + 2 * self.blocks;
    middle = float(self.wide // 2);
    self.enter = Port(face=2, along=middle, floor=0);
    self.leaves = [
        Port(face=0, along=middle, floor=self.plateau),
        Port(face=1, along=float(tx + 3), floor=self.plateau),
        Port(face=3, along=float(tx + 3), floor=self.plateau),
    ];
    visitor.place(self);
}

impl PrisonApproach.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    middle = self.wide // 2;
    top = self.plateau;
    ground = build.room(
        1, 1, 0, self.long - 1, self.wide - 1, self.tall, variant=dice.below(3), sky=True
    );
    build.level(ground, top);
    for row in range(self.rows) {
        y0 = 1 + row * 3;
        y1 = y0 + 3 if row < self.rows - 1 else self.wide - 1;
        for block in range(self.blocks) {
            height = self.heights[row][block];
            if height > 0 {
                build.solid(1 + block * 2, y0, 0, 3 + block * 2, y1, height);
            }
        }
    }
    tx = 1 + 2 * self.blocks;
    mx = tx + 7;
    wx = mx + 9;
    build.solid(tx, 1, 0, mx, self.wide - 1, top);
    dm = min(14, middle - 3);
    build.pool(mx, 1, top - dm, wx, self.wide - 1, top, 2, False, True, True);
    build.solid(wx, 1, 0, self.long - 1, self.wide - 1, top + self.wall);
    build.widen(ground, wx, middle - 2, top, self.long - 1, middle + 2, top + 8);
    for y in range(2, self.wide - 2, 2) {
        build.solid(wx, y, top + self.wall, wx + 1, y + 1, top + self.wall + 2);
    }
    if self.drawbridge {
        bridge = build.drawn(
            float(mx), float(middle - 2), float(wx), float(middle + 2), top, dm + 2
        );
        post_button(build, mx - 1, middle + 3, top, 2) +>:Fires:+> bridge;
        build.touch(
            float(mx - 3),
            float(middle - 2),
            float(top),
            float(mx - 1),
            float(middle + 2),
            float(top + 6),
            True,
            "The drawbridge is worked from the post",
        );
    } else {
        build.solid(mx, middle - 2, top - 1, wx, middle + 2, top);
    }
    for y in range(middle - 2, middle + 2) {
        build.keep(ground, mx - 1, y, top);
        build.keep(ground, wx, y, top);
    }
    build.room(wx, 3, top - dm, wx + 2, 6, top - dm + 3);
    for z in range(top - dm, top - dm + 3) {
        for y in range(3, 6) {
            for x in range(wx, wx + 2) {
                build.liquid(x, y, z, 2);
            }
        }
    }
    build.secret(float(wx), 3.0, float(top - dm), float(wx + 2), 6.0, float(top - dm + 2));
    build.supply(float(wx) + 1.0, 4.5, top - dm, Q2_ARMOR, "q2");
    build.doorway(ground, self.enter);
    for port in self.taken {
        build.doorway(ground, port);
    }
    lane_y = float(1 + (self.rows // 2) * 3) + 1.5;
    build.start(2.5, lane_y, 0, 0.0);
    build.supply(2.5, lane_y - 2.0, 0, "ammo_shells", "q2");
    build.touch(1.0, 1.0, 0.0, 4.0, float(self.wide - 1), 8.0) +>:Fires:+> build.objective(
        "Penetrate the outer jail defenses"
    );
    half = 1 + (self.blocks // 2) * 2;
    halfway = build.touch(
        float(half), 1.0, 0.0, float(half + 1), float(self.wide - 1), float(top + 8)
    );
    guards(
        build,
        halfway,
        [[float(tx) + 1.5, 3.5], [float(tx) + 2.5, float(self.wide) - 3.5]],
        top,
        JAIL1_FOES.squad(dice, self.danger, 2, True),
        180.0,
    );
    charges(
        build,
        halfway,
        [
            [float(mx) + 3.5, 3.5, float(top)],
            [float(mx) + 3.5, float(self.wide) - 4.5, float(top)],
            [float(tx) - 1.5, float(middle) + 4.5, float(top) + 1.0],
        ],
        0.7,
    );
    for index in range(dice.between(2, 3)) {
        build.foe(
            float(wx) + 2.5,
            3.5 + float(index) * 6.0,
            top + self.wall,
            JAIL1_FOES.pick(dice, self.danger),
            180.0,
        );
    }
    build.foe(
        float(tx) + 1.5,
        5.5,
        top,
        "monster_infantry",
        90.0,
        patrol=[[float(tx) + 1.5, 5.5], [float(tx) + 1.5, float(self.wide) - 5.5]],
    );
    for index in range(dice.between(1, 2)) {
        block = 1 + index * 2;
        row = 0 if index == 0 else self.rows - 1;
        build.foe(
            float(2 + block * 2),
            float(2 + row * 3) + 0.5,
            self.heights[row][block],
            JAIL1_FOES.pick(dice, self.danger),
            180.0,
        );
    }
    build.supply(float(tx) + 2.5, float(middle) + 3.5, top, Q2_HEALTH, "q2");
}

impl SecurityGrid.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Security grid";
    self.source = JAIL1;
    self.district = level_district(JAIL1);
    self.long = dice.between(28, 32);
    self.wide = dice.between(17, 19);
    self.gates = dice.between(2, 3);
    self.shot = dice.chance(0.4);
    self.tall = self.booth + 7;
    self.low = -1;
    self.high = self.tall + 1;
    middle = float(self.wide // 2 - 1);
    self.enter = Port(face=2, along=middle, floor=0);
    self.leaves = [
        Port(face=0, along=middle, floor=0),
        Port(face=0, along=middle, floor=self.booth),
        Port(face=3, along=6.0, floor=0),
    ];
    visitor.place(self);
}

impl SecurityGrid.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    middle = self.wide // 2 - 1;
    hall = build.room(1, 1, 0, self.long - 1, self.wide - 1, self.tall, variant=dice.below(3));
    build.level(hall, self.booth);
    stair(build, 2, self.wide - 4, 0, 0, self.booth, 3);
    bx = self.long - 7;
    build.solid(self.booth + 2, self.wide - 4, self.booth - 1, bx, self.wide - 1, self.booth);
    build.solid(bx, 1, self.booth - 1, self.long - 1, self.wide - 1, self.booth);
    build.solid(bx, 1, self.booth, bx + 1, self.wide - 1, self.tall);
    build.widen(hall, bx, self.wide - 4, self.booth, bx + 1, self.wide - 1, self.booth + 6);
    build.widen(hall, bx, middle - 2, self.booth + 2, bx + 1, middle + 2, self.booth + 5);
    span = bx - 14;
    xs: list[float] = [];
    generators: list[Cue] = [];
    for gate in range(self.gates) {
        x = 12 + (span * gate) // max(1, self.gates - 1) if self.gates > 1 else 12 + span // 2;
        xs.append(float(x) + 0.5);
        generators.append(build.breakable(float(x + 1), 1.0, 0.0, float(x + 3), 3.0, 3.0, 40));
    }
    beams = laser_grid(build, xs, 1.2, 0, [1.0, 2.5, 4.0]);
    for grid_x in xs {
        build.touch(
            grid_x - 2.5,
            1.0,
            0.0,
            grid_x - 1.5,
            float(self.wide - 4),
            6.0,
            True,
            "Security grid active",
        );
    }
    if self.shot {
        press = build.push(float(bx), float(middle) - 4.5, float(self.booth) + 2.0, 2, True);
    } else {
        press = build.push(float(self.long) - 4.5, 1.0, float(self.booth) + 1.5, 1);
    }
    for beam in beams {
        press +>:Fires:+> beam;
    }
    for generator in generators {
        press +>:Fires:+> generator;
    }
    charges(build, press, [[x + 2.0, 2.0, 2.0] for x in xs], 0.4);
    press +>:Fires:+> build.objective("Security grid destroyed");
    guards(
        build,
        press,
        [[float(bx) - 2.5, float(middle) + 2.5], [float(bx) + 2.5, 3.5]],
        0,
        JAIL1_FOES.squad(dice, self.danger, 2, True),
        180.0,
    );
    build.doorway(hall, self.enter);
    for port in self.taken {
        build.doorway(hall, port);
    }
    auto_shutters(build, dice, self, self.taken, 0.5);
    build.foe(
        float(self.booth) + 3.5,
        float(self.wide) - 2.5,
        self.booth,
        "monster_infantry",
        0.0,
        patrol=[
            [float(self.booth) + 3.5, float(self.wide) - 2.5],
            [float(bx) - 1.5, float(self.wide) - 2.5],
        ],
    );
    for index in range(dice.between(2, 3)) {
        build.foe(
            float(bx) + 2.5 + float(index) * 1.5,
            float(middle) + 3.5 - float(index) * 4.0,
            self.booth,
            JAIL1_FOES.pick(dice, self.danger, index == 0),
            180.0,
        );
    }
    build.foe(
        float(self.long) - 3.5, float(middle) + 0.5, 0, JAIL1_FOES.pick(dice, self.danger), 180.0
    );
    build.supply(2.5, 2.5, 0, Q2_HEALTH, "q2");
    build.supply(float(self.long) - 2.5, float(self.wide) - 2.5, self.booth, "ammo_bullets", "q2");
    sparking(build, float(bx) - 0.2, float(middle) + 0.5, float(self.booth) - 2.0, 2, 3.5);
}

impl Gatehouse.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Gatehouse";
    self.source = JAIL1;
    self.district = level_district(JAIL1);
    self.long = dice.between(24, 27);
    self.wide = dice.between(18, 20);
    self.balcony = dice.between(9, 10);
    self.north = dice.chance(0.5);
    self.by_lift = dice.chance(0.35);
    self.second = dice.chance(0.6);
    self.tall = self.balcony + 8;
    self.low = -1;
    self.high = self.tall + 1;
    middle = float(self.wide // 2);
    self.enter = Port(face=2, along=middle, floor=0);
    self.leaves = [
        Port(face=0, along=middle, floor=0),
        Port(face=1, along=float(self.long - 3), floor=0),
        Port(face=3, along=float(self.long - 3), floor=0),
    ];
    visitor.place(self);
}

impl Gatehouse.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    middle = self.wide // 2;
    px = self.long - 7;
    room = build.room(1, 1, 0, px, self.wide - 1, self.tall, variant=dice.below(3));
    beyond = build.room(
        px + 1, 1, 0, self.long - 1, self.wide - 1, self.tall, variant=dice.below(3)
    );
    build.level(room, self.balcony);
    build.widen(beyond, px, middle - 3, 0, px + 1, middle + 3, 8);
    portcullis = build.opened(
        float(px), float(middle - 3), 0.0, float(px + 1), float(middle + 3), 8.0
    );
    y0 = self.wide - 4 if self.north else 1;
    y1 = y0 + 3;
    if self.by_lift {
        build.solid(1, y0, self.balcony - 1, px - 1 - self.balcony, y1, self.balcony);
        stair(build, px - 2, y0, 0, 2, self.balcony, 3);
        build.push(1.0, float(y0) + 1.5, float(self.balcony) + 1.3, 0) +>:Fires:+> portcullis;
    } else {
        build.solid(4 + self.balcony, y0, self.balcony - 1, px, y1, self.balcony);
        stair(build, 4, y0, 0, 0, self.balcony, 3);
        build.push(float(px), float(y0) + 1.5, float(self.balcony) + 1.3, 2) +>:Fires:+> portcullis;
    }
    build.touch(
        float(px - 3),
        float(middle - 3),
        0.0,
        float(px),
        float(middle + 3),
        6.0,
        True,
        "The portcullis is worked from the balcony",
    );
    come_up = build.touch(
        float(px - 5), float(middle - 3), 0.0, float(px - 3), float(middle + 3), 6.0
    );
    if self.second {
        z0 = self.wide - 4 if not self.north else 1;
        build.solid(8, z0, self.balcony - 1, px, z0 + 3, self.balcony);
        guards(
            build,
            come_up,
            [[float(px) - 2.5, float(z0) + 1.5], [float(px) - 7.5, float(z0) + 1.5]],
            self.balcony,
            JAIL1_FOES.squad(dice, self.danger, 2),
            180.0,
        );
    } else {
        guards(
            build,
            come_up,
            [[float(px) + 3.5, float(middle) + 3.5]],
            0,
            JAIL1_FOES.squad(dice, self.danger, 1, True),
            180.0,
        );
    }
    build.doorway(room, self.enter);
    for port in self.taken {
        build.doorway(beyond, port);
    }
    auto_shutters(build, dice, self, self.taken, 0.5);
    for index in range(dice.between(2, 3)) {
        build.foe(
            float(px) - 3.5 - float(index) * 3.0,
            float(middle) + (2.5 if index % 2 == 0 else -2.5),
            0,
            JAIL1_FOES.pick(dice, self.danger, index == 0),
            180.0,
        );
    }
    build.foe(
        4.5 if self.by_lift else float(px) - 2.5,
        float(y0) + 1.5,
        self.balcony,
        JAIL1_FOES.pick(dice, self.danger),
        180.0,
    );
    build.foe(
        float(px) + 3.0,
        float(middle) + 0.5,
        0,
        "monster_infantry",
        90.0,
        patrol=[[float(px) + 3.0, 3.5], [float(px) + 3.0, float(self.wide) - 3.5]],
    );
    build.supply(2.5, 2.5, 0, Q2_HEALTH, "q2");
    sparking(build, float(px) - 0.2, float(middle) + 4.0, 3.0, 2, 4.0);
}

impl GuardTowerYard.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Guard tower yard";
    self.source = JAIL1;
    self.district = level_district(JAIL1);
    self.long = dice.between(34, 36);
    self.wide = dice.between(25, 27);
    self.tower = dice.between(11, 12);
    self.by_lift = dice.chance(0.4);
    self.drawn_bridge = dice.chance(0.4);
    self.winch = dice.chance(0.65);
    self.tall = self.tower + 24;
    self.low = -8;
    self.high = self.tall + 1;
    middle = float(self.wide // 2);
    self.enter = Port(face=2, along=middle, floor=0);
    self.leaves = [
        Port(face=1, along=float(self.long // 2), floor=self.tower),
        Port(face=0, along=float(self.wide - 3), floor=self.tower),
        Port(face=3, along=float(self.long // 2), floor=0),
        Port(face=0, along=middle - 3.0, floor=0),
    ];
    visitor.place(self);
}

impl GuardTowerYard.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    cx = self.long // 2;
    cy = self.wide // 2;
    yard = build.room(
        1, 1, 0, self.long - 1, self.wide - 1, self.tall, variant=dice.below(3), sky=True
    );
    build.level(yard, self.tower);
    walk_y = self.wide - 5;
    build.solid(1, walk_y, self.tower - 1, self.long - 1, self.wide - 1, self.tower);
    for x in range(4, self.long - 4, 4) {
        build.solid(x, walk_y, 0, x + 1, walk_y + 1, self.tower - 1);
    }
    build.solid(self.long - 4, cy + 2, 0, self.long - 1, walk_y, self.tower);
    build.solid(cx - 3, cy - 3, 0, cx + 3, cy + 3, self.tower);
    if self.by_lift {
        post_button(build, cx - 5, cy - 4, 0, 3) +>:Fires:+> called_lift(
            build, cx - 6, cy - 3, cx - 3, cy, 0, self.tower
        );
        keep_row(build, yard, cx - 3, cy - 3, self.tower, 0, 3);
    } else {
        stair(build, cx - 3 - self.tower, cy - 3, 0, 0, self.tower, 3);
        keep_row(build, yard, cx - 3, cy - 3, self.tower, 0, 3);
    }
    if self.drawn_bridge {
        bridge = build.drawn(
            float(cx - 2), float(cy + 3), float(cx + 2), float(walk_y), self.tower, self.tower + 1
        );
        build.solid(cx + 2, cy + 2, self.tower, cx + 3, cy + 3, self.tower + 3);
        build.push(float(cx + 2), float(cy) + 2.5, float(self.tower) + 1.0, 2) +>:Fires:+> bridge;
    } else {
        build.solid(cx - 2, cy + 3, self.tower - 1, cx + 2, walk_y, self.tower);
    }
    keep_row(build, yard, cx - 2, cy + 2, self.tower, 1, 4);
    keep_row(build, yard, cx - 2, walk_y, self.tower, 1, 4);
    build.pool(cx + 5, 2, -6, self.long - 6, cy - 4, 0, 2, False, True, True);
    clear = [
        [cx + 4, 1, self.long - 5, cy - 3],
        [0, cy - 4, 5, cy + 4],
        [cx - 7 - self.tower, cy - 6, cx + 4, cy + 4],
        [cx - 4, 0, cx + 4, 5],
        [self.long - 6, cy - 6, self.long, cy],
        [cx - 4, walk_y - 3, cx + 4, walk_y],
        [0, walk_y - 2, self.long, walk_y],
    ];
    for index in range(dice.between(10, 16)) {
        x = dice.between(2, self.long - 7);
        y = dice.between(2, walk_y - 4);
        if apart([x, y, x + 2, y + 2], clear) {
            build.solid(x, y, 0, x + 2, y + 2, dice.between(1, 3));
            clear.append([x - 1, y - 1, x + 3, y + 3]);
        }
    }
    spaced_boulders(build, dice, 1, 1, self.long - 4, walk_y, 0, dice.between(4, 6), clear);
    build.doorway(yard, self.enter);
    for port in self.taken {
        build.doorway(yard, port);
    }
    low_ports = [port for port in self.taken if port.floor == 0];
    if self.winch {
        build.solid(cx + 1, cy - 3, self.tower, cx + 2, cy - 2, self.tower + 3);
        press = build.push(float(cx + 1), float(cy) - 2.5, float(self.tower) + 1.0, 2);
        for port in low_ports {
            press +>:Fires:+> shutter(build, self, port);
        }
        for port in low_ports {
            if port.face == 0 {
                build.touch(
                    float(self.long - 4),
                    float(cy - 6),
                    0.0,
                    float(self.long - 1),
                    float(cy),
                    6.0,
                    True,
                    "The gate is worked from the tower",
                );
            }
        }
    } else {
        auto_shutters(build, dice, self, low_ports, 0.7);
    }
    climb = build.touch(
        float(cx - 3 - self.tower), float(cy - 3), 0.0, float(cx - self.tower), float(cy), 6.0
    );
    guards(
        build,
        climb,
        [[float(cx) + 0.5, float(self.wide) - 3.0], [float(self.long) - 2.5, float(cy) + 4.5]],
        self.tower,
        JAIL1_FOES.squad(dice, self.danger, 2),
        270.0,
    );
    for index in range(dice.between(3, 4)) {
        build.foe(
            float(4 + index * 5) + 0.5,
            3.5 + float(index % 2) * 4.0,
            0,
            JAIL1_FOES.pick(dice, self.danger, index == 0),
            0.0,
        );
    }
    build.foe(
        float(cx) + 0.5,
        float(cy) + 0.5,
        self.tower,
        JAIL1_FOES.pick(dice, self.danger, True),
        180.0,
    );
    build.foe(
        3.5,
        float(self.wide) - 3.0,
        self.tower,
        "monster_infantry",
        0.0,
        patrol=[[3.5, float(self.wide) - 3.0], [float(self.long) - 3.5, float(self.wide) - 3.0]],
    );
    build.foe(float(cx) + 6.5, 4.5, 12, JAIL1_FOES.pick(dice, self.danger, False, True), 180.0);
    build.supply(float(cx) - 1.5, float(cy) + 1.5, self.tower, Q2_ARMOR, "q2");
    build.supply(float(self.long) - 3.5, 3.5, 0, Q2_HEALTH, "q2");
}

impl MoatTunnels.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Moat tunnels";
    self.source = JAIL1;
    self.district = level_district(JAIL1);
    self.long = dice.between(36, 38);
    self.wide = dice.between(19, 21);
    self.by_lift = dice.chance(0.45);
    self.grate = dice.chance(0.7);
    self.tall = self.post + 7;
    self.low = -16;
    self.high = self.tall + 1;
    cy = float(self.wide // 2);
    self.enter = Port(face=2, along=3.0, floor=0);
    self.leaves = [
        Port(face=0, along=cy, floor=0),
        Port(face=0, along=float(self.wide - 3), floor=self.post),
        Port(face=1, along=7.0, floor=0),
        Port(face=3, along=float(self.long - 3), floor=self.post),
    ];
    visitor.place(self);
}

impl MoatTunnels.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    cy = self.wide // 2;
    tunnel = build.room(1, 1, 0, self.long - 1, self.wide - 1, self.tall, variant=dice.below(3));
    build.level(tunnel, self.post);
    cx1 = self.long - 8;
    build.pool(4, cy - 3, -14, cx1, cy + 4, 0, 2);
    for bx in [19, cx1 - 4] {
        build.solid(bx, cy - 3, -1, bx + 3, cy + 4, 0);
        for x in range(bx, bx + 3) {
            build.keep(tunnel, x, cy - 4, 0);
            build.keep(tunnel, x, cy + 4, 0);
        }
    }
    build.room(13, cy + 4, -14, cx1 - 1, self.wide - 2, -3);
    for z in range(-14, -3) {
        for y in range(cy + 4, self.wide - 2) {
            for x in range(13, cx1 - 1) {
                build.liquid(x, y, z, 2);
            }
        }
    }
    build.supply(float(cx1) - 2.5, float(self.wide) - 3.5, -14, "ammo_cells", "q2");
    build.room(21, cy - 6, -14, 24, cy - 3, -11);
    for z in range(-14, -11) {
        for y in range(cy - 6, cy - 3) {
            for x in range(21, 24) {
                build.liquid(x, y, z, 2);
            }
        }
    }
    if self.grate {
        build.breakable(21.0, float(cy - 4), -14.0, 24.0, float(cy - 3), -11.0, 15);
    }
    build.secret(21.0, float(cy - 6), -14.0, 24.0, float(cy - 4), -12.0);
    build.supply(22.5, float(cy) - 5.5, -14, "ammo_rockets", "q2");
    gx = self.long - 8;
    build.solid(gx, 1, self.post - 1, self.long - 1, self.wide - 1, self.post);
    if self.by_lift {
        post_button(build, gx - 4, 4, 0, 1) +>:Fires:+> called_lift(
            build, gx - 3, 1, gx, 4, 0, self.post
        );
    } else {
        stair(build, gx - self.post, 1, 0, 0, self.post, 3);
    }
    keep_row(build, tunnel, gx, 1, self.post, 0, 3);
    build.doorway(tunnel, self.enter);
    for port in self.taken {
        build.doorway(tunnel, port);
    }
    auto_shutters(build, dice, self, self.taken, 0.6);
    crossing = build.touch(float(cx1 - 4), float(cy - 3), 0.0, float(cx1 - 1), float(cy + 4), 6.0);
    guards(
        build,
        crossing,
        [
            [float(self.long) - 3.5, float(cy) + 0.5],
            [float(self.long) - 3.5, float(self.wide) - 3.5],
        ],
        self.post,
        JAIL1_FOES.squad(dice, self.danger, 2, True),
        180.0,
    );
    build.foe(
        3.5, 2.5, 0, "monster_infantry", 0.0, patrol=[[3.5, 2.5], [float(self.long) - 21.5, 2.5]]
    );
    build.foe(
        float(cx1) - 2.5,
        float(self.wide) - 2.5,
        0,
        "monster_infantry",
        180.0,
        patrol=[[float(cx1) - 2.5, float(self.wide) - 2.5], [5.5, float(self.wide) - 2.5]],
    );
    build.foe(float(gx) + 1.5, float(cy) + 0.5, 0, JAIL1_FOES.pick(dice, self.danger), 180.0);
    build.supply(float(self.long) - 2.5, 2.5, self.post, Q2_HEALTH, "q2");
    sparking(build, 6.5, float(self.wide) - 1.2, 5.0, 3, 3.0);
    sparking(build, float(cx1) - 1.5, 1.2, 5.0, 1, 4.5);
}

impl WardenOffice.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Warden office (" + ("gold" if self.key == "key_gold" else "silver") + ")";
    self.source = JAIL1;
    self.district = level_district(JAIL1);
    self.long = dice.between(26, 29);
    self.wide = dice.between(24, 26);
    self.office = dice.between(7, 8);
    self.deep = dice.between(10, 12);
    self.by_lift = dice.chance(0.4);
    self.tall = self.office + 12;
    self.low = -self.deep - 1;
    self.high = self.tall + 1;
    self.enter = Port(face=2, along=7.0, floor=0);
    self.leaves = [];
    visitor.place(self);
}

impl WardenOffice.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    side = 4;
    lane = 7.0;
    hall = build.room(
        1, side + 1, 0, self.long - 1, self.wide - 1, self.tall, variant=dice.below(3)
    );
    build.level(hall, self.office);
    build.doorway(hall, self.enter);
    bx = self.long - 10;
    wy = side + 5;
    d = self.deep;
    build.pool(7, wy, -d, bx, self.wide - 1, 0, 2);
    oy = side + 3 + self.office;
    build.solid(bx, oy, self.office - 1, self.long - 1, self.wide - 1, self.office);
    if self.by_lift {
        post_button(build, bx + 4, oy - 4, 0, 1) +>:Fires:+> called_lift(
            build, bx + 1, oy - 3, bx + 4, oy, 0, self.office
        );
        keep_row(build, hall, bx + 1, oy, self.office, 1, 3);
    } else {
        stair(build, self.long - 4, side + 3, 0, 1, self.office, 3);
        keep_row(build, hall, self.long - 4, oy, self.office, 1, 3);
    }
    build.solid(bx + 2, self.wide - 3, self.office, self.long - 3, self.wide - 2, self.office + 2);
    taken = key_cue(build, self.key, float(bx) + 4.5, float(self.wide) - 4.5, self.office);
    closets(
        build,
        taken,
        [3, 9, 15] if dice.chance(0.5) else [4, 12],
        side,
        -1,
        0,
        JAIL1_FOES.squad(dice, self.danger, 3, True),
        90.0,
    );
    for x in [8.5, 14.5] {
        taken +>:Fires:+> laser(build, x, float(side) + 1.2, 2.0, 1, False);
    }
    taken +>:Fires:+> build.objective("The warden's key. The alarm is up");
    guards(
        build,
        taken,
        [[float(bx) + 2.5, float(side) + 2.5]],
        0,
        JAIL1_FOES.squad(dice, self.danger, 1),
        180.0,
    );
    build.foe(
        float(bx) + 2.5,
        float(self.wide) - 4.5,
        self.office,
        JAIL1_FOES.pick(dice, self.danger, True),
        0.0,
    );
    build.foe(4.5, lane, 0, "monster_infantry", 0.0, patrol=[[4.5, lane], [float(bx) + 2.5, lane]]);
    if self.danger > 0.3 {
        build.foe(float(bx) - 4.5, float(wy) + 4.5, 1 - d, "monster_flipper", 0.0);
    }
    build.supply(2.5, float(side) + 2.5, 0, Q2_HEALTH, "q2");
    build.supply(float(bx) - 2.5, float(self.wide) - 3.5, -d, Q2_ARMOR, "q2");
    sparking(build, float(self.long) - 1.2, lane, 3.0, 2, 5.0);
}

impl CellBlock.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Cell block" + (" (" + self.key[4:] + " door)" if self.key else "");
    self.source = JAIL1;
    self.district = level_district(JAIL1);
    self.long = dice.between(28, 31);
    self.wide = dice.between(22, 24);
    self.out_high = dice.chance(0.45);
    self.tall = self.gallery + 12;
    self.low = -1;
    self.high = self.tall + 1;
    self.enter = Port(face=2, along=float(self.wide // 2), floor=0);
    self.leaves = [];
    visitor.place(self);
}

impl CellBlock.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    middle = self.wide // 2;
    wall = 7;
    g = self.gallery;
    block = gate_pair(build, dice, self.enter, self.long, self.wide, wall, 0, self.tall, self.key);
    build.level(block, g);
    for south in [True, False] {
        y0 = 1 if south else self.wide - 7;
        build.solid(wall + 1, y0, g - 1, self.long - 1, y0 + 6, g);
        cell_y = 1 if south else self.wide - 4;
        for x in range(wall + 4, self.long - 1, 4) {
            build.solid(x, cell_y, 0, x + 1, cell_y + 3, g - 1);
            build.solid(x, cell_y, g, x + 1, cell_y + 3, g + 6);
        }
    }
    stair(build, wall + 3, 7, 0, 0, g, 3);
    mid = (wall + self.long) // 2;
    build.solid(mid, 7, g - 1, mid + 3, self.wide - 7, g);
    keep_row(build, block, mid, 6, g, 1, 3);
    keep_row(build, block, mid, self.wide - 7, g, 1, 3);
    if self.out_high {
        build.way_out(float(self.long) - 3.0, float(self.wide) - 4.0, g);
    } else {
        build.way_out(float(self.long) - 3.0, float(middle), 0);
    }
    on_bridge = build.touch(
        float(mid), 7.0, float(g), float(mid + 3), float(self.wide - 7), float(g + 6)
    );
    for (index, x) in enumerate(range(wall + 5, self.long - 4, 8)) {
        door = build.opened(float(x), 4.0, float(g), float(x + 3), 5.0, float(g + 6));
        on_bridge +>:Fires:+> door;
        build.solid(x - 1, 1, g, x, 4, g + 6);
        build.foe(float(x) + 1.5, 2.5, g, JAIL1_FOES.pick(dice, self.danger, index == 0), 90.0);
    }
    for index in range(dice.between(2, 3)) {
        build.foe(
            float(wall) - 3.5,
            2.5 + float(index) * 4.0,
            0,
            JAIL1_FOES.pick(dice, self.danger, index == 0),
            180.0,
        );
    }
    build.foe(
        float(wall) + 3.5,
        float(middle) + 0.5,
        0,
        "monster_infantry",
        0.0,
        patrol=[
            [float(wall) + 3.5, float(middle) + 0.5],
            [float(self.long) - 5.5, float(middle) + 0.5],
        ],
    );
    build.foe(
        float(self.long) - 4.5, float(self.wide) - 5.5, g, JAIL1_FOES.pick(dice, self.danger), 180.0
    );
    build.supply(2.5, 2.5, 0, Q2_HEALTH, "q2");
    sparking(build, float(self.long) - 1.2, float(middle) + 3.5, 3.0, 2, 4.0);
}

impl make_jail1(name: str, key: str) -> Prefab {
    if name == "approach" {
        return PrisonApproach();
    }
    if name == "grid" {
        return SecurityGrid();
    }
    if name == "gatehouse" {
        return Gatehouse();
    }
    if name == "tower" {
        return GuardTowerYard();
    }
    if name == "tunnels" {
        return MoatTunnels();
    }
    if name == "warden" {
        return WardenOffice(key=key or "key_silver");
    }
    return CellBlock(key=key);
}
