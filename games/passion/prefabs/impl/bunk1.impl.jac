impl crates(build: Raising, dice: Stream, spots: list[list[int]], z: int) {
    for spot in spots {
        build.solid(spot[0], spot[1], z, spot[0] + 2, spot[1] + 2, z + dice.between(2, 3));
    }
}

impl ammo_crates(build: Raising, spots: list[list[int]], z: int) {
    for at in spots {
        build.breakable(
            float(at[0]),
            float(at[1]),
            float(z),
            float(at[0] + 1),
            float(at[1] + 1),
            float(z + 2),
            10,
        );
    }
}

impl locker(build: Raising, x: int, y: int, face: int, z: int, item: str) {
    if face == 1 {
        build.room(x, y - 2, z, x + 3, y, z + 5);
        door = build.opened(float(x), float(y), float(z), float(x + 3), float(y + 1), float(z + 5));
        build.push(float(x + 3) + 0.5, float(y + 1), float(z) + 1.5, 1) +>:Fires:+> door;
        build.supply(float(x) + 1.5, float(y) - 1.0, z, item, "q2");
    } else {
        build.room(x, y + 1, z, x + 3, y + 3, z + 5);
        door = build.opened(float(x), float(y), float(z), float(x + 3), float(y + 1), float(z + 5));
        build.push(float(x + 3) + 0.5, float(y), float(z) + 1.5, 3) +>:Fires:+> door;
        build.supply(float(x) + 1.5, float(y) + 2.0, z, item, "q2");
    }
}

impl LoadingDock.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Loading dock";
    self.source = BUNK1;
    self.district = level_district(BUNK1);
    self.long = dice.between(28, 30);
    self.wide = dice.between(20, 22);
    self.dock = dice.between(4, 5);
    self.gantry = 9;
    self.tall = dice.between(28, 32);
    self.low = -1;
    self.high = self.tall + 1;
    middle = float(self.wide // 2);
    dx = self.long - 8;
    self.enter = Port(face=2, along=middle, floor=0);
    self.leaves = [
        Port(face=0, along=middle, floor=self.dock),
        Port(face=1, along=8.0, floor=0),
        Port(face=3, along=8.0, floor=0),
        Port(face=1, along=float(dx - 4), floor=self.gantry),
    ];
    visitor.place(self);
}

impl LoadingDock.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    middle = self.wide // 2;
    yard = build.room(
        1, 1, 0, self.long - 1, self.wide - 1, self.tall, variant=dice.below(3), sky=True
    );
    build.level(yard, self.dock);
    build.level(yard, self.gantry);
    dx = self.long - 8;
    build.solid(dx, 1, 0, self.long - 1, self.wide - 1, self.dock);
    stair(build, dx - self.dock, 2, 0, 0, self.dock, 3);
    for y in [2, 3, 4] {
        build.keep(yard, dx, y, self.dock);
    }
    rise_up = self.gantry - self.dock;
    build.solid(4, self.wide - 5, self.gantry - 1, dx, self.wide - 1, self.gantry);
    stair(build, dx + rise_up - 1, self.wide - 5, self.dock, 2, rise_up, 4);
    for y in range(self.wide - 5, self.wide - 1) {
        build.keep(yard, dx - 1, y, self.gantry);
    }
    build.train(
        [4.0, 4.0, 1.0],
        [
            [6.0, float(middle - 2), float(self.gantry + 6)],
            [float(dx - 6), float(middle - 2), float(self.gantry + 6)],
        ],
        40.0,
        3.0,
    );
    crates(build, dice, [[12, 7], [15, middle - 1]], 0);
    crates(build, dice, [[dx + 5, middle + 3]], self.dock);
    ammo_crates(build, [[10, middle + 3], [18, 7], [dx - 2, middle + 2]], 0);
    build.solid(10, self.wide - 4, 0, 17, self.wide - 1, 7);
    locker(build, 11, self.wide - 4, 3, 0, "ammo_bullets");
    build.doorway(yard, self.enter);
    for port in self.taken {
        build.doorway(yard, port);
    }
    press = build.push(float(self.long // 2) - 1.5, 1.0, 1.5, 1);
    for port in onward_ports(self) {
        if port.floor == self.dock {
            press +>:Fires:+> port_door(build, self, port);
        }
    }
    build.touch(
        float(dx),
        float(middle - 3),
        float(self.dock),
        float(self.long - 1),
        float(middle + 3),
        float(self.dock + 6),
        True,
        "This door is opened elsewhere",
    );
    build.start(2.5, float(middle) + 0.5, 0, 0.0);
    build.supply(2.5, float(middle) - 1.5, 0, "ammo_shells", "q2");
    into = build.touch(1.0, float(middle - 2), 0.0, 4.0, float(middle + 2), 6.0);
    into +>:Fires:+> build.objective("Find the entrance to the supply station");
    late = build.delay(2.0);
    into +>:Fires:+> late;
    late +>:Fires:+> build.objective("Destroy the Strogg logistical transports", False);
    climb = build.touch(float(dx - self.dock), 2.0, 0.0, float(dx), 5.0, float(self.dock + 6));
    spawn_in(
        build,
        dice,
        self.danger,
        climb,
        [[float(self.long) - 3.5, float(middle) + 3.5], [float(dx) + 2.5, float(middle) - 3.5]],
        self.dock,
        180.0,
        True,
    );
    doors_late = build.delay(1.0);
    climb +>:Fires:+> doors_late;
    build.solid(dx + 3, 1, self.dock, self.long - 1, 4, self.dock + 7);
    for x in range(dx + 3, self.long - 3, 4) {
        guard_closet(build, dice, self.danger, x, 3, 1, doors_late, self.dock);
    }
    spawn_in(build, dice, self.danger, climb, [[8.5, float(self.wide) - 3.0]], self.gantry, 0.0);
    for index in range(dice.between(2, 3)) {
        build.foe(
            float(dx) - 6.5 + float(index % 2) * 2.0,
            6.5 + float(index) * 3.0,
            0,
            BUNK1_FOES.pick(dice, self.danger),
            180.0,
        );
    }
    build.foe(6.5, 5.5, 0, "monster_soldier", 0.0, patrol=[[6.5, 5.5], [float(dx) - 6.5, 5.5]]);
    spark_timer(build, float(dx) - 0.1, float(middle) + 4.5, 2.0, 2, 4.0);
    panel_stash(build, 4, 0);
    build.supply(float(self.long) - 2.5, 2.5, self.dock, Q2_HEALTH, "q2");
}

impl CrateStacks.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Crate stacks";
    self.source = BUNK1;
    self.district = level_district(BUNK1);
    self.long = dice.between(28, 30);
    self.wide = dice.between(16, 18);
    self.top = dice.between(9, 10);
    self.tall = self.top + 16;
    self.low = -1;
    self.high = self.tall + 1;
    middle = float(self.wide // 2);
    self.enter = Port(face=2, along=middle, floor=0);
    self.leaves = [
        Port(face=0, along=float(self.wide - 4), floor=self.top),
        Port(face=0, along=4.0, floor=0),
        Port(face=3, along=float(self.long // 2), floor=0),
        Port(face=3, along=10.0, floor=self.top),
    ];
    visitor.place(self);
}

impl CrateStacks.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    middle = self.wide // 2;
    house = build.room(1, 1, 0, self.long - 1, self.wide - 1, self.tall, variant=dice.below(3));
    build.level(house, self.top);
    deck = self.long - 6;
    build.solid(deck, self.wide - 7, 0, self.long - 1, self.wide - 1, self.top);
    x = deck - 2;
    z = self.top - 1;
    while z > 0 and x > 3 {
        build.solid(x, self.wide - 4, 0, x + 2, self.wide - 1, z);
        x -= 2;
        z -= 1;
    }
    build.solid(self.long - 6, 4, self.top - 1, self.long - 2, self.wide - 7, self.top);
    build.solid(6, 1, self.top - 1, self.long - 2, 4, self.top);
    press = build.push(7.0, 1.0, float(self.top) + 1.5, 1);
    for port in onward_ports(self) {
        if port.floor == self.top and port.face == 0 {
            press +>:Fires:+> port_door(build, self, port);
        }
    }
    build.touch(
        float(deck),
        float(self.wide - 7),
        float(self.top),
        float(self.long - 1),
        float(self.wide - 1),
        float(self.top + 6),
        True,
        "The high door is opened from the end of the catwalk",
    );
    crates(build, dice, [[6, 6], [10, 7], [14, 5], [18, 7]], 0);
    ammo_crates(build, [[8, 9], [16, 9], [21, 6]], 0);
    build.doorway(house, self.enter);
    for port in self.taken {
        build.doorway(house, port);
    }
    topped = build.touch(
        float(deck),
        float(self.wide - 7),
        float(self.top),
        float(deck + 2),
        float(self.wide - 1),
        float(self.top + 6),
    );
    spawn_in(build, dice, self.danger, topped, [[12.5, 2.5], [20.5, 2.5]], self.top, 0.0);
    build.solid(self.long // 2 + 3, 1, 0, self.long - 6, 4, 7);
    burst = build.delay(1.5);
    topped +>:Fires:+> burst;
    for x in range(self.long // 2 + 4, self.long - 9, 4) {
        guard_closet(build, dice, self.danger, x, 3, 1, burst, 0);
    }
    build.touch(
        1.0,
        float(middle - 2),
        0.0,
        4.0,
        float(middle + 2),
        6.0,
        True,
        "Climb the crates to the deck",
    );
    floor_press = build.push(float(self.long - 1), 7.5, 1.5, 2);
    for port in onward_ports(self) {
        if port.floor == 0 {
            floor_press +>:Fires:+> port_door(build, self, port);
        }
    }
    for index in range(dice.between(2, 3)) {
        build.foe(
            float(8 + index * 5) + 0.5,
            float(middle) + 0.5,
            0,
            BUNK1_FOES.pick(dice, self.danger),
            0.0,
        );
    }
    build.foe(
        8.5,
        2.5,
        self.top,
        "monster_soldier",
        0.0,
        patrol=[[8.5, 2.5], [float(self.long) - 4.5, 2.5]],
    );
    build.foe(
        float(self.long) - 3.0,
        float(self.wide) - 4.5,
        self.top,
        BUNK1_FOES.pick(dice, self.danger, True),
        180.0,
    );
    spark_timer(build, float(self.long) - 1.1, 6.5, float(self.top) + 2.0, 2, 5.0);
    build.supply(float(self.long) - 2.5, float(self.wide) - 2.5, self.top, Q2_ARMOR, "q2");
    build.supply(2.5, 2.5, 0, Q2_HEALTH, "q2");
}

impl CargoLifts.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Cargo lifts";
    self.source = BUNK1;
    self.district = level_district(BUNK1);
    self.long = dice.between(26, 28);
    self.wide = dice.between(22, 24);
    self.mezzanine = dice.between(11, 12);
    self.tall = 2 * self.mezzanine + 10;
    self.low = -1;
    self.high = self.tall + 1;
    middle = float(self.wide // 2);
    self.enter = Port(face=2, along=middle, floor=0);
    self.leaves = [
        Port(face=0, along=middle, floor=self.mezzanine),
        Port(face=1, along=float(self.long - 5), floor=self.mezzanine),
        Port(face=3, along=8.0, floor=0),
        Port(face=1, along=8.0, floor=0),
        Port(face=0, along=float(self.wide - 4), floor=2 * self.mezzanine),
    ];
    visitor.place(self);
}

impl CargoLifts.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    middle = self.wide // 2;
    hall = build.room(1, 1, 0, self.long - 1, self.wide - 1, self.tall, variant=dice.below(3));
    build.level(hall, self.mezzanine);
    mx = self.long // 2;
    build.solid(mx, 1, self.mezzanine - 1, self.long - 1, self.wide - 1, self.mezzanine);
    step = kit_of(build.district).step;
    for y0 in [3, self.wide - 7] {
        build.put_box(
            {"classname": "func_plat", "height": str(self.mezzanine * 16), "speed": "150"},
            float(mx - 4),
            float(y0),
            float(self.mezzanine) - 0.5,
            float(mx),
            float(y0 + 4),
            float(self.mezzanine),
            step,
        );
        for y in range(y0, y0 + 4) {
            build.keep(hall, mx, y, self.mezzanine);
        }
    }
    build.train(
        [4.0, 4.0, 1.0],
        [
            [float(mx - 4), float(middle - 2), -1.0],
            [float(mx - 4), float(middle - 2), float(self.mezzanine - 1)],
        ],
        60.0,
        3.0,
    );
    for y in range(middle - 2, middle + 2) {
        build.keep(hall, mx, y, self.mezzanine);
    }
    for x in range(mx + 3, self.long - 2, 4) {
        build.solid(x, middle - 1, 0, x + 1, middle, self.mezzanine - 1);
    }
    upper = 2 * self.mezzanine;
    build.solid(self.long - 7, 1, upper - 1, self.long - 1, self.wide - 1, upper);
    build.put_box(
        {"classname": "func_plat", "height": str(self.mezzanine * 16), "speed": "150"},
        float(self.long - 10),
        2.0,
        float(upper) - 0.5,
        float(self.long - 7),
        5.0,
        float(upper),
        step,
    );
    for y in range(2, 5) {
        build.keep(hall, self.long - 7, y, upper);
    }
    build.level(hall, upper);
    build.foe(
        float(self.long) - 3.5,
        float(middle) + 0.5,
        upper,
        BUNK1_FOES.pick(dice, self.danger, True),
        180.0,
    );
    build.supply(float(self.long) - 2.5, float(self.wide) - 2.5, upper, Q2_ARMOR, "q2");
    build.solid(mx + 2, self.wide - 4, 0, mx + 9, self.wide - 1, self.mezzanine - 1);
    locker(build, mx + 3, self.wide - 4, 3, 0, Q2_HEALTH);
    build.solid(mx + 2, 1, 0, self.long - 3, 4, self.mezzanine - 1);
    partition(
        build, hall, mx, 1, mx + 1, self.wide - 1, 0, self.mezzanine - 1, [[middle + 1, middle + 4]]
    );
    if self.wide >= 23 {
        store = side_rooms(build, self.long - 7, 5, 0, 3, 3, 5, 6, False, -1);
        build.supply(store[1][0], store[1][1], 1, Q2_AMMO[dice.below(len(Q2_AMMO))], "q2");
    }
    build.doorway(hall, self.enter);
    for port in self.taken {
        build.doorway(hall, port);
    }
    press = build.push(float(self.long - 1), float(middle) + 4.5, float(self.mezzanine) + 1.5, 2);
    for port in onward_ports(self) {
        if port.floor == 0 {
            press +>:Fires:+> port_door(build, self, port);
        }
    }
    build.touch(
        1.0,
        float(middle - 3),
        0.0,
        4.0,
        float(middle + 3),
        6.0,
        True,
        "The doors below are opened from the mezzanine",
    );
    for x in range(mx + 3, self.long - 6, 4) {
        guard_closet(build, dice, self.danger, x, 3, 1, press, 0);
    }
    for y0 in [3, self.wide - 7] {
        ride = build.touch(float(mx - 4), float(y0), 0.0, float(mx), float(y0 + 4), 6.0);
        spawn_in(
            build,
            dice,
            self.danger,
            ride,
            [[float(self.long) - 4.5, float(y0) + 2.0]],
            self.mezzanine,
            180.0,
            True,
        );
    }
    for index in range(dice.between(3, 4)) {
        build.foe(
            float(3 + index * 3) + 0.5,
            float(middle) + (3.5 if index % 2 == 0 else -3.5),
            0,
            BUNK1_FOES.pick(dice, self.danger),
            0.0,
        );
    }
    build.foe(
        float(mx) + 2.5,
        2.5,
        self.mezzanine,
        "monster_soldier",
        0.0,
        patrol=[[float(mx) + 2.5, 2.5], [float(self.long) - 3.5, 2.5]],
    );
    ammo_crates(build, [[3, 2], [3, self.wide - 3], [mx - 6, middle + 5]], 0);
    spark_timer(build, float(mx) + 0.1, float(middle) + 3.5, float(self.mezzanine) - 3.0, 0, 4.0);
    build.supply(float(self.long) - 2.5, 2.5, self.mezzanine, Q2_HEALTH, "q2");
    build.supply(2.5, 5.5, 0, "ammo_bullets", "q2");
}

impl SubBasement.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Sub-basement";
    self.source = BUNK1;
    self.district = level_district(BUNK1);
    self.long = dice.between(26, 28);
    self.wide = dice.between(18, 20);
    self.deep = dice.between(8, 9);
    self.wall_button = dice.chance(0.4);
    self.tall = dice.between(17, 20);
    self.low = -self.deep - 2;
    self.high = self.tall + 1;
    middle = float(self.wide // 2);
    self.enter = Port(face=2, along=middle, floor=0);
    self.leaves = [
        Port(face=0, along=middle, floor=0),
        Port(face=1, along=float(self.long - 4), floor=0),
        Port(face=3, along=float(self.long - 4), floor=0),
    ];
    visitor.place(self);
}

impl SubBasement.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    middle = self.wide // 2;
    low = -self.deep;
    hall = build.room(1, 1, 0, self.long - 1, self.wide - 1, self.tall, variant=dice.below(3));
    under = build.room(5, 2, low, self.long - 5, self.wide - 2, -1, variant=dice.below(3));
    span = (self.long - 10) // 3;
    chambers = [5 + span, 5 + 2 * span];
    for x in chambers {
        partition(build, under, x, 2, x + 1, self.wide - 2, low, -1, [[middle - 1, middle + 2]], 4);
    }
    for x in [5 + span // 2, 5 + span + span // 2, 5 + 2 * span + span // 2] {
        for y in [5, self.wide - 6] {
            build.solid(x, y, low, x + 1, y + 1, -1);
        }
    }
    flood(build, 5, 2, low, self.long - 5, self.wide - 2, -1);
    wells = [[7, 3], [self.long - 9, self.wide - 6], [self.long // 2 - 1, 3]];
    for at in wells {
        build.widen(hall, at[0], at[1], -1, at[0] + 3, at[1] + 3, 0);
        for dx in range(-1, 4) {
            build.keep(hall, at[0] + dx, at[1] - 1, 0);
            build.keep(hall, at[0] + dx, at[1] + 3, 0);
        }
        for dy in range(3) {
            build.keep(hall, at[0] - 1, at[1] + dy, 0);
            build.keep(hall, at[0] + 3, at[1] + dy, 0);
        }
    }
    split = self.long // 2 + 3;
    partition(build, hall, split, 1, split + 1, self.wide - 1, 0, 8, [[middle - 2, middle + 2]]);
    stores = side_rooms(build, 5, self.wide - 6, 0, 2, 4, 4, 6, True, -1);
    build.supply(stores[0][0], stores[0][1], 1, Q2_AMMO[dice.below(len(Q2_AMMO))], "q2");
    build.doorway(hall, self.enter);
    for port in self.taken {
        build.doorway(hall, port);
    }
    deep = build.push(float(self.long - 5), float(middle) + 0.5, float(low) + 1.5, 2);
    press = build.delay(0.2);
    deep +>:Fires:+> press;
    build.touch(
        1.0,
        float(middle - 2),
        0.0,
        4.0,
        float(middle + 2),
        6.0,
        True,
        "The way on is opened from the flooded basement",
    );
    if self.wall_button {
        build.push(float(self.long - 1), float(middle) + 4.5, 1.5, 2) +>:Fires:+> press;
    }
    for at in wells {
        build.touch(
            float(at[0] - 1),
            float(at[1] - 1),
            0.0,
            float(at[0] + 4),
            float(at[1] + 4),
            6.0,
            True,
            "A well down into the flooded basement",
        );
    }
    for port in onward_ports(self) {
        press +>:Fires:+> port_door(build, self, port);
    }
    late = build.delay(1.5);
    press +>:Fires:+> late;
    spawn_in(
        build,
        dice,
        self.danger,
        late,
        [
            [float(self.long) - 4.5, 3.5],
            [float(self.long) - 4.5, float(self.wide) - 3.5],
            [float(split) - 3.5, float(middle) + 0.5],
        ],
        0,
        180.0,
        True,
    );
    for index in range(dice.between(1, 2)) {
        build.foe(
            float(5 + index * span + span // 2) + 2.5,
            float(middle) + 3.5,
            low + 1,
            "monster_flipper",
            0.0,
        );
    }
    for index in range(dice.between(2, 3)) {
        build.foe(
            float(split + 2 + index * 3) + 0.5,
            float(middle) + (2.5 if index % 2 == 0 else -2.5),
            0,
            BUNK1_FOES.pick(dice, self.danger, index == 0),
            180.0,
        );
    }
    build.foe(
        3.5, 3.5, 0, "monster_soldier", 90.0, patrol=[[3.5, 3.5], [3.5, float(self.wide) - 3.5]]
    );
    ammo_crates(build, [[self.long - 3, 2], [self.long - 3, self.wide - 3]], 0);
    build.secret(
        float(self.long - 9),
        float(self.wide - 6),
        float(low),
        float(self.long - 6),
        float(self.wide - 3),
        float(low + 3),
    );
    build.supply(float(self.long) - 7.5, float(self.wide) - 4.5, low, "item_armor_combat", "q2");
    spark_timer(build, 1.1, float(middle) + 3.5, 3.0, 0, 5.0);
    build.supply(2.5, float(self.wide) - 2.5, 0, Q2_HEALTH, "q2");
}

impl ArmoryVault.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Armory vault (" + ("gold" if self.key == "key_gold" else "silver") + ")";
    self.source = BUNK1;
    self.district = level_district(BUNK1);
    self.long = dice.between(22, 24);
    self.hall_wide = dice.between(16, 18);
    self.wide = self.hall_wide + 4;
    self.tall = dice.between(16, 18);
    self.low = -1;
    self.high = self.tall + 1;
    self.enter = Port(face=2, along=float(self.hall_wide // 2), floor=0);
    self.leaves = [];
    visitor.place(self);
}

impl ArmoryVault.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    side = self.hall_wide - 1;
    cy = side // 2;
    hall = build.room(1, 1, 0, self.long - 1, side, self.tall, variant=dice.below(3));
    build.doorway(hall, self.enter);
    ax = self.long - 7;
    build.solid(ax, 1, 0, ax + 1, side, self.tall);
    build.widen(hall, ax, cy - 2, 0, ax + 1, cy + 2, 7);
    door = build.opened(float(ax), float(cy - 2), 0.0, float(ax + 1), float(cy + 2), 7.0);
    press = build.push(float(ax), float(cy) + 4.5, 1.3, 2);
    opening = told(build, 1.0, "The armory is open");
    press +>:Fires:+> opening;
    opening +>:Fires:+> door;
    crates(build, dice, [[4, 2], [8, side - 3]], 0);
    ammo_crates(build, [[ax - 3, side - 2], [ax + 2, 2]], 0);
    build.solid(ax - 7, 1, 0, ax - 1, 4, 7);
    locker(build, ax - 6, 3, 1, 0, "ammo_grenades");
    key_ambush(
        build,
        self.key,
        float(self.long) - 3.0,
        float(cy) + 0.5,
        0,
        side,
        0,
        [3, ax - 5],
        [BUNK1_FOES.pick(dice, self.danger, True), BUNK1_FOES.pick(dice, self.danger)],
    );
    taken = build.touch(
        float(self.long - 5), float(cy - 2), 0.0, float(self.long - 1), float(cy + 3), 6.0
    );
    spawn_in(
        build,
        dice,
        self.danger,
        taken,
        [[float(ax) - 4.5, float(cy) + 0.5], [3.5, float(cy) - 3.5]],
        0,
        0.0,
        True,
    );
    build.touch(1.0, float(cy - 2), 0.0, 4.0, float(cy + 2), 6.0) +>:Fires:+> build.objective(
        "Take the key from the armory"
    );
    build.foe(float(self.long) - 3.0, 2.5, 0, BUNK1_FOES.pick(dice, self.danger), 180.0);
    build.foe(
        3.5,
        float(side) - 5.5,
        0,
        "monster_soldier",
        0.0,
        patrol=[[3.5, float(side) - 5.5], [float(ax) - 2.5, float(side) - 5.5]],
    );
    spark_timer(build, float(ax) - 0.1, float(cy) - 4.0, 4.0, 2, 4.0);
    build.supply(float(self.long) - 3.0, float(side) - 2.5, 0, Q2_ARMOR, "q2");
    build.supply(2.5, float(cy) + 3.5, 0, Q2_HEALTH, "q2");
}

impl DepotExit.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Depot exit" + (" (" + self.key[4:] + " door)" if self.key else "");
    self.source = BUNK1;
    self.district = level_district(BUNK1);
    self.long = dice.between(28, 30);
    self.wide = dice.between(16, 18);
    self.dock = dice.between(4, 5);
    self.tall = dice.between(28, 32);
    self.low = -1;
    self.high = self.tall + 1;
    self.enter = Port(face=2, along=float(self.wide // 2), floor=0);
    self.leaves = [];
    visitor.place(self);
}

impl DepotExit.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    middle = self.wide // 2;
    wall = 8;
    court = gate_into(
        build, dice, self.enter, self.long, self.wide, wall, 0, self.tall, self.key, True
    );
    dx = self.long - 12;
    build.solid(dx, 1, 0, self.long - 1, self.wide - 1, self.dock);
    stair(build, dx - self.dock, middle - 2, 0, 0, self.dock, 4);
    for y in range(middle - 2, middle + 2) {
        build.keep(court, dx, y, self.dock);
    }
    bay = self.long - 6;
    build.solid(bay - 1, 1, self.dock, self.long - 1, self.wide - 1, self.tall);
    bay_room = build.room(
        bay, middle - 3, self.dock, self.long - 1, middle + 3, self.dock + 8, variant=dice.below(3)
    );
    build.widen(bay_room, bay - 1, middle - 2, self.dock, bay, middle + 2, self.dock + 7);
    build.way_out(float(self.long) - 3.5, float(middle), self.dock);
    door = build.opened(
        float(bay - 1),
        float(middle - 2),
        float(self.dock),
        float(bay),
        float(middle + 2),
        float(self.dock + 7),
    );
    press = build.push(float(bay - 1), float(middle) + 3.5, float(self.dock) + 1.5, 2);
    blow = told(build, 1.2, "The transports are destroyed");
    press +>:Fires:+> blow;
    blow +>:Fires:+> door;
    hulks = build.cue([], "transports");
    for y0 in [2, self.wide - 6] {
        fields = {"classname": "func_explosive", "asset_game": "q2"};
        build.put_box(
            fields,
            float(dx - 9),
            float(y0),
            0.0,
            float(dx - 5),
            float(y0 + 4),
            4.0,
            kit_of(build.district).wall,
        );
        hulks.items.append(fields);
    }
    blow +>:Fires:+> hulks;
    blast_chain(
        build,
        press,
        [
            [float(dx) - 7.0, 4.0, 2.0],
            [float(dx) - 7.0, float(self.wide) - 4.0, 2.0],
            [float(dx) - 3.0, float(middle) + 0.5, 6.0],
        ],
    );
    spawn_in(
        build,
        dice,
        self.danger,
        press,
        [[float(dx) - 2.5, 3.5], [float(dx) - 2.5, float(self.wide) - 3.5]],
        0,
        180.0,
        True,
    );

    build.touch(
        float(dx - self.dock),
        float(middle - 2),
        0.0,
        float(dx),
        float(middle + 2),
        float(self.dock + 6),
        True,
        "Destroy the transports from the dock's console",
    );
    for index in range(dice.between(2, 3)) {
        build.foe(
            float(wall) - 3.5,
            2.5 + float(index) * 4.0,
            0,
            BUNK1_FOES.pick(dice, self.danger, index == 0),
            180.0,
        );
    }
    build.foe(float(dx) - 3.5, 2.5, 0, BUNK1_FOES.pick(dice, self.danger, True), 180.0);
    build.foe(
        float(dx) + 2.5,
        float(self.wide) - 2.5,
        self.dock,
        "monster_soldier",
        270.0,
        patrol=[[float(dx) + 2.5, float(self.wide) - 2.5], [float(dx) + 2.5, 2.5]],
    );
    build.supply(2.5, 2.5, 0, Q2_HEALTH, "q2");
}

impl make_bunk1(name: str, key: str) -> Prefab {
    if name == "dock" {
        return LoadingDock();
    }
    if name == "crates" {
        return CrateStacks();
    }
    if name == "lifts" {
        return CargoLifts();
    }
    if name == "basement" {
        return SubBasement();
    }
    if name == "armory" {
        return ArmoryVault(key=key or "key_silver");
    }
    return DepotExit(key=key);
}
