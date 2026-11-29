impl laser_wall(
    build: Raising,
    cue: Cue,
    line: int,
    start: int,
    finish: int,
    high: float,
    every: int,
    direction: int,
) {
    inset = 0.2 if direction in [0, 1] else -0.2;
    for at in range(start, finish, every) {
        shooter = build.spikes(float(at) + 0.5, float(line) + inset, high, direction);
        for item in shooter.items {
            item["spawnflags"] = "2";
        }
        cue +>:Fires:+> shooter;
    }
}

impl wet_niche(build: Raising, x0: int, y0: int, x1: int, y1: int, z0: int, z1: int, reward: str) {
    build.room(x0, y0, z0, x1, y1, z1);
    flood(build, x0, y0, z0, x1, y1, z1);
    build.secret(float(x0), float(y0), float(z0), float(x1), float(y1), float(z1));
    build.supply(float(x0 + x1) * 0.5, float(y0 + y1) * 0.5, z0, reward);
}

impl barrier(build: Raising, long: int, wide: int, port: Port) -> Cue {
    seal = port_gate(build, long, wide, port);
    for item in seal.items {
        item["message"] = "This barrier opens elsewhere..";
    }
    return seal;
}

impl InstallationDock.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Installation dock";
    self.source = E2M1;
    self.district = level_district(E2M1);
    self.long = dice.between(28, 32);
    self.wide = dice.between(20, 22);
    self.tall = dice.between(16, 20);
    self.bridged = dice.chance(0.5);
    self.low = -14;
    self.high = self.tall + 1;
    middle = self.wide // 2;
    self.enter = Port(face=2, along=float(middle), floor=0);
    self.leaves = [
        Port(face=0, along=4.0, floor=0),
        Port(face=3, along=float(self.long - 6), floor=0),
        Port(face=1, along=float(self.long - 5), floor=self.deck),
    ];
    visitor.place(self);
}

impl InstallationDock.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    middle = self.wide // 2;
    dock = build.room(1, 1, 0, self.long - 1, self.wide - 1, self.tall, variant=dice.below(3));
    build.level(dock, self.deck);
    build.pool(6, middle - 3, -8, self.long - 4, middle + 4, 0, 2);
    for step in range(8) {
        build.solid(self.long - 5 - step, middle + 2, -8, self.long - 4 - step, middle + 4, -step);
    }
    sump(build, self.long // 2, middle - 1, -13, -8, 2);
    build.room(14, middle - 6, -7, 17, middle - 3, -3);
    flood(build, 14, middle - 6, -7, 17, middle - 3, -3);
    build.secret(14.0, float(middle - 6), -7.0, 17.0, float(middle - 3), -3.0);
    build.supply(15.5, float(middle) - 5.0, -7, "item_armor2");
    slab(build, 10, middle - 3, 13, middle + 4, 0);
    far_bridge = self.long // 2 + 3;
    if self.bridged {
        drawn = build.drawn(
            float(far_bridge), float(middle - 3), float(far_bridge + 3), float(middle + 4), 0, 9
        );
    } else {
        slab(build, far_bridge, middle - 3, far_bridge + 3, middle + 4, 0);
    }
    for x in [10, far_bridge] {
        keep_box(build, dock, x, middle - 4, x + 3, middle - 3, 0);
        keep_box(build, dock, x, middle + 4, x + 3, middle + 5, 0);
    }
    deck_x = self.long - 10;
    deck_y = self.wide - 6;
    slab(build, deck_x, deck_y, self.long - 1, self.wide - 1, self.deck);
    arcade(build, deck_y, deck_x + 2, self.long - 2, 0, self.deck - 1, 3, False);
    stair(build, deck_x - self.deck, deck_y + 1, 0, 0, self.deck, 3);
    keep_box(build, dock, deck_x - 1, deck_y, deck_x + 1, deck_y + 4, self.deck);
    onto = build.touch(
        float(deck_x),
        float(deck_y),
        float(self.deck),
        float(deck_x + 3),
        float(self.wide - 1),
        float(self.deck + 6),
    );
    if self.bridged {
        onto +>:Fires:+> drawn;
    }
    build.doorway(dock, self.enter);
    for port in self.taken {
        build.doorway(dock, port);
        if port.floor == 0 {
            onto +>:Fires:+> barrier(build, self.long, self.wide, port);
        }
    }
    build.start(2.5, float(middle) + 0.5, 0, 0.0);
    build.supply(2.5, 2.5, 0, "item_shells");
    build.foe(8.5, 2.5, 0, "monster_army", 0.0, patrol=[[8.5, 2.5], [float(self.long) - 4.5, 2.5]]);
    build.foe(
        8.5,
        float(self.wide) - 2.5,
        0,
        "monster_army",
        0.0,
        patrol=[[8.5, float(self.wide) - 2.5], [float(deck_x) - 7.5, float(self.wide) - 2.5]],
    );
    garage = build.waiting();
    onto +>:Fires:+> garage;
    for index in range(dice.between(1, 2)) {
        build.foe(
            float(self.long) - 3.5 - float(index) * 3.0,
            float(self.wide) - 3.5,
            0,
            "monster_dog",
            180.0,
            waits=garage,
        );
    }
    for index in range(dice.between(1, 2)) {
        build.foe(float(14 + index * 4) + 0.5, 4.5, 0, E2M1_FOES.pick(dice, self.danger), 180.0);
    }
    build.foe(
        float(self.long) - 4.5,
        float(self.wide) - 3.0,
        self.deck,
        E2M1_FOES.pick(dice, self.danger, True),
        180.0,
    );
    build.supply(float(self.long) - 2.5, float(self.wide) - 2.5, self.deck, "item_health");
}

impl FloodedTunnels.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Flooded tunnels";
    self.source = E2M1;
    self.district = level_district(E2M1);
    self.long = dice.between(26, 30);
    self.wide = dice.between(14, 16);
    self.tall = dice.between(15, 18);
    self.deep = dice.between(8, 9);
    self.walled = dice.chance(0.5);
    self.low = -self.deep - 6;
    self.high = self.tall + 1;
    self.enter = Port(face=2, along=float(self.wide // 2), floor=0);
    self.leaves = [
        Port(face=0, along=float(self.wide // 2), floor=0),
        Port(face=3, along=float(self.long - 3), floor=0),
    ];
    visitor.place(self);
}

impl FloodedTunnels.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    tunnel = build.room(1, 1, 0, self.long - 1, self.wide - 1, self.tall, variant=dice.below(3));
    x0 = 5;
    x1 = self.long - 5;
    build.pool(x0, 1, -self.deep, x1, self.wide - 1, 0, 2);
    stair(build, x1 - self.deep, 1, -self.deep, 0, self.deep, 3);
    sump(build, x0 + 4, self.wide - 5, -self.deep - 5, -self.deep, 3);
    build.solid(10, 1, -2, 11, self.wide - 1, self.tall);
    if self.walled {
        build.touch(
            1.0, 1.0, 0.0, 4.0, float(self.wide - 1), 6.0, True, "The way on is under the water"
        );
        walk_x0 = 11;
    } else {
        build.widen(tunnel, 10, self.wide - 4, 0, 11, self.wide - 1, 8);
        build.rising_door(10.0, float(self.wide - 4), 0.0, 11.0, float(self.wide - 1), 8.0, {});
        walk_x0 = 5;
    }
    slab(build, walk_x0, self.wide - 4, x1, self.wide - 1, 0);
    keep_box(build, tunnel, walk_x0, self.wide - 5, x1, self.wide - 4, 0);
    slab(build, 11, 1, x1 - self.deep - 1, 4, 0);
    keep_box(build, tunnel, 11, 4, x1 - self.deep - 1, 5, 0);
    for gx in range(14, x1 - self.deep - 2, 6) {
        slab(build, gx, 4, gx + 2, self.wide - 4, 0);
    }
    wet_niche(build, x1, 5, x1 + 2, 8, -self.deep, -self.deep + 3, "item_armor1");
    build.doorway(tunnel, self.enter);
    for port in self.taken {
        build.doorway(tunnel, port);
    }
    for index in range(dice.between(1, 2)) {
        build.foe(
            float(13 + index * 6) + 0.5,
            float(self.wide // 2) - 1.5,
            -self.deep + 1,
            "monster_fish",
            0.0,
        );
    }
    out = build.touch(float(x1 - 2), 1.0, -2.0, float(x1 + 2), float(self.wide - 1), 6.0);
    guards = build.waiting();
    out +>:Fires:+> guards;
    for index in range(dice.between(2, 3)) {
        build.foe(
            float(x1) + 2.5,
            3.5 + float(index) * 3.0,
            0,
            E2M1_FOES.pick(dice, self.danger, index == 0),
            180.0,
            waits=guards,
        );
    }
    build.foe(
        2.5, 2.5, 0, "monster_army", 90.0, patrol=[[2.5, 2.5], [2.5, float(self.wide) - 2.5]]
    );
    build.foe(
        float(walk_x0) + 2.5,
        float(self.wide) - 2.5,
        0,
        "monster_army",
        0.0,
        patrol=[
            [float(walk_x0) + 2.5, float(self.wide) - 2.5],
            [float(x1) - 1.5, float(self.wide) - 2.5],
        ],
    );
    build.supply(2.5, float(self.wide) - 2.5, 0, "item_health");
    build.supply(float(self.long) - 2.5, float(self.wide) - 2.5, 0, "item_spikes");
}

impl PumpingStation.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Pumping station";
    self.source = E2M1;
    self.district = level_district(E2M1);
    self.long = dice.between(26, 30);
    self.wide = dice.between(22, 26);
    self.tall = dice.between(24, 28);
    self.walk = dice.between(9, 10);
    self.low = -14;
    self.high = self.tall + 1;
    middle = float(self.wide // 2);
    self.enter = Port(face=2, along=middle, floor=0);
    self.leaves = [
        Port(face=0, along=middle, floor=0),
        Port(face=1, along=float(self.long // 2), floor=self.walk),
        Port(face=3, along=float(self.long // 2), floor=0),
        Port(face=0, along=float(self.wide - 3), floor=self.walk),
    ];
    visitor.place(self);
}

impl PumpingStation.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    middle = self.wide // 2;
    hall = build.room(1, 1, 0, self.long - 1, self.wide - 1, self.tall, variant=dice.below(3));
    build.level(hall, self.walk);
    build.pool(8, 7, -8, self.long - 8, self.wide - 7, 0, 2);
    gantry = self.long // 2 - 3;
    pillars(
        build,
        12,
        9,
        self.long - 9,
        self.wide - 8,
        -8,
        3,
        3,
        [
            [7, 6, 12, self.wide - 6],
            [gantry - 1, 6, gantry + 4, self.wide - 6],
            [gantry + 2, self.wide - 11, self.long - 10, self.wide - 6],
        ],
    );
    sump(build, self.long // 2, middle, -13, -8, 2);
    gx = self.long // 2 - 3;
    slab(build, gx, 7, gx + 3, self.wide - 7, 0);
    keep_box(build, hall, gx, 6, gx + 3, 8, 0);
    keep_box(build, hall, gx, self.wide - 8, gx + 3, self.wide - 6, 0);
    slab(build, gx + 6, 4, gx + 9, self.wide - 4, self.walk);
    keep_box(build, hall, gx + 6, 3, gx + 9, 5, self.walk);
    keep_box(build, hall, gx + 6, self.wide - 5, gx + 9, self.wide - 3, self.walk);
    build.train(
        [3.0, 3.0, 1.0],
        [
            [float(gx + 3), float(self.wide - 10), -1.0],
            [float(self.long - 11), float(self.wide - 10), -1.0],
        ],
        80.0,
        2.0,
    );
    wet_niche(build, self.long - 8, 9, self.long - 6, 12, -8, -5, "item_armor2");
    under = self.walk - 1;
    build.solid(1, 1, under, self.long - 1, 4, self.walk);
    build.solid(1, self.wide - 4, under, self.long - 1, self.wide - 1, self.walk);
    build.solid(1, 4, under, 4, self.wide - 4, self.walk);
    build.solid(self.long - 4, 4, under, self.long - 1, self.wide - 4, self.walk);
    for corner in [[4, 4], [self.long - 6, self.wide - 6]] {
        lift(build, corner[0], corner[1], corner[0] + 2, corner[1] + 2, 0, self.walk);
        keep_box(
            build, hall, corner[0] - 1, corner[1] - 1, corner[0] + 3, corner[1] + 3, self.walk
        );
    }
    press = build.push(float(self.long - 1), float(middle) - 5.5, float(self.walk) + 1.2, 2);
    build.doorway(hall, self.enter);
    for port in self.taken {
        build.doorway(hall, port);
        if port.floor == 0 {
            press +>:Fires:+> barrier(build, self.long, self.wide, port);
        }
    }
    nearing = build.touch(5.0, 6.0, 0.0, 8.0, float(self.wide - 6), 6.0);
    nearing +>:Fires:+> build.summon(
        2, 2, -9, "monster_enforcer", 2.5, float(middle) + 0.5, self.walk, 0.0
    );
    if self.danger > 0.3 {
        nearing +>:Fires:+> build.summon(
            self.long - 5,
            2,
            -9,
            "monster_enforcer",
            float(self.long) - 2.5,
            float(middle) - 2.5,
            self.walk,
            180.0,
        );
    }
    for index in range(dice.between(2, 3)) {
        build.foe(
            float(self.long // 2 + index * 3) + 0.5, 5.0, 0, E2M1_FOES.pick(dice, self.danger), 0.0
        );
    }
    build.foe(
        6.5,
        float(self.wide) - 2.5,
        self.walk,
        "monster_army",
        0.0,
        patrol=[[6.5, float(self.wide) - 2.5], [float(self.long) - 6.5, float(self.wide) - 2.5]],
    );
    build.foe(
        float(self.long) - 6.5,
        2.5,
        self.walk,
        "monster_enforcer",
        180.0,
        patrol=[[float(self.long) - 6.5, 2.5], [6.5, 2.5]],
    );
    build.foe(float(self.long) - 5.5, 5.5, 0, E2M1_FOES.pick(dice, self.danger), 180.0);
    if dice.chance(0.5) {
        build.foe(float(self.long // 2) + 1.5, float(middle) + 1.5, -6, "monster_fish", 0.0);
    }
    build.supply(2.5, float(self.wide) - 2.5, self.walk, "item_health");
    build.supply(float(self.long) - 2.5, 2.5, self.walk, "item_armor1");
}

impl Sluice.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Sluice";
    self.source = E2M1;
    self.district = level_district(E2M1);
    self.long = dice.between(28, 32);
    self.wide = dice.between(18, 20);
    self.tall = dice.between(23, 27);
    self.broken = dice.chance(0.5);
    self.low = -self.deep - 6;
    self.high = self.tall + 1;
    mid = self.wide // 2;
    self.enter = Port(face=2, along=float(mid), floor=0);
    self.leaves = [
        Port(face=0, along=float(mid), floor=0),
        Port(face=3, along=float(self.long - 3), floor=0),
        Port(face=0, along=float(self.wide - 3), floor=8),
    ];
    visitor.place(self);
}

impl Sluice.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    mid = self.wide // 2;
    d = self.deep;
    hall = build.room(1, 1, 0, self.long - 1, self.wide - 1, self.tall, variant=dice.below(3));
    build.level(hall, 8);
    build.pool(5, 1, -d, self.long - 5, self.wide - 1, 0, 2);
    for step in range(d) {
        build.solid(
            self.long - 6 - step, self.wide - 5, -d, self.long - 5 - step, self.wide - 2, -step
        );
    }
    sump(build, self.long // 2, mid - 1, -d - 5, -d, 3);
    wet_niche(build, self.long - 5, mid - 2, self.long - 3, mid + 1, -d, -d + 3, "item_armor1");
    gap = self.long // 2;
    if self.broken {
        slab(build, 5, 1, gap - 2, 4, 0);
        slab(build, gap + 2, 1, self.long - 5, 4, 0);
        keep_box(build, hall, gap - 3, 1, gap + 3, 4, 0);
    } else {
        slab(build, 5, 1, self.long - 5, 4, 0);
    }
    keep_box(build, hall, 5, 4, self.long - 5, 5, 0);
    for gx in [self.long // 3, 2 * self.long // 3] {
        slab(build, gx, 4, gx + 3, self.wide - 6, 0);
    }
    slab(build, 5, self.wide - 5, self.long - 1, self.wide - 1, 8);
    lift(build, 1, self.wide - 5, 4, self.wide - 2, 0, 8);
    keep_box(build, hall, 1, self.wide - 6, 6, self.wide - 1, 8);
    keep_box(build, hall, 1, self.wide - 6, 5, self.wide - 1, 0);
    keep_box(build, hall, self.long - 9, self.wide - 6, self.long - 5, self.wide - 5, 8);
    press = build.push(float(gap) + 0.5, float(self.wide - 1), 9.2, 3);
    if not self.broken {
        press +>:Fires:+> build.sinking(float(self.long - 9), 1.0, float(self.long - 8), 4.0, 8, 8);
    }
    build.doorway(hall, self.enter);
    for port in self.taken {
        build.doorway(hall, port);
        if port.floor == 0 {
            press +>:Fires:+> barrier(build, self.long, self.wide, port);
        }
    }
    build.touch(
        1.0, 1.0, 0.0, 4.0, float(self.wide - 6), 6.0, True, "This barrier opens elsewhere.."
    );
    halfway = build.touch(
        float(gap - 1), float(self.wide - 5), 8.0, float(gap + 2), float(self.wide - 1), 14.0
    );
    guards = build.waiting();
    halfway +>:Fires:+> guards;
    halfway +>:Fires:+> build.summon(
        1, 1, -9, E2M1_FOES.pick(dice, self.danger, True), 7.5, 2.5, 0, 0.0
    );
    for index in range(dice.between(2, 3)) {
        build.foe(
            float(self.long) - 2.5,
            4.5 + float(index) * 3.0,
            0,
            E2M1_FOES.pick(dice, self.danger, index == 0),
            180.0,
            waits=guards,
        );
    }
    build.foe(
        7.5,
        float(self.wide) - 3.0,
        8,
        "monster_army",
        0.0,
        patrol=[[7.5, float(self.wide) - 3.0], [float(self.long) - 7.5, float(self.wide) - 3.0]],
    );
    build.foe(6.5, 2.5, 0, "monster_dog", 0.0, patrol=[[6.5, 2.5], [float(gap) - 3.5, 2.5]]);
    for index in range(dice.between(1, 2)) {
        build.foe(float(8 + index * 6) + 0.5, float(mid) + 0.5, -d + 2, "monster_fish", 0.0);
    }
    build.supply(2.5, 2.5, 0, "item_health");
    build.supply(float(self.long) - 2.5, float(self.wide) - 2.5, 0, "item_spikes");
}

impl LaserCorridor.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Laser corridor";
    self.source = E2M1;
    self.district = level_district(E2M1);
    self.long = dice.between(26, 30);
    self.wide = dice.between(13, 15);
    self.tall = dice.between(15, 18);
    self.jog = dice.chance(0.5);
    self.low = -12;
    self.high = self.tall + 1;
    mid = self.wide // 2;
    self.enter = Port(face=2, along=float(mid), floor=0);
    self.leaves = [Port(face=0, along=float(mid), floor=0), Port(face=0, along=3.0, floor=0)];
    visitor.place(self);
}

impl LaserCorridor.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    mid = self.wide // 2;
    hall = build.room(1, 1, 0, self.long - 1, self.wide - 1, self.tall, variant=dice.below(3));
    build.pool(4, 1, -6, self.long - 4, self.wide - 1, 0, 2, False, False);
    for step in range(6) {
        build.solid(4 + step, 1, -6, 5 + step, 3, -step);
        build.solid(self.long - 5 - step, 1, -6, self.long - 4 - step, 3, -step);
    }
    sump(build, self.long // 2, 2, -11, -6, 2);
    wet_niche(
        build, self.long - 4, self.wide - 4, self.long - 2, self.wide - 2, -6, -3, "item_health"
    );
    if self.jog {
        third = self.long // 3;
        slab(build, 4, mid - 2, third + 2, mid + 2, 0);
        slab(build, third - 2, mid - 2, third + 2, self.wide - 1, 0);
        slab(build, third - 2, self.wide - 5, 2 * third + 2, self.wide - 1, 0);
        slab(build, 2 * third - 2, mid - 2, 2 * third + 2, self.wide - 1, 0);
        slab(build, 2 * third - 2, mid - 2, self.long - 4, mid + 2, 0);
        build.solid(third + 3, mid - 2, -6, 2 * third - 3, mid + 1, self.tall);
    } else {
        slab(build, 4, mid - 2, self.long - 4, mid + 2, 0);
    }
    third = self.long // 3;
    walking = build.touch(
        float(third), 1.0, -2.0, float(2 * third), float(self.wide - 1), 6.0, False
    );
    laser_wall(build, walking, 1, third + 1, 2 * third, 1.5, 3, 1);
    laser_wall(build, walking, self.wide - 1, third + 2, 2 * third, 2.5, 3, 3);
    build.doorway(hall, self.enter);
    for port in self.taken {
        build.doorway(hall, port);
    }
    far = build.waiting();
    walking +>:Fires:+> far;
    for index in range(dice.between(2, 3)) {
        build.foe(
            float(self.long) - 2.5,
            3.5 + float(index) * 3.0,
            0,
            E2M1_FOES.pick(dice, self.danger, index == 0),
            180.0,
            waits=far,
        );
    }
    build.foe(
        2.5, 2.5, 0, "monster_army", 90.0, patrol=[[2.5, 2.5], [2.5, float(self.wide) - 2.5]]
    );
    if dice.chance(0.5) {
        build.foe(float(self.long // 2) + 0.5, 2.5, -5, "monster_fish", 0.0);
    }
    build.supply(float(self.long) - 2.5, float(self.wide) - 2.5, 0, "item_health");
}

impl KeyLab.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Key lab (" + ("gold" if self.key == "key_gold" else "silver") + ")";
    self.source = E2M1;
    self.district = level_district(E2M1);
    self.long = dice.between(20, 22);
    self.hall_wide = dice.between(16, 18);
    self.wide = self.hall_wide + 4;
    self.tall = dice.between(15, 17);
    self.shot = dice.chance(0.5);
    self.low = -9;
    self.high = self.tall + 1;
    self.enter = Port(face=2, along=float(self.hall_wide // 2), floor=0);
    self.leaves = [];
    visitor.place(self);
}

impl KeyLab.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    side = self.hall_wide - 1;
    lab = build.room(1, 1, 0, self.long - 1, side, self.tall, variant=dice.below(3));
    build.level(lab, 7);
    build.doorway(lab, self.enter);
    x0 = 6;
    x1 = self.long - 3;
    build.pool(x0, 3, -3, x1, side - 2, 0, 3);
    cx = (x0 + x1) // 2;
    cy = side // 2;
    build.solid(cx - 1, cy - 1, -3, cx + 2, cy + 2, 0);
    span = build.drawn(float(x0), float(cy - 1), float(cx - 1), float(cy + 2), 0, 4);
    if self.shot {
        build.push(1.0, float(cy - 4) + 0.5, 2.0, 0, True) +>:Fires:+> span;
    } else {
        build.solid(x0 - 2, cy - 4, 0, x0 - 1, cy - 3, 4);
        build.push(float(x0 - 1), float(cy) - 3.5, 1.3, 0) +>:Fires:+> span;
    }
    for y in range(cy - 1, cy + 2) {
        build.keep(lab, x0 - 1, y, 0);
    }
    slab(build, x0, 1, self.long - 1, 4, 7);
    slab(build, self.long - 4, 4, self.long - 1, side, 7);
    lift(build, 2, 1, 5, 4, 0, 7);
    keep_box(build, lab, 1, 1, 7, 5, 7);
    keep_box(build, lab, 1, 1, 6, 5, 0);
    taken = key_cue(build, self.key, float(cx) + 0.5, float(cy) + 0.5, 0);
    closets(
        build,
        taken,
        side,
        [3, self.long - 7],
        0,
        1,
        [E2M1_FOES.pick(dice, self.danger, True), E2M1_FOES.pick(dice, self.danger)],
    );
    taken +>:Fires:+> build.summon(
        2, side - 5, -8, "monster_enforcer", 3.5, float(side) - 2.5, 0, 0.0
    );
    gallery = build.waiting();
    taken +>:Fires:+> gallery;
    build.foe(
        float(self.long) - 2.5,
        float(cy) + 0.5,
        7,
        E2M1_FOES.pick(dice, self.danger, True),
        180.0,
        waits=gallery,
    );
    build.foe(
        float(x0) + 2.5,
        2.5,
        7,
        "monster_army",
        0.0,
        patrol=[[float(x0) + 2.5, 2.5], [float(self.long) - 5.5, 2.5]],
    );
    build.foe(
        float(self.long) - 2.5, float(side) - 2.5, 0, E2M1_FOES.pick(dice, self.danger, True), 180.0
    );
    build.supply(2.5, float(side) - 2.5, 0, "item_health");
}

impl SlipgateBunker.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Slipgate bunker" + (" (" + self.key[4:] + " door)" if self.key else "");
    self.source = E2M1;
    self.district = level_district(E2M1);
    self.long = dice.between(26, 28);
    self.wide = dice.between(14, 16);
    self.tall = dice.between(13, 15);
    self.low = -12;
    self.high = self.tall + 1;
    self.enter = Port(face=2, along=float(self.wide // 2), floor=0);
    self.leaves = [];
    visitor.place(self);
}

impl SlipgateBunker.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    middle = self.wide // 2;
    wall = self.long - 11;
    hall = build.room(1, 1, 0, wall, self.wide - 1, self.tall, variant=dice.below(3));
    bunker = build.room(
        wall + 1, 1, -4, self.long - 1, self.wide - 1, self.tall - 2, variant=dice.below(3)
    );
    build.doorway(hall, self.enter);
    build.pool(5, 1, -6, wall - 2, self.wide - 1, 0, 2, False, False);
    for step in range(6) {
        build.solid(5 + step, 1, -6, 6 + step, 3, -step);
        build.solid(wall - 3 - step, self.wide - 3, -6, wall - 2 - step, self.wide - 1, -step);
    }
    slab(build, 5, middle - 2, wall - 2, middle + 2, 0);
    wet_niche(build, wall - 2, 4, wall, 6, -6, -3, "item_armor1");
    build.widen(bunker, wall, middle - 2, 0, wall + 1, middle + 2, 8);
    stair(build, wall + 4, middle - 2, -4, 2, 4, 4);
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
    build.way_out(float(self.long) - 4.0, float(middle), -4);
    nearing = build.touch(
        float(wall + 5), 1.0, -4.0, float(self.long - 6), float(self.wide - 1), 2.0, False
    );
    laser_wall(build, nearing, 1, wall + 6, self.long - 6, -2.5, 2, 1);
    head = build.touch(
        float(wall - 3), float(middle - 2), 0.0, float(wall), float(middle + 2), 6.0
    );
    head +>:Fires:+> build.summon(1, 1, -11, "monster_enforcer", 3.5, float(middle) + 0.5, 0, 0.0);
    for index in range(dice.between(2, 3)) {
        build.foe(
            float(wall) - 3.5,
            2.5 + float(index) * 4.0,
            0,
            E2M1_FOES.pick(dice, self.danger, index == 0),
            180.0,
        );
    }
    for index in range(dice.between(1, 2)) {
        build.foe(
            float(self.long) - 3.5,
            2.5 + float(index) * (float(self.wide) - 5.0),
            -4,
            E2M1_FOES.pick(dice, self.danger, True),
            180.0,
        );
    }
    build.foe(
        3.5, 2.5, 0, "monster_army", 90.0, patrol=[[3.5, 2.5], [3.5, float(self.wide) - 2.5]]
    );
    build.supply(2.5, 2.5, 0, "item_health");
}

impl make_e2m1(name: str, key: str) -> Prefab {
    if name == "dock" {
        return InstallationDock();
    }
    if name == "tunnels" {
        return FloodedTunnels();
    }
    if name == "station" {
        return PumpingStation();
    }
    if name == "sluice" {
        return Sluice();
    }
    if name == "lasers" {
        return LaserCorridor();
    }
    if name == "lab" {
        return KeyLab(key=key or "key_silver");
    }
    return SlipgateBunker(key=key);
}
