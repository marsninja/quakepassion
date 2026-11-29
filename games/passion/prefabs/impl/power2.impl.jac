impl ReactorLobby.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Reactor lobby";
    self.source = POWER2;
    self.district = level_district(POWER2);
    self.long = dice.between(31, 35);
    self.wide = dice.between(20, 24);
    self.balcony = dice.between(8, 9);
    self.tall = self.balcony + dice.between(9, 11);
    self.twin = dice.chance(0.5);
    self.pit = dice.chance(0.7);
    self.low = -5;
    self.high = self.tall + 16;
    cy = float(self.wide // 2);
    self.enter = Port(face=2, along=cy, floor=0);
    self.leaves = [
        Port(face=0, along=cy, floor=0),
        Port(face=0, along=cy, floor=self.balcony),
        Port(face=1, along=float(self.long - 4), floor=self.balcony),
        Port(face=3, along=6.0, floor=0),
    ];
    visitor.place(self);
}

impl ReactorLobby.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    cy = self.wide // 2;
    b = self.balcony;
    lobby = build.room(1, 1, 0, self.long - 1, self.wide - 1, self.tall, variant=dice.below(3));
    build.level(lobby, b);
    bx = self.long - 8;
    sunken(build, lobby, 5, 1, bx - b - 1, cy - 4, 0);
    build.solid(bx, 1, b - 1, self.long - 1, self.wide - 1, b);
    stair(build, bx - b, 1, 0, 0, b, 3);
    if self.twin {
        stair(build, bx - b, self.wide - 4, 0, 0, b, 3);
    }
    if self.pit {
        x0 = 9;
        x1 = bx - b - 2;
        if x1 - x0 >= 5 {
            build.pool(x0, cy - 3, -4, x1, cy + 4, 0, 3, False, True, True);
            hurting(build, float(x0), float(cy - 3), -4.0, float(x1), float(cy + 4), -1.0, 10);
            walk_x = (x0 + x1) // 2 - 1;
            build.solid(walk_x, cy - 3, -1, walk_x + 3, cy + 4, 1);
            keep_box(build, lobby, walk_x, cy - 4, walk_x + 3, cy + 5, 0);
        }
    }
    build.solid(6, self.wide - 5, 0, 10, self.wide - 1, 6);
    stash(build, self.wide - 5, 7, 0, False, -1, "item_pack");
    open_ways(build, lobby, self);
    fence: list[Cue] = [];
    for z in [1.0, 2.5] {
        fence.append(
            laser(
                build,
                float(self.long) - 4.5,
                1.1,
                z,
                float(self.long) - 4.5,
                float(self.wide) - 1.1,
                z,
            ),
        );
    }
    control = build.push(float(self.long) - 1.0, float(cy) + 4.5, float(b) + 1.2, 2);
    for beam in fence {
        control +>:Fires:+> beam;
    }
    build.touch(
        float(bx - 3),
        5.0,
        0.0,
        float(bx - 2),
        float(self.wide - 5),
        6.0,
        True,
        "The laser fence is switched from the balcony",
    );
    build.start(2.5, float(cy) + 0.5, 0, 0.0);
    build.supply(2.5, float(cy) - 1.5, 0, "ammo_shells", "q2");
    mission = build.touch(1.0, float(cy - 3), 0.0, 5.0, float(cy + 3), 8.0);
    mission +>:Fires:+> build.objective("Shut down the reactor");
    mission +>:Fires:+> build.objective(
        "Go to the Cooling Facility.\nLower coolant for reactor.", False
    );
    near = build.touch(float(bx - b - 2), 1.0, 0.0, float(bx - b), float(self.wide - 1), 6.0);
    squad(
        build,
        near,
        [
            [float(self.long) - 4.5, float(cy) - 3.5, float(b)],
            [float(self.long) - 3.5, float(cy) + 2.5, float(b)],
        ],
        [POWER2_FOES.pick(dice, self.danger), POWER2_FOES.pick(dice, self.danger, True)],
        180.0,
    );
    sparking(build, dice.uniform(3.0, 5.0), float(bx) + 0.5, 1.2, float(b) - 2.5, 1);
    above = build.touch(
        float(bx), 1.0, float(b), float(bx + 2), float(self.wide - 1), float(b + 6)
    );
    above +>:Fires:+> build.explosion(float(bx) + 1.0, float(self.wide) - 2.0, float(b) + 3.0);
    squad(build, above, [[float(bx) - 6.5, float(cy) + 0.5, float(b)]], ["monster_flyer"], 0.0);
    crate_pile(build, bx + 1, self.wide - 3, 0, 0, 1);
    for index in range(dice.between(2, 3)) {
        build.foe(
            float(bx - 4 - index * 3) + 0.5,
            float(cy) + (5.5 if index % 2 == 0 else -5.5),
            0,
            POWER2_FOES.pick(dice, self.danger),
            180.0,
        );
    }
    build.foe(
        float(bx) + 1.5,
        3.0,
        0,
        "monster_gunner",
        90.0,
        patrol=[[float(bx) + 1.5, 3.0], [float(bx) + 1.5, float(self.wide) - 6.0]],
    );
    build.supply(float(self.long) - 2.5, float(self.wide) - 2.5, b, Q2_HEALTH, "q2");
}

impl CoolantChannel.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Coolant channel";
    self.source = POWER2;
    self.district = level_district(POWER2);
    self.long = dice.between(30, 36);
    self.wide = dice.between(19, 22);
    self.gantry = dice.between(9, 10);
    self.tall = self.gantry + dice.between(16, 20);
    self.deep = 6;
    self.slime = dice.chance(0.5);
    self.bridge_x = dice.between(self.long // 2 - 3, self.long - 9);
    self.drawn_x = dice.between(8, self.bridge_x - 6)
        if dice.chance(0.6) and self.bridge_x - 6 >= 8
        else 0;
    self.low = -self.deep - 1;
    self.high = self.tall + 16;
    self.enter = Port(face=2, along=3.5, floor=0);
    self.leaves = [
        Port(face=0, along=3.5, floor=0),
        Port(face=0, along=float(self.wide) - 3.0, floor=self.gantry),
        Port(face=1, along=float(self.long - 8), floor=0),
        Port(face=3, along=float(self.long - 8), floor=0),
    ];
    visitor.place(self);
}

impl CoolantChannel.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    cy = self.wide // 2;
    g = self.gantry;
    hall = build.room(1, 1, 0, self.long - 1, self.wide - 1, self.tall, variant=dice.below(3));
    build.level(hall, g);
    sunken(build, hall, 12, cy + 4, self.long - 1, self.wide - 1, 0);
    sunken(build, hall, 8, 1, self.long - 11, cy - 4, 0);
    code = 3 if self.slime else 2;
    build.pool(1, cy - 3, -self.deep, self.long - 1, cy + 3, 0, code, False, True, True);
    if self.slime {
        hurting(
            build,
            1.0,
            float(cy - 3),
            float(-self.deep),
            float(self.long // 2),
            float(cy + 3),
            -1.0,
            8,
        );
        hurting(
            build,
            float(self.long // 2),
            float(cy - 3),
            float(-self.deep),
            float(self.long - 1),
            float(cy + 3),
            -1.0,
            8,
        );
    }
    build.solid(self.bridge_x, cy - 3, -1, self.bridge_x + 3, cy + 3, 1);
    keep_box(build, hall, self.bridge_x, cy - 4, self.bridge_x + 3, cy + 4, 0);
    if self.drawn_x > 0 {
        press = build.push(float(self.drawn_x) + 4.5, 1.0, 1.2, 1);
        press +>:Fires:+> build.drawn(
            float(self.drawn_x),
            float(cy - 3),
            float(self.drawn_x + 3),
            float(cy + 3),
            0,
            self.deep + 1,
        );
        keep_box(build, hall, self.drawn_x, cy - 4, self.drawn_x + 3, cy + 4, 0);
        build.touch(
            float(self.drawn_x - 2),
            1.0,
            0.0,
            float(self.drawn_x),
            float(cy - 3),
            6.0,
            True,
            "A switch on the wall draws the bridge out",
        );
    }
    build.solid(11, self.wide - 5, g - 1, self.long - 1, self.wide - 1, g);
    stair(build, 11 - g, self.wide - 5, 0, 0, g, 4);
    open_ways(build, hall, self);
    halfway = build.touch(
        float(self.long // 2 - 1), 1.0, 0.0, float(self.long // 2 + 1), float(cy - 3), 6.0
    );
    charges(
        build,
        halfway,
        [
            [float(self.long // 2 + 3), float(cy), -1.0],
            [float(self.long // 2 + 7), float(cy), -1.0],
            [float(self.long // 2 + 11), float(cy), -1.0],
        ],
        0.3,
    );
    squad(
        build,
        halfway,
        [
            [float(self.long) - 6.5, float(cy) - 1.0, 4.0],
            [float(self.long) - 9.5, float(cy) + 1.0, 5.0],
        ],
        ["monster_flyer"],
        180.0,
    );
    up = build.touch(
        10.0, float(self.wide - 5), float(g), 13.0, float(self.wide - 1), float(g + 6)
    );
    squad(
        build,
        up,
        [[float(self.long) - 4.5, float(self.wide) - 3.0, float(g)]],
        [POWER2_FOES.pick(dice, self.danger, True)],
        180.0,
    );
    sparking(build, dice.uniform(3.0, 5.0), float(self.long) - 1.2, float(cy) - 4.0, 2.5, 2);
    sparking(build, dice.uniform(4.0, 6.0), 11.5, float(self.wide) - 5.2, float(g) - 2.0, 3);
    crate_pile(build, 13, self.wide - 3, -1, 0, 2);
    for index in range(dice.between(2, 3)) {
        build.foe(
            float(self.long // 2 + index * 4) + 0.5,
            float(cy) + (4.5 if index % 2 == 0 else -4.5),
            0,
            POWER2_FOES.pick(dice, self.danger),
            180.0,
        );
    }
    build.foe(
        4.5,
        float(cy) + 4.5,
        0,
        "monster_berserk",
        0.0,
        patrol=[[4.5, float(cy) + 4.5], [float(self.long) - 4.5, float(cy) + 4.5]],
    );
    build.foe(
        float(self.long) - 6.5,
        float(self.wide) - 3.0,
        g,
        POWER2_FOES.pick(dice, self.danger),
        180.0,
    );
    build.supply(float(self.long) - 3.0, float(cy) + 4.5, 0, Q2_HEALTH, "q2");
    build.supply(float(self.long // 2) + 0.5, float(self.wide) - 3.0, g, "ammo_bullets", "q2");
}

impl CoreChamber.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Core chamber";
    self.source = POWER2;
    self.district = level_district(POWER2);
    self.long = dice.between(32, 35);
    self.wide = dice.between(30, 33);
    self.gallery = dice.between(9, 10);
    self.tall = self.gallery + dice.between(18, 22);
    self.wrap = dice.chance(0.5);
    self.bridges = [2] + [face for face in [0, 1, 3] if dice.chance(0.55)];
    if len(self.bridges) == 1 {
        self.bridges.append(0);
    }
    self.low = -4;
    self.high = self.tall + 16;
    cy = float(self.wide // 2);
    self.enter = Port(face=2, along=cy, floor=0);
    self.leaves = [
        Port(face=0, along=cy, floor=0),
        Port(face=0, along=float(self.wide - 8), floor=self.gallery),
        Port(face=3, along=float(self.long // 2 - 8), floor=0),
    ];
    if self.wrap {
        self.leaves.append(Port(face=1, along=float(self.long // 2), floor=self.gallery));
    } else {
        self.leaves.append(Port(face=1, along=float(self.long // 2 - 6), floor=0));
    }
    visitor.place(self);
}

impl CoreChamber.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    cx = self.long // 2;
    cy = self.wide // 2;
    g = self.gallery;
    hall = build.room(1, 1, 0, self.long - 1, self.wide - 1, self.tall, variant=dice.below(3));
    build.level(hall, g);
    sunken(build, hall, 1, cy - 7, cx - 8, cy + 7, 0);
    sunken(build, hall, cx + 8, cy - 7, self.long - 1, cy + 7, 0);
    build.solid(cx - 4, cy - 4, 0, cx + 4, cy + 4, 1);
    strips = [
        [cx - 7, cy - 7, cx + 7, cy - 4],
        [cx - 7, cy + 4, cx + 7, cy + 7],
        [cx - 7, cy - 4, cx - 4, cy + 4],
        [cx + 4, cy - 4, cx + 7, cy + 4],
    ];
    for strip in strips {
        build.pool(strip[0], strip[1], -3, strip[2], strip[3], 0, 3);
        hurting(
            build,
            float(strip[0]),
            float(strip[1]),
            -3.0,
            float(strip[2]),
            float(strip[3]),
            -1.0,
            10,
        );
    }
    build.solid(cx - 2, cy - 2, 0, cx + 2, cy + 2, self.tall);
    for face in self.bridges {
        if face == 2 {
            build.solid(cx - 7, cy - 1, -1, cx - 4, cy + 2, 0);
        } elif face == 0 {
            build.solid(cx + 4, cy - 1, -1, cx + 7, cy + 2, 0);
        } elif face == 1 {
            build.solid(cx - 1, cy + 4, -1, cx + 2, cy + 7, 0);
        } else {
            build.solid(cx - 1, cy - 7, -1, cx + 2, cy - 4, 0);
        }
    }
    build.solid(self.long - 5, 1, g - 1, self.long - 1, self.wide - 1, g);
    if self.wrap {
        build.solid(1, self.wide - 5, g - 1, self.long - 5, self.wide - 1, g);
    }
    stair(build, self.long - 5 - g, 1, 0, 0, g, 4);
    open_ways(build, hall, self);
    beams: list[Cue] = [];
    for corner in [[-1, -1], [1, -1], [-1, 1], [1, 1]] {
        beams.append(
            laser(
                build,
                float(cx) + float(corner[0]) * 4.2,
                float(cy) + float(corner[1]) * 4.2,
                0.6,
                float(cx) + float(corner[0]) * 6.8,
                float(cy) + float(corner[1]) * 6.8,
                0.6,
            ),
        );
    }
    both = build.tally(2, "Conduit destroyed");
    build.push(float(cx), float(cy - 2), 4.0, 3, True) +>:Fires:+> both;
    build.push(float(cx), float(cy + 2), 4.0, 1, True) +>:Fires:+> both;
    build.touch(
        1.0,
        float(cy - 3),
        0.0,
        4.0,
        float(cy + 3),
        8.0,
        True,
        "Destroy the two conduits feeding the core",
    );
    charges(
        build,
        both,
        [
            [float(cx) - 2.2, float(cy) - 1.0, 3.0],
            [float(cx) + 2.2, float(cy) + 1.0, 6.0],
            [float(cx), float(cy) - 2.2, 9.0],
            [float(cx), float(cy) + 2.2, 12.0],
        ],
        0.3,
    );
    both +>:Fires:+> quake(build, float(cx), float(cy), 4.0, 4);
    both +>:Fires:+> build.objective("Reactor core exposed.\nProceed.", False);
    for beam in beams {
        both +>:Fires:+> beam;
    }
    for port in self.taken {
        port_door(build, self, port, both);
    }
    late = build.delay(1.5);
    both +>:Fires:+> late;
    squad(
        build,
        late,
        [
            [float(self.long) - 3.0, float(cy) + 3.5, float(g)],
            [float(cx) + 9.5, float(cy) - 9.5, 0.0],
            [float(cx) - 9.5, float(cy) + 9.5, 0.0],
        ],
        [POWER2_FOES.pick(dice, self.danger, True), POWER2_FOES.pick(dice, self.danger)],
        180.0,
    );
    up = build.touch(float(self.long - 6), 1.0, float(g), float(self.long - 1), 5.0, float(g + 6));
    squad(
        build,
        up,
        [[float(self.long) - 3.0, float(self.wide) - 4.5, float(g)]],
        [POWER2_FOES.pick(dice, self.danger)],
        270.0,
    );
    pulse = build.timer(dice.uniform(4.0, 6.0));
    pulse +>:Fires:+> build.sparks(float(cx) - 2.2, float(cy) + 1.5, 2.0, 2);
    pulse +>:Fires:+> build.sparks(float(cx) + 2.2, float(cy) - 1.5, 2.0, 0);
    for index in range(dice.between(2, 3)) {
        build.foe(
            float(cx - 3 + index * 3) + 0.5,
            float(cy) + 3.0,
            1,
            POWER2_FOES.pick(dice, self.danger),
            270.0,
        );
    }
    build.foe(
        float(self.long) - 3.0,
        4.5,
        g,
        "monster_gunner",
        90.0,
        patrol=[[float(self.long) - 3.0, 4.5], [float(self.long) - 3.0, float(self.wide) - 4.5]],
    );
    build.foe(float(cx) + 0.5, float(cy) + 9.5, 6, "monster_flyer", 270.0);
    build.supply(float(cx) - 3.0, float(cy) - 3.0, 1, Q2_HEALTH, "q2");
    build.supply(float(self.long) - 3.0, float(self.wide) - 3.0, g, "ammo_cells", "q2");
    build.supply(3.0, 3.0, 0, "ammo_rockets", "q2");
}

impl VentShaft.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Vent shaft";
    self.source = POWER2;
    self.district = level_district(POWER2);
    self.long = dice.between(20, 23);
    self.wide = dice.between(16, 19);
    self.first = 9;
    self.second = 18;
    self.tall = self.second + dice.between(8, 9);
    self.flip = dice.chance(0.4);
    self.pads = dice.chance(0.65);
    self.freight = dice.chance(0.5);
    self.low = -2;
    self.high = self.tall + 16;
    cy = float(self.wide // 2);
    if self.flip {
        self.enter = Port(face=2, along=cy, floor=self.second);
        self.leaves = [
            Port(face=0, along=cy, floor=0),
            Port(face=0, along=cy, floor=self.first),
            Port(face=3, along=float(self.long // 2), floor=0),
        ];
    } else {
        self.enter = Port(face=2, along=cy, floor=0);
        self.leaves = [
            Port(face=0, along=cy, floor=self.second),
            Port(face=0, along=cy, floor=0),
            Port(face=1, along=3.0, floor=self.first),
            Port(face=3, along=float(self.long - 5), floor=self.second),
        ];
    }
    visitor.place(self);
}

impl VentShaft.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    cy = self.wide // 2;
    f1 = self.first;
    f2 = self.second;
    open_x = self.long - 8;
    shaft = build.room(1, 1, 0, self.long - 1, self.wide - 1, self.tall, variant=dice.below(3));
    build.level(shaft, f1);
    build.level(shaft, f2);
    sunken(build, shaft, 6, 1, open_x - 1, self.wide - 5, 0);
    if not self.flip {
        build.solid(1, 1, f1 - 1, open_x, self.wide - 1, f1);
        build.solid(8, 1, f2 - 1, self.long - 1, self.wide - 1, f2);
        plat(build, shaft, open_x, self.wide - 4, open_x + 3, self.wide - 1, 0, f1);
        if self.freight {
            build.train(
                [3.0, 3.0, 1.0],
                [
                    [5.0, float(self.wide - 4), float(f1)],
                    [5.0, float(self.wide - 4), float(f2 - 1)],
                ],
                60.0,
                3.0,
            );
            keep_box(build, shaft, 8, self.wide - 4, 9, self.wide - 1, f2);
        } else {
            plat(build, shaft, 5, self.wide - 4, 8, self.wide - 1, f1, f2);
        }
        if self.pads {
            build.jump_pad(
                float(open_x) + 3.0, float(cy) + 0.5, 0, float(open_x) - 3.0, float(cy) + 0.5, f1
            );
            keep_box(build, shaft, open_x - 1, cy - 2, open_x, cy + 3, f1);
            build.jump_pad(5.0, float(cy) + 0.5, f1, 11.0, float(cy) + 0.5, f2);
            keep_box(build, shaft, 8, cy - 2, 9, cy + 3, f2);
        }
        touched = build.touch(
            1.0, 1.0, float(f1), float(open_x), float(self.wide - 1), float(f1 + 6)
        );
    } else {
        build.solid(1, 1, f2 - 1, open_x, self.wide - 1, f2);
        build.solid(8, 1, f1 - 1, self.long - 1, self.wide - 1, f1);
        keep_box(build, shaft, open_x - 1, 3, open_x, self.wide - 4, f2);
        keep_box(build, shaft, 8, 3, 9, self.wide - 4, f1);
        plat(build, shaft, 5, self.wide - 4, 8, self.wide - 1, 0, f1);
        if self.freight {
            build.train(
                [3.0, 3.0, 1.0],
                [
                    [float(open_x), float(self.wide - 4), float(f1)],
                    [float(open_x), float(self.wide - 4), float(f2 - 1)],
                ],
                60.0,
                3.0,
            );
            keep_box(build, shaft, open_x - 1, self.wide - 4, open_x, self.wide - 1, f2);
        } else {
            plat(build, shaft, open_x, self.wide - 4, open_x + 3, self.wide - 1, f1, f2);
        }
        touched = build.touch(
            8.0, 1.0, float(f1), float(self.long - 1), float(self.wide - 1), float(f1 + 6)
        );
    }
    build.solid(2, 1, 0, 6, 5, 6);
    if dice.chance(0.6) {
        stash(build, 5, 3, 0, False, 1, Q2_ARMOR);
    }
    open_ways(build, shaft, self);
    squad(
        build,
        touched,
        [
            [float(self.long // 2), float(cy) - 2.0, float(f1 + 3)],
            [float(self.long // 2) + 2.0, float(cy) + 3.0, float(f2 + 2)],
        ],
        ["monster_flyer", POWER2_FOES.pick(dice, self.danger, False, True)],
        180.0,
    );
    top_floor = build.touch(
        1.0, 1.0, float(f2), float(self.long - 1), float(self.wide - 1), float(f2 + 6)
    );
    charges(
        build,
        top_floor,
        [
            [float(self.long // 2), float(cy), float(f1 + 2)],
            [float(self.long // 2) - 3.0, float(cy) + 3.0, float(f1 + 4)],
        ],
        0.4,
    );
    sparking(build, dice.uniform(3.0, 5.0), 1.2, float(cy) + 2.5, float(f1) + 2.0, 0);
    sparking(
        build, dice.uniform(3.0, 6.0), float(self.long) - 1.2, float(cy) - 2.5, float(f2) + 2.0, 2
    );
    build.foe(
        float(self.long) - 4.5, float(cy) + 2.5, 0, POWER2_FOES.pick(dice, self.danger), 180.0
    );
    build.foe(
        4.5, float(cy) - 2.5, f1 if not self.flip else f2, POWER2_FOES.pick(dice, self.danger), 0.0
    );
    far_floor = f2 if not self.flip else f1;
    build.foe(
        float(self.long) - 4.5,
        float(cy) - 2.5,
        far_floor,
        POWER2_FOES.pick(dice, self.danger, True),
        180.0,
        patrol=[[float(self.long) - 4.5, float(cy) - 2.5], [11.5, float(cy) - 2.5]],
    );
    build.supply(float(self.long) - 3.0, 3.0, far_floor, Q2_HEALTH, "q2");
    build.supply(float(self.long // 2), float(self.wide) - 3.0, 0, "ammo_grenades", "q2");
}

impl DataVault.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Data vault (" + ("gold" if self.key == "key_gold" else "silver") + ")";
    self.source = POWER2;
    self.district = level_district(POWER2);
    self.long = dice.between(22, 25);
    self.hall_wide = dice.between(16, 18);
    self.wide = self.hall_wide + 4;
    self.mezzanine = dice.between(7, 8);
    self.tall = self.mezzanine + 8;
    self.stairs = dice.chance(0.5);
    self.low = -1;
    self.high = self.tall + 16;
    self.enter = Port(face=2, along=float(self.hall_wide // 2), floor=0);
    self.leaves = [];
    visitor.place(self);
}

impl DataVault.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    side = self.hall_wide - 1;
    cy = side // 2;
    m = self.mezzanine;
    vault = build.room(1, 1, 0, self.long - 1, side, self.tall, variant=dice.below(3));
    build.level(vault, m);
    build.doorway(vault, self.enter);
    mx = self.long - 8;
    build.solid(mx, 1, m - 1, self.long - 1, side, m);
    plat(build, vault, mx - 3, 2, mx, 5, 0, m);
    if self.stairs {
        stair(build, mx - m, side - 4, 0, 0, m, 3);
    }
    for x in range(6, self.long - 3, 4) {
        if x + 1 < mx - 4 or x >= mx + 1 {
            build.solid(x, 6, 0, x + 1, side - 5, 4);
        }
    }
    key_ambush(
        build,
        self.key,
        float(self.long) - 3.5,
        float(cy) + 0.5,
        m,
        side,
        0,
        [3, mx - 6],
        [POWER2_FOES.pick(dice, self.danger, True), POWER2_FOES.pick(dice, self.danger)],
    );
    coming = build.touch(1.0, float(cy - 2), 0.0, 3.0, float(cy + 3), 8.0);
    squad(
        build, coming, [[float(mx) - 2.0, float(cy) + 0.5, float(m + 2)]], ["monster_flyer"], 180.0
    );
    up = build.touch(float(mx), 1.0, float(m), float(mx + 2), float(side), float(m + 6));
    charges(
        build, up, [[float(mx) - 4.0, float(cy), 3.0], [float(mx) - 8.0, float(cy) + 3.0, 3.0]], 0.4
    );
    squad(
        build,
        up,
        [[4.5, 3.5, 0.0], [4.5, float(side) - 3.5, 0.0]],
        [POWER2_FOES.pick(dice, self.danger), "monster_berserk"],
        0.0,
    );
    sparking(build, dice.uniform(4.0, 6.0), float(self.long) - 1.2, 3.5, float(m) + 2.0, 2);
    build.foe(float(self.long) - 3.5, 3.5, m, POWER2_FOES.pick(dice, self.danger, True), 180.0);
    build.foe(float(mx) + 3.5, 3.5, 0, POWER2_FOES.pick(dice, self.danger), 180.0);
    build.supply(2.5, float(side) - 2.5, 0, Q2_HEALTH, "q2");
}

impl MeltdownRun.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Meltdown run" + (" (" + self.key[4:] + " door)" if self.key else "");
    self.source = POWER2;
    self.district = level_district(POWER2);
    self.long = dice.between(30, 34);
    self.wide = dice.between(18, 22);
    self.deep = dice.between(8, 10);
    self.tall = dice.between(12, 14);
    self.bend = dice.chance(0.5);
    self.raised = dice.chance(0.5);
    self.low = -self.deep - 1;
    self.high = self.tall + 16;
    self.enter = Port(face=2, along=float(self.wide // 2), floor=0);
    self.leaves = [];
    visitor.place(self);
}

impl MeltdownRun.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    cy = self.wide // 2;
    wall = 7;
    hall = build.room(1, 1, 0, wall, self.wide - 1, 10, variant=dice.below(3));
    build.doorway(hall, self.enter);
    pit = build.room(
        wall + 1, 1, -self.deep, self.long - 1, self.wide - 1, self.tall, variant=dice.below(3)
    );
    build.level(pit, 0);
    build.widen(pit, wall, cy - 2, 0, wall + 1, cy + 2, 8);
    if self.key {
        key_doors(build, float(wall), float(cy - 2), float(cy + 2), self.key);
    }
    build.pool(
        wall + 1, 1, -self.deep, self.long - 1, self.wide - 1, -self.deep + 3, 3, True, False
    );
    third = (self.long - wall - 2) // 3;
    for part in range(3) {
        hurting(
            build,
            float(wall + 1 + part * third),
            1.0,
            float(-self.deep),
            float(wall + 1 + (part + 1) * third if part < 2 else self.long - 1),
            float(self.wide - 1),
            float(-self.deep + 3),
            20,
        );
    }
    build.solid(wall + 1, 1, -self.deep + 3, wall + 4, self.wide - 1, 0);
    far = self.long - 10;
    build.solid(far, 1, -self.deep + 3, self.long - 1, self.wide - 1, 0);
    if self.bend {
        mid = (wall + 4 + far) // 2;
        build.solid(wall + 4, cy - 1, -1, mid, cy + 2, 0);
        build.solid(mid, 3, -1, mid + 3, cy + 2, 0);
        build.solid(mid, 3, -1, far, 6, 0);
    } else {
        build.solid(wall + 4, cy - 1, -1, far, cy + 2, 0);
    }
    top = 0;
    if self.raised {
        top = 4;
        build.solid(self.long - 6, cy - 3, 0, self.long - 2, cy + 3, 4);
        stair(build, self.long - 10, cy - 1, 0, 0, 4, 3);
        keep_box(build, pit, self.long - 6, cy - 1, self.long - 5, cy + 2, 4);
    }
    build.way_out(float(self.long) - 4.0, float(cy), top);
    onto = build.touch(float(wall + 4), float(cy - 1), 0.0, float(wall + 6), float(cy + 2), 6.0);
    charges(
        build,
        onto,
        [
            [float(wall + 3), 2.0, -2.0],
            [float(wall + 3), float(self.wide) - 2.0, -2.0],
            [float(wall + 9), 3.0, -4.0],
            [float(wall + 13), float(self.wide) - 3.0, -4.0],
            [float(far - 2), 3.0, -4.0],
        ],
        0.5,
    );
    midway = build.touch(float(far - 4), 1.0, 0.0, float(far - 2), float(self.wide - 1), 6.0);
    charges(
        build,
        midway,
        [[float(far) + 2.0, 2.0, 3.0], [float(far) + 2.0, float(self.wide) - 2.0, 3.0]],
        0.3,
    );
    midway +>:Fires:+> build.sparks(float(far) - 3.0, 1.2, 3.0, 1);
    landed = build.touch(float(far), 1.0, 0.0, float(far + 2), float(self.wide - 1), 6.0);
    landed +>:Fires:+> quake(build, float(far), float(cy), 2.0, 3);
    squad(
        build,
        landed,
        [[float(self.long) - 3.5, 3.5, 0.0], [float(self.long) - 3.5, float(self.wide) - 3.5, 0.0]],
        [POWER2_FOES.pick(dice, self.danger, True), POWER2_FOES.pick(dice, self.danger)],
        180.0,
    );
    for index in range(dice.between(2, 3)) {
        build.foe(
            float(wall) - 3.5,
            2.5 + float(index) * 4.0,
            0,
            POWER2_FOES.pick(dice, self.danger, index == 0),
            180.0,
        );
    }
    build.foe(float(far) - 6.5, float(cy) + 5.5, 4, "monster_flyer", 180.0);
    build.supply(2.5, 2.5, 0, Q2_HEALTH, "q2");
}

impl make_power2(name: str, key: str) -> Prefab {
    if name == "lobby" {
        return ReactorLobby();
    }
    if name == "channel" {
        return CoolantChannel();
    }
    if name == "vents" {
        return VentShaft();
    }
    if name == "core" {
        return CoreChamber();
    }
    if name == "vault" {
        return DataVault(key=key or "key_silver");
    }
    return MeltdownRun(key=key);
}
