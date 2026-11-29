impl DrillPlatform.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Drill platform";
    self.source = MINE3;
    self.district = level_district(MINE3);
    self.long = dice.between(28, 32);
    self.wide = dice.between(20, 24);
    self.deep = dice.between(8, 10);
    self.tall = dice.between(13, 15);
    self.low = -self.deep - 1;
    self.high = self.tall + 1;
    cy = self.wide // 2;
    self.enter = Port(face=2, along=float(cy), floor=0);
    self.leaves = [
        Port(face=0, along=float(cy), floor=0),
        Port(face=1, along=float(dice.between(13, self.long - 12)), floor=-self.deep),
        Port(face=3, along=float(dice.between(3, 7)), floor=0),
        Port(face=1, along=float(dice.between(3, 7)), floor=0),
    ];
    visitor.place(self);
}

impl DrillPlatform.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    kit = kit_of(build.district);
    cy = self.wide // 2;
    low = -self.deep;
    cave = build.room(1, 1, low, self.long - 1, self.wide - 1, self.tall, variant=dice.below(3));
    build.level(cave, 0);
    build.level(cave, low);
    build.solid(1, 1, low, 10, self.wide - 1, 0);
    sunken(build, cave, 4, 1, 10, self.wide - 1, 0);
    slab(build, 10, cy - 2, self.long - 9, cy + 2, 0, 2);
    slab(build, self.long - 9, cy - 5, self.long - 1, cy + 5, 0, 2);
    build.widen(cave, self.long - 6, cy - 1, -2, self.long - 4, cy + 1, 0);
    press(build, float(self.long - 6), float(cy - 1), [2.0, 2.0, 2.0], float(low), -2.0, 40.0, 2.0);
    stair(build, 10 + self.deep - 1, 1, low, 2, self.deep, 3);
    for y in range(1, 4) {
        build.keep(cave, 9, y, 0);
    }
    for y in range(cy - 2, cy + 2) {
        build.keep(cave, 9, y, 0);
    }
    stash(build, 7, cy + 3, low, 0, Q2_ARMOR);
    build.doorway(cave, self.enter);
    for port in self.taken {
        build.doorway(cave, port);
    }
    sealed(build, self.long, self.wide, self.enter, kit.door);
    build.touch(
        1.0, float(cy - 2), 0.0, 3.0, float(cy + 2), 6.0, True, "Drilling area. Access denied."
    );
    build.start(4.5, float(cy) + 0.5, 0, 0.0);
    build.supply(4.5, float(cy) - 2.5, 0, "ammo_shells", "q2");
    build.touch(3.0, float(cy - 3), 0.0, 7.0, float(cy + 3), 6.0) +>:Fires:+> build.objective(
        "Lower the access bridge. Find the service switch."
    );
    sparking(build, float(self.long) - 4.0, float(cy) + 1.2, 2.0, 1, 3.0);
    pier = build.touch(10.0, float(cy - 2), 0.0, 13.0, float(cy + 2), 6.0);
    pit = build.waiting();
    pier +>:Fires:+> pit;
    pier +>:Fires:+> build.summon(
        2, 2, low + 1, "monster_gunner", float(self.long) - 3.5, float(cy) - 3.5, 0, 180.0
    );
    for index in range(dice.between(2, 3)) {
        build.foe(
            float(14 + index * 4) + 0.5,
            float(self.wide) - 3.5,
            low,
            MINE3_FOES.pick(dice, self.danger),
            270.0,
            waits=pit,
        );
    }
    ring = [
        [12.5, 5.5],
        [float(self.long) - 3.5, 5.5],
        [float(self.long) - 3.5, float(self.wide) - 3.5],
        [12.5, float(self.wide) - 3.5],
    ];
    build.foe(ring[0][0], ring[0][1], low, "monster_soldier", 0.0, patrol=ring);
    build.foe(
        7.5,
        3.5,
        0,
        "monster_soldier_light",
        90.0,
        patrol=[[7.5, 3.5], [7.5, float(self.wide) - 3.5]],
    );
    build.foe(
        float(self.long) - 3.5, float(cy) + 3.5, 0, MINE3_FOES.pick(dice, self.danger), 180.0
    );
    build.supply(float(self.long) - 2.5, float(cy) - 3.5, 0, Q2_HEALTH, "q2");
    build.supply(float(self.long // 2) + 0.5, 3.5, low, "ammo_bullets", "q2");
}

impl AccessBridge.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Access bridge";
    self.source = MINE3;
    self.district = level_district(MINE3);
    self.span = dice.between(11, 13);
    self.long = 9 + self.span + 3 + 1;
    self.wide = dice.between(21, 23);
    self.deep = dice.between(10, 12);
    self.gallery = 8;
    self.by_stair = dice.chance(0.5);
    self.tall = self.gallery + dice.between(7, 9);
    self.low = -2 * self.deep - 4;
    self.high = self.tall + 1;
    wy = self.wide - 6;
    cy = wy // 2;
    self.enter = Port(face=2, along=float(dice.between(4, wy - 4)), floor=0);
    self.leaves = [Port(face=0, along=float(cy), floor=0)];
    if dice.chance(0.5) {
        self.leaves.append(Port(face=1, along=float(dice.between(3, 8)), floor=0));
    }
    visitor.place(self);
}

impl AccessBridge.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    low = -self.deep;
    wy = self.wide - 6;
    cy = wy // 2;
    x0 = 9;
    x1 = 9 + self.span;
    g = self.gallery;
    chasm = build.room(1, 1, low, self.long - 1, wy, self.tall, variant=dice.below(3));
    build.level(chasm, 0);
    build.level(chasm, g);
    build.solid(1, 1, low, x0, wy, 0);
    build.solid(x1, 1, low, self.long - 1, wy, 0);
    burning(build, x0, 1, low, x1, wy, low + 3, 4);
    tunnel = build.room(1, wy + 1, -1, x1 + 1, self.wide - 1, 8, variant=dice.below(3));
    build.level(tunnel, g);
    build.widen(tunnel, 3, wy, 0, 6, wy + 1, 7);
    build.widen(tunnel, x1 - 11, wy + 1, 8, x1 + 1, self.wide - 1, g + 7);
    build.solid(x1 - 2, wy + 1, -1, x1 + 1, self.wide - 1, g);
    if self.by_stair {
        stair(build, x1 - 3 - g, wy + 1, -1, 0, g + 1, 3);
    } else {
        lift(build, x1 - 5, wy + 1, x1 - 2, wy + 4, -1, g);
    }
    for y in range(wy + 1, wy + 4) {
        build.keep(tunnel, x1 - 2, y, g);
    }
    build.widen(tunnel, x1 - 2, wy, g, x1 + 1, wy + 1, g + 6);
    slab(build, x1 - 6, wy - 4, x1 + 2, wy, g, 1);
    for x in range(x1 - 2, x1 + 1) {
        build.keep(chasm, x, wy - 1, g);
    }
    build.doorway(chasm, self.enter);
    for port in self.taken {
        if port.face == 1 {
            build.doorway(tunnel, port);
        } else {
            build.doorway(chasm, port);
        }
    }
    for y in range(cy - 2, cy + 2) {
        build.keep(chasm, x0 - 1, y, 0);
        build.keep(chasm, x1, y, 0);
    }
    service = build.push(float(x1) - 4.5, float(wy), float(g) + 1.0, 3);
    lowered = build.drawn(float(x0), float(cy - 2), float(x1), float(cy + 2), 0, self.deep + 1);
    service +>:Fires:+> lowered;
    build.push(float(self.long - 1), float(cy) + 3.5, 1.0, 2) +>:Fires:+> lowered;
    service +>:Fires:+> build.objective("Access bridge lowered. Find the drill controls.");
    build.touch(
        float(x0 - 3),
        float(cy - 3),
        0.0,
        float(x0),
        float(cy + 3),
        6.0,
        True,
        "Lower the access bridge. Find the service tunnel.",
    );
    far_ledge = build.waiting();
    service +>:Fires:+> far_ledge;
    service +>:Fires:+> build.summon(
        2,
        2,
        low + 1,
        MINE3_FOES.pick(dice, self.danger, True),
        float(x1) + 1.5,
        float(cy) - 0.5,
        0,
        180.0,
    );
    for index in range(dice.between(1, 2)) {
        build.foe(
            float(x1) + 1.5,
            float(cy) + (2.5 if index == 0 else -3.5),
            0,
            MINE3_FOES.pick(dice, self.danger),
            180.0,
            waits=far_ledge,
        );
    }
    tunnel_y = float(wy) + 3.0;
    build.foe(
        7.5,
        tunnel_y,
        0,
        "monster_soldier",
        0.0,
        patrol=[[7.5, tunnel_y], [float(x1 - 12) + 0.5, tunnel_y]],
    );
    build.foe(
        4.5, 3.5, 0, "monster_soldier_light", 0.0, patrol=[[4.5, 3.5], [float(x0) - 1.5, 3.5]]
    );
    build.foe(
        float(x0 + x1) * 0.5, float(cy) - 2.5, 5, MINE3_FOES.pick(dice, self.danger, True), 90.0
    );
    sparking(build, float(x1) - 4.5, float(wy) - 0.1, float(g) + 3.0, 3, 4.0);
    build.supply(2.5, float(wy) - 2.5, 0, Q2_HEALTH, "q2");
    build.supply(float(x1) - 5.5, float(wy) - 2.0, g, "ammo_bullets", "q2");
}

impl ChargeChamber.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Charge chamber";
    self.source = MINE3;
    self.district = level_district(MINE3);
    self.long = dice.between(26, 30);
    self.wide = dice.between(22, 26);
    self.deck = 7;
    self.tall = dice.between(15, 17);
    self.bridge_x = dice.between(10, self.long - 12);
    self.floor_door = dice.between(8, self.wide - 9);
    self.low = -13;
    self.high = self.tall + 1;
    self.enter = Port(face=2, along=float(dice.between(8, self.wide - 9)), floor=0);
    self.leaves = [
        Port(face=1, along=float(dice.between(8, self.long - 9)), floor=self.deck),
        Port(face=0, along=float(self.floor_door), floor=0),
        Port(face=3, along=float(dice.between(8, self.long - 9)), floor=self.deck),
        Port(face=0, along=float(self.wide - 3), floor=self.deck),
    ];
    visitor.place(self);
}

impl ChargeChamber.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    d = self.deck;
    bx = self.bridge_x;
    hall = build.room(1, 1, 0, self.long - 1, self.wide - 1, self.tall, variant=dice.below(3));
    build.level(hall, d);
    sunken(build, hall, 7, 5, self.long - 7, self.wide - 5, 0);
    slab(build, 1, 1, self.long - 1, 5, d, 1);
    slab(build, 1, self.wide - 5, self.long - 1, self.wide - 1, d, 1);
    slab(build, bx, 5, bx + 4, self.wide - 5, d, 1);
    stair(build, 3, 4 + d, 0, 3, d, 3);
    stair(build, self.long - 6, self.wide - 5 - d, 0, 1, d, 3);
    for x in range(3, 6) {
        build.keep(hall, x, 4, d);
    }
    for x in range(self.long - 6, self.long - 3) {
        build.keep(hall, x, self.wide - 5, d);
    }
    for at in [[8, 8], [self.long - 10, self.wide - 10]] {
        build.widen(hall, at[0], at[1], -6, at[0] + 2, at[1] + 2, 0);
        press(build, float(at[0]), float(at[1]), [2.0, 2.0, 4.0], -6.0, -4.0, 120.0, 1.0);
    }
    build.breakable(
        float(self.long - 3), 1.0, float(d), float(self.long - 1), 3.0, float(d + 2), 30
    );
    build.breakable(
        1.0, float(self.wide - 3), float(d), 3.0, float(self.wide - 1), float(d + 2), 30
    );
    build.doorway(hall, self.enter);
    cleared = build.tally(2, "Access granted.");
    east = build.push(float(self.long - 1), 3.0, float(d + 3), 2, True);
    west = build.push(1.0, float(self.wide) - 3.0, float(d + 3), 0, True);
    east +>:Fires:+> cleared;
    west +>:Fires:+> cleared;
    charges(
        build,
        east,
        [[float(self.long) - 1.5, 3.0, float(d + 4)], [float(self.long) - 2.5, 5.0, float(d + 2)]],
        0.3,
    );
    charges(
        build,
        west,
        [[1.5, float(self.wide) - 3.0, float(d + 4)], [2.5, float(self.wide) - 5.0, float(d + 2)]],
        0.3,
    );
    build.touch(
        1.0,
        self.enter.along - 2.0,
        0.0,
        4.0,
        self.enter.along + 2.0,
        6.0,
        True,
        "Access denied. Shoot the charges.",
    );
    for port in self.taken {
        build.doorway(hall, port);
        port_door(build, self.long, self.wide, port, cleared);
    }
    cleared +>:Fires:+> build.summon(
        self.long - 5,
        2,
        -6 - 6,
        MINE3_FOES.pick(dice, self.danger, True),
        float(self.long // 2) + 0.5,
        float(self.wide // 2) + 0.5,
        0,
        180.0,
    );
    come_in = build.touch(1.0, 5.0, 0.0, 5.0, float(self.wide - 5), 6.0);
    floor_guard = build.waiting();
    come_in +>:Fires:+> floor_guard;
    for index in range(dice.between(1, 2)) {
        build.foe(
            float(self.long - 5) + 0.5,
            float(7 + index * 4) + 0.5,
            0,
            MINE3_FOES.pick(dice, self.danger),
            180.0,
            waits=floor_guard,
        );
    }
    south_top = build.touch(3.0, 1.0, float(d), 6.0, 5.0, float(d + 6));
    north_guard = build.waiting();
    south_top +>:Fires:+> north_guard;
    build.foe(
        float(self.long) - 4.5,
        float(self.wide) - 3.0,
        d,
        MINE3_FOES.pick(dice, self.danger),
        180.0,
        waits=north_guard,
    );
    build.foe(
        6.5, 3.0, d, "monster_soldier", 0.0, patrol=[[6.5, 3.0], [float(self.long) - 3.5, 3.0]]
    );
    build.foe(
        float(self.long) - 8.5,
        float(self.wide) - 3.0,
        d,
        "monster_soldier",
        180.0,
        patrol=[[float(self.long) - 8.5, float(self.wide) - 3.0], [3.5, float(self.wide) - 3.0]],
    );
    mid_y = float(self.wide // 2) + 0.5;
    build.foe(
        6.5, mid_y, 0, "monster_gunner", 0.0, patrol=[[6.5, mid_y], [float(self.long) - 4.5, mid_y]]
    );
    build.supply(float(bx) + 2.0, float(self.wide // 2) + 0.5, d, Q2_HEALTH, "q2");
    build.supply(float(self.long) - 3.5, float(self.wide // 2) - 3.5, 0, "ammo_bullets", "q2");
}

impl DrillRig.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Drill rig";
    self.source = MINE3;
    self.district = level_district(MINE3);
    self.long = dice.between(28, 30);
    self.wide = dice.between(26, 28);
    self.rig = dice.between(7, 8);
    self.way_up = dice.below(3);
    self.tall = self.rig + 13;
    self.low = -11;
    self.high = self.tall + 1;
    middle = float(self.wide // 2);
    self.enter = Port(face=2, along=middle, floor=0);
    self.leaves = [
        Port(face=1, along=float(self.long // 2), floor=self.rig),
        Port(face=0, along=middle, floor=self.rig),
        Port(face=3, along=float(self.long // 2) + 6.0, floor=0),
        Port(face=1, along=5.0, floor=0),
    ];
    visitor.place(self);
}

impl DrillRig.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    cx = self.long // 2;
    cy = self.wide // 2;
    hall = build.room(1, 1, 0, self.long - 1, self.wide - 1, self.tall, variant=dice.below(3));
    build.level(hall, self.rig);
    sunken(build, hall, cx + 5, 1, self.long - 1, self.wide - 1, 0);
    sunken(build, hall, 1, cy + 5, cx + 5, self.wide - 1, 0);
    build.solid(cx - 4, cy - 4, 0, cx + 4, cy + 4, self.rig);
    build.solid(cx - 1, cy - 1, self.rig, cx + 1, cy + 1, self.tall);
    if self.way_up == 0 {
        stair(build, cx - 4, cy - 4 - self.rig, 0, 1, self.rig, 3);
    } elif self.way_up == 1 {
        cart(
            build,
            [
                [float(cx - 4), float(cy - 7), 0.0],
                [float(cx - 4), float(cy - 7), float(self.rig - 1)],
            ],
            60.0,
            2.5,
        );
    } else {
        build.push(float(cx) + 1.5, float(cy - 4), 1.0, 3) +>:Fires:+> build.rising_steps(
            cx - 4, cy - 4 - self.rig, 0, 1, self.rig, 3
        );
    }
    build.breakable(2.0, 2.0, 0.0, 4.0, 4.0, 2.0, 30);
    build.breakable(
        float(self.long - 4),
        float(self.wide - 4),
        -1.0,
        float(self.long - 2),
        float(self.wide - 2),
        1.0,
        30,
    );
    build.solid(cx - 2, cy + 4, self.rig - 1, cx + 2, self.wide - 1, self.rig);
    build.solid(cx + 4, cy - 2, self.rig - 1, self.long - 1, cy + 2, self.rig);
    for at in range(-2, 2) {
        build.keep(hall, cx + at, cy + 3, self.rig);
        build.keep(hall, cx + 3, cy + at, self.rig);
    }
    for x in range(cx - 4, cx - 1) {
        build.keep(hall, x, cy - 4, self.rig);
    }
    stash(build, cx - 3, cy + 1, 0, 2, "ammo_grenades");
    build.doorway(hall, self.enter);
    for port in self.taken {
        build.doorway(hall, port);
    }
    ring = [
        [float(cx) - 6.5, float(cy) - 6.5],
        [float(cx) + 6.5, float(cy) - 6.5],
        [float(cx) + 6.5, float(cy) + 6.5],
        [float(cx) - 6.5, float(cy) + 6.5],
    ];
    build.foe(ring[0][0], ring[0][1], 0, "monster_soldier", 0.0, patrol=ring);
    build.foe(
        ring[2][0],
        ring[2][1],
        0,
        "monster_gunner",
        180.0,
        patrol=[ring[2], ring[3], ring[0], ring[1]],
    );
    at_top = build.touch(
        float(cx - 4),
        float(cy - 4),
        float(self.rig),
        float(cx - 1),
        float(cy - 2),
        float(self.rig + 6),
    );
    top_guard = build.waiting();
    at_top +>:Fires:+> top_guard;
    build.foe(
        float(cx) + 2.5,
        float(cy) + 2.5,
        self.rig,
        MINE3_FOES.pick(dice, self.danger, True),
        180.0,
        waits=top_guard,
    );
    build.foe(
        float(self.long) - 3.5,
        float(cy) + 0.5,
        self.rig,
        MINE3_FOES.pick(dice, self.danger),
        180.0,
        waits=top_guard,
    );
    at_top +>:Fires:+> build.summon(
        1,
        self.wide - 5,
        -9,
        MINE3_FOES.pick(dice, self.danger),
        float(cx) - 8.5,
        float(cy) + 6.5,
        0,
        0.0,
    );
    for index in range(dice.between(1, 2)) {
        build.foe(
            float(4 + index * 18) + 0.5,
            3.5 + float(index % 2) * (float(self.wide) - 7.0),
            0,
            MINE3_FOES.pick(dice, self.danger),
            0.0,
        );
    }
    sparking(build, float(cx) + 1.1, float(cy) + 0.5, float(self.rig) + 3.0, 0, 3.0);
    build.supply(float(cx) - 2.5, float(cy) + 2.5, self.rig, Q2_ARMOR, "q2");
    build.supply(3.0, 3.0, 0, Q2_HEALTH, "q2");
}

impl ServiceShaft.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Service shaft";
    self.source = MINE3;
    self.district = level_district(MINE3);
    self.first = dice.between(7, 9);
    self.second = self.first + dice.between(7, 9);
    self.stair_up = dice.chance(0.4);
    self.long = max(dice.between(16, 18), self.second - self.first + 13);
    self.wide = dice.between(15, 17);
    self.tall = self.second + 9;
    self.low = -2;
    self.high = self.tall + 1;
    self.enter = Port(face=2, along=float(dice.between(3, self.wide - 10)), floor=0);
    self.leaves = [
        Port(face=0, along=float(self.wide // 2), floor=self.second),
        Port(face=1, along=float(self.long // 2), floor=self.first),
    ];
    if dice.chance(0.4) {
        self.leaves.append(Port(face=0, along=3.0, floor=0));
    }
    visitor.place(self);
}

impl ServiceShaft.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    shaft = build.room(1, 1, 0, self.long - 1, self.wide - 1, self.tall, variant=dice.below(3));
    build.level(shaft, self.first);
    build.level(shaft, self.second);
    sunken(build, shaft, 6, 1, self.long - 1, self.wide - 1, 0);
    north = self.wide - 5;
    rise = self.second - self.first;
    slab(build, 1, north, self.long - 1, self.wide - 1, self.first, 1);
    slab(build, self.long - 5, 1, self.long - 1, self.wide - 1, self.second, 1);
    cart(
        build,
        [[2.0, float(north - 3), 0.0], [2.0, float(north - 3), float(self.first - 1)]],
        70.0,
        2.0,
    );
    for x in range(2, 5) {
        build.keep(shaft, x, north, self.first);
    }
    if self.stair_up {
        build.solid(self.long - 5 - rise, north, -1, self.long - 5, north + 3, self.first);
        build.push(
            float(self.long - 7 - rise) + 0.5, float(self.wide - 1), float(self.first) + 1.0, 3
        ) +>:Fires:+> build.rising_steps(self.long - 5 - rise, north, self.first, 0, rise, 3);
    } else {
        cart(
            build,
            [
                [float(self.long - 8), float(north - 3), float(self.first - 1)],
                [float(self.long - 8), float(north - 3), float(self.second - 1)],
            ],
            70.0,
            2.0,
        );
        for y in range(north - 3, north) {
            build.keep(shaft, self.long - 5, y, self.second);
        }
    }
    build.doorway(shaft, self.enter);
    for port in self.taken {
        build.doorway(shaft, port);
    }
    ground = build.touch(2.0, float(north - 3), 0.0, 5.0, float(north), 4.0);
    first_guard = build.waiting();
    ground +>:Fires:+> first_guard;
    build.foe(
        float(self.long // 2) + 0.5,
        float(self.wide) - 3.0,
        self.first,
        MINE3_FOES.pick(dice, self.danger),
        270.0,
        waits=first_guard,
    );
    ledge = build.touch(
        2.0, float(north), float(self.first), 6.0, float(self.wide - 1), float(self.first + 6)
    );
    second_guard = build.waiting();
    ledge +>:Fires:+> second_guard;
    build.foe(
        float(self.long) - 3.0,
        3.5,
        self.second,
        MINE3_FOES.pick(dice, self.danger, True),
        90.0,
        waits=second_guard,
    );
    build.foe(
        7.5,
        float(self.wide) - 3.0,
        self.first,
        "monster_soldier",
        0.0,
        patrol=[[7.5, float(self.wide) - 3.0], [float(self.long) - 6.5, float(self.wide) - 3.0]],
    );
    build.foe(float(self.long // 2) + 0.5, 3.5, 0, MINE3_FOES.pick(dice, self.danger), 90.0);
    sparking(build, 1.1, float(north) - 1.5, 3.0, 0, 4.0);
    build.supply(float(self.long) - 2.5, float(self.wide) - 2.5, self.second, Q2_HEALTH, "q2");
}

impl CoreSamples.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Core samples (" + ("gold" if self.key == "key_gold" else "silver") + ")";
    self.source = MINE3;
    self.district = level_district(MINE3);
    self.long = dice.between(26, 28);
    self.hall_wide = dice.between(16, 18);
    self.wide = self.hall_wide + 4;
    self.rack = dice.between(2, 3);
    self.flip = dice.chance(0.5);
    self.tall = dice.between(11, 13);
    self.low = -1;
    self.high = self.tall + 1;
    self.enter = Port(face=2, along=float(self.hall_wide // 2), floor=0);
    self.leaves = [];
    visitor.place(self);
}

impl CoreSamples.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    side = self.hall_wide - 1;
    cy = side // 2;
    room = build.room(1, 1, 0, self.long - 1, side, self.tall, variant=dice.below(3));
    build.level(room, self.rack);
    build.doorway(room, self.enter);
    rows = [6, 11, 16];
    for (index, rx) in enumerate(rows) {
        low_gap = (index % 2 == 0) != self.flip;
        if low_gap {
            build.solid(rx, 5, 0, rx + 1, side, self.tall);
        } else {
            build.solid(rx, 1, 0, rx + 1, side - 4, self.tall);
        }
    }
    kx = rows[2] + 5;
    build.solid(kx, 1, 0, self.long - 1, side, self.rack);
    stair(build, kx - self.rack, cy - 1, 0, 0, self.rack, 3);
    for y in [cy - 3, cy + 3] {
        for x in range(kx + 1, self.long - 1, 2) {
            build.solid(x, y, self.rack, x + 1, y + 1, self.rack + 3);
        }
    }
    key_ambush(
        build,
        self.key,
        float(self.long) - 2.5,
        float(cy) + 0.5,
        self.rack,
        side,
        0,
        [2, 12],
        [MINE3_FOES.pick(dice, self.danger, True), MINE3_FOES.pick(dice, self.danger)],
    );
    lane_y = float(cy) + 0.5;
    build.foe(8.5, 2.5, 0, "monster_soldier", 0.0, patrol=[[8.5, 2.5], [8.5, float(side) - 4.5]]);
    rack_guard = build.waiting();
    build.touch(
        float(kx - self.rack - 2), float(cy - 3), 0.0, float(kx - self.rack), float(cy + 4), 6.0
    ) +>:Fires:+> rack_guard;
    build.foe(
        float(self.long) - 2.5,
        float(cy) - 2.0,
        self.rack,
        MINE3_FOES.pick(dice, self.danger),
        180.0,
        waits=rack_guard,
    );
    build.foe(13.5, lane_y, 0, MINE3_FOES.pick(dice, self.danger), 180.0);
    sparking(build, float(self.long) - 1.1, float(cy) + 2.5, float(self.rack) + 2.0, 2, 4.0);
    build.supply(2.5, float(side) - 2.5, 0, Q2_HEALTH, "q2");
}

impl DrillBreak.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Drill break" + (" (" + self.key[4:] + " door)" if self.key else "");
    self.source = MINE3;
    self.district = level_district(MINE3);
    self.long = dice.between(33, 35);
    self.wide = dice.between(18, 20);
    self.tall = dice.between(13, 15);
    self.drop = dice.between(3, 5);
    self.low = -self.drop - 1;
    self.high = self.tall + 1;
    self.enter = Port(face=2, along=float(self.wide // 2), floor=0);
    self.leaves = [];
    visitor.place(self);
}

impl DrillBreak.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    cy = self.wide // 2;
    wall = 8;
    room = gate_into(
        build, dice, self.enter, self.long, self.wide, wall, -self.drop, self.tall, self.key
    );
    rw = self.long - 11;
    build.level(room, -self.drop);
    build.solid(wall + 1, 1, -self.drop, rw, self.wide - 1, 0);
    build.solid(rw, 1, -self.drop, rw + 2, self.wide - 1, self.tall);
    build.widen(room, rw, cy - 2, 0, rw + 2, cy + 2, 8);
    cut = build.opened(float(rw), float(cy - 2), 0.0, float(rw + 2), float(cy + 2), 8.0);
    build.solid(rw + 2, 1, -self.drop, rw + 3, self.wide - 1, 0);
    stair(build, rw + 3 + self.drop - 1, cy - 2, -self.drop, 2, self.drop, 4);
    build.way_out(float(self.long) - 2.5, float(cy), -self.drop);
    build.solid(wall + 2, 1, 0, rw, 4, 2);
    cart(build, [[float(wall + 3), 1.0, 2.0], [float(rw - 4), 1.0, 2.0]], 40.0, 1.0);
    build.solid(wall + 2, self.wide - 5, 0, wall + 6, self.wide - 1, 4);
    stair(build, wall + 9, self.wide - 4, 0, 2, 4, 3);
    if self.key {
        build.solid(wall + 6, self.wide - 5, 0, wall + 10, self.wide - 4, 6);
        build.rising_door(
            float(wall + 10),
            float(self.wide - 5),
            0.0,
            float(wall + 11),
            float(self.wide - 1),
            6.0,
            {"key": self.key, "wait": "-1"},
        );
    }
    control = build.push(float(wall) + 3.5, float(self.wide - 1), 5.0, 3);
    charges(
        build,
        control,
        [
            [float(rw) - 0.5, float(cy) - 4.0, 5.0],
            [float(rw) - 0.5, float(cy) + 4.0, 3.0],
            [float(rw) - 0.5, float(cy), 7.0],
        ],
        0.6,
    );
    late = build.delay(2.5);
    control +>:Fires:+> late;
    late +>:Fires:+> cut;
    late +>:Fires:+> build.objective("New passage to lower mines created.");
    build.touch(
        float(rw - 3),
        float(cy - 2),
        0.0,
        float(rw),
        float(cy + 2),
        6.0,
        True,
        "Start the drill from its control.",
    );
    beyond = build.waiting();
    late +>:Fires:+> beyond;
    build.foe(
        float(self.long) - 3.5,
        float(cy) + 3.5,
        -self.drop,
        MINE3_FOES.pick(dice, self.danger, True),
        180.0,
        waits=beyond,
    );
    come_in = build.touch(float(wall + 1), float(cy - 2), 0.0, float(wall + 3), float(cy + 2), 6.0);
    hall_guard = build.waiting();
    come_in +>:Fires:+> hall_guard;
    for index in range(dice.between(1, 2)) {
        build.foe(
            float(rw) - 3.5,
            float(cy + 3 + index * 2) + 0.5,
            0,
            MINE3_FOES.pick(dice, self.danger),
            180.0,
            waits=hall_guard,
        );
    }
    build.foe(
        float(rw) - 6.5,
        float(cy) - 3.0,
        0,
        "monster_gunner",
        90.0,
        patrol=[[float(rw) - 6.5, float(cy) - 3.0], [float(rw) - 6.5, float(cy) + 3.0]],
    );
    for index in range(dice.between(1, 2)) {
        build.foe(
            float(wall) - 3.5,
            2.5 + float(index) * 4.0,
            0,
            MINE3_FOES.pick(dice, self.danger),
            180.0,
        );
    }
    sparking(build, float(wall) + 6.2, float(self.wide) - 3.0, 5.5, 0, 3.0);
    build.supply(2.5, 2.5, 0, Q2_HEALTH, "q2");
}

impl make_mine3(name: str, key: str) -> Prefab {
    if name == "platform" {
        return DrillPlatform();
    }
    if name == "bridge" {
        return AccessBridge();
    }
    if name == "shaft" {
        return ServiceShaft();
    }
    if name == "charges" {
        return ChargeChamber();
    }
    if name == "rig" {
        return DrillRig();
    }
    if name == "samples" {
        return CoreSamples(key=key or "key_silver");
    }
    return DrillBreak(key=key);
}
