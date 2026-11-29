impl GunYard.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Gun yard";
    self.source = BIGGUN;
    self.district = level_district(BIGGUN);
    self.long = dice.between(32, 36);
    self.wide = dice.between(24, 28);
    self.barrel = dice.between(14, 17);
    self.tall = self.barrel + dice.between(8, 10);
    self.porch = 5;
    self.fence_x = dice.between(self.long // 2 - 3, self.long // 2 + 2);
    self.low = -2;
    self.high = self.tall + 1;
    cy = float(self.wide // 2);
    self.enter = Port(face=2, along=cy, floor=0);
    self.leaves = [
        Port(face=0, along=cy, floor=self.porch),
        Port(face=0, along=cy, floor=self.barrel + 3),
        Port(face=1, along=float(self.long // 2 - 6), floor=0),
        Port(face=3, along=float(self.long // 2 - 6), floor=0),
    ];
    visitor.place(self);
}

impl GunYard.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    cy = self.wide // 2;
    b = self.barrel;
    top = b + 3;
    yard = build.room(
        1, 1, 0, self.long - 1, self.wide - 1, self.tall, variant=dice.below(3), sky=True
    );
    build.level(yard, self.porch);
    build.level(yard, top);
    sunken(build, yard, self.fence_x + 1, 1, self.long - 12, self.wide - 1, 0);
    sunken(build, yard, 1, cy + 3, self.fence_x, self.wide - 1, 0);
    build.solid(6, cy - 2, b, self.long - 1, cy + 2, top);
    bx = self.long - 7;
    build.solid(bx, 1, 0, self.long - 1, self.wide - 1, self.porch);
    stair(build, bx - self.porch, cy - 6, 0, 0, self.porch, 3);
    keep_box(build, yard, bx, cy - 6, bx + 1, cy - 3, self.porch);
    plat(build, yard, bx - 4, cy + 2, bx - 1, cy + 5, 0, top);
    stash(build, bx, cy + 6, 0, True, -1, Q2_ARMOR);
    crate_pile(build, 2, self.wide - 3, -1, 0, 2);
    open_ways(build, yard, self);
    build.start(2.5, float(cy) + 0.5, 0, 0.0);
    build.supply(2.5, float(cy) - 1.5, 0, "ammo_bullets", "q2");
    mission = build.touch(1.0, float(cy - 3), 0.0, 5.0, float(cy + 3), 8.0);
    mission +>:Fires:+> build.objective("Destroy Big Gun.");
    mission +>:Fires:+> build.objective("Eliminate all resistance.", False);
    fx = self.fence_x;
    build.solid(fx, 1, 0, fx + 1, 3, 8);
    build.solid(fx, self.wide - 3, 0, fx + 1, self.wide - 1, 8);
    beams: list[Cue] = [];
    for z in [1.2, 2.8, 4.4] {
        beams.append(
            laser(build, float(fx) + 0.5, 3.1, z, float(fx) + 0.5, float(self.wide) - 3.1, z)
        );
    }
    lockdown = build.push(float(fx), 2.0, 6.0, 2, True);
    for beam in beams {
        lockdown +>:Fires:+> beam;
    }
    build.touch(
        float(fx - 4),
        1.0,
        0.0,
        float(fx - 3),
        float(self.wide - 1),
        8.0,
        True,
        "Lock down laser guard.\nShoot the switch on the pylon.",
    );
    lockdown +>:Fires:+> build.objective("Laser guard down.\nDestroy Big Gun.", False);
    shelling(
        build,
        dice.uniform(8.0, 12.0),
        [
            [5.0, float(cy), float(b + 1)],
            [3.0, float(cy) - 2.0, float(b + 2)],
            [3.0, float(cy) + 2.0, float(b)],
            [8.0, float(cy), float(b + 4)],
            [12.0, float(cy) - 3.0, float(b + 5)],
            [16.0, float(cy) + 3.0, float(b + 5)],
            [2.0, float(cy), float(b + 6)],
        ],
    );
    sparking(build, dice.uniform(2.0, 4.0), 6.0, float(cy) - 2.2, float(b) + 1.5, 3);
    sparking(build, dice.uniform(2.0, 4.0), 6.0, float(cy) + 2.2, float(b) + 1.5, 1);
    past = build.touch(float(fx + 1), 3.0, 0.0, float(fx + 3), float(self.wide - 3), 6.0);
    squad(
        build,
        past,
        [
            [float(self.long) - 4.5, float(cy) - 4.5, float(self.porch)],
            [float(self.long) - 3.5, float(cy) + 4.5, float(self.porch)],
            [float(self.long) - 5.5, float(cy) + 0.5, float(top)],
        ],
        [
            BIGGUN_FOES.pick(dice, self.danger, True),
            BIGGUN_FOES.pick(dice, self.danger),
            "monster_soldier_ss",
        ],
        180.0,
    );
    charges(
        build,
        past,
        [[float(fx) + 6.0, 3.0, 2.0], [float(fx) + 8.0, float(self.wide) - 3.0, 2.0]],
        0.5,
    );
    for index in range(dice.between(2, 3)) {
        build.foe(
            float(fx + 4 + index * 3) + 0.5,
            float(cy) + (5.5 if index % 2 == 0 else -5.5),
            0,
            BIGGUN_FOES.pick(dice, self.danger),
            180.0,
        );
    }
    build.foe(
        8.5,
        float(cy) + 0.5,
        top,
        "monster_soldier_ss",
        0.0,
        patrol=[[8.5, float(cy) + 0.5], [float(bx) - 2.5, float(cy) + 0.5]],
    );
    build.foe(
        float(fx) + 3.5,
        float(cy) + 0.5,
        10,
        BIGGUN_FOES.pick(dice, self.danger, False, True),
        180.0,
    );
    build.supply(float(self.long) - 2.5, 2.5, self.porch, Q2_HEALTH, "q2");
    build.supply(float(self.long) - 3.0, float(cy) + 0.5, top, "ammo_rockets", "q2");
}

impl LaserGuard.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Laser guard";
    self.source = BIGGUN;
    self.district = level_district(BIGGUN);
    self.long = dice.between(30, 34);
    self.wide = dice.between(17, 20);
    self.gallery = 9;
    self.tall = self.gallery + dice.between(7, 9);
    self.fences = dice.between(2, 3);
    self.shot = dice.chance(0.4);
    self.low = -2;
    self.high = self.tall + 1;
    cy = float(self.wide // 2);
    self.enter = Port(face=2, along=cy - 2.0, floor=0);
    self.leaves = [
        Port(face=0, along=cy - 2.0, floor=0),
        Port(face=0, along=float(self.wide - 3), floor=self.gallery),
        Port(face=3, along=float(self.long - 6), floor=0),
    ];
    visitor.place(self);
}

impl LaserGuard.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    cy = self.wide // 2;
    g = self.gallery;
    hall = build.room(1, 1, 0, self.long - 1, self.wide - 1, self.tall, variant=dice.below(3));
    build.level(hall, g);
    sunken(build, hall, 11, 1, 16, self.wide - 1, 0);
    sunken(build, hall, 23, 1, self.long - 1, self.wide - 1, 0);
    build.solid(g + 1, self.wide - 5, g - 1, self.long - 1, self.wide - 1, g);
    stair(build, 1, self.wide - 4, 0, 0, g, 3);
    build.jump_pad(
        float(self.long - 5),
        float(self.wide - 8),
        -1,
        float(self.long - 5),
        float(self.wide) - 2.5,
        g,
    );
    keep_box(build, hall, self.long - 7, self.wide - 5, self.long - 2, self.wide - 4, g);
    beams: list[Cue] = [];
    for index in range(self.fences) {
        fx = 10 + index * 6;
        build.solid(fx, 1, 0, fx + 1, 2, 8);
        for z in [1.2, 2.8] {
            beams.append(
                laser(build, float(fx) + 0.5, 2.1, z, float(fx) + 0.5, float(self.wide) - 1.1, z)
            );
        }
    }
    open_ways(build, hall, self);
    if self.shot {
        lockdown = build.push(float(self.long - 1), float(cy) + 1.5, 5.0, 2, True);
    } else {
        lockdown = build.push(float(self.long) - 4.5, float(self.wide - 1), float(g) + 1.2, 3);
    }
    for beam in beams {
        lockdown +>:Fires:+> beam;
    }
    for port in self.taken {
        if port.floor == 0 {
            port_door(build, self, port, lockdown);
        }
    }
    charges(
        build,
        lockdown,
        [
            [12.0, 3.0, 4.0],
            [18.0, 3.0, 4.0],
            [24.0, 3.0, 4.0],
            [float(self.long) - 3.0, float(cy), 6.0],
        ],
        0.4,
    );
    for index in range(self.fences) {
        sparking(build, dice.uniform(2.5, 4.5), float(10 + index * 6) + 0.5, 2.2, 6.0, 1);
    }
    build.touch(4.0, 1.0, 0.0, 5.0, float(self.wide - 5), 8.0, True, "Lock down laser guard.");
    up = build.touch(
        float(g + 1),
        float(self.wide - 5),
        float(g),
        float(g + 3),
        float(self.wide - 1),
        float(g + 6),
    );
    squad(
        build,
        up,
        [[float(self.long) - 4.5, 3.5, 0.0], [float(self.long) - 4.5, float(cy) + 0.5, 0.0]],
        ["monster_soldier_ss", BIGGUN_FOES.pick(dice, self.danger, True)],
        180.0,
    );
    build.foe(
        float(g + 2) + 0.5,
        float(self.wide) - 3.0,
        g,
        "monster_soldier_ss",
        0.0,
        patrol=[
            [float(g + 2) + 0.5, float(self.wide) - 3.0],
            [float(self.long) - 3.5, float(self.wide) - 3.0],
        ],
    );
    build.foe(float(self.long) - 5.5, 3.5, 0, BIGGUN_FOES.pick(dice, self.danger), 180.0);
    build.foe(
        float(self.long // 2) + 0.5,
        float(cy) + 0.5,
        6,
        BIGGUN_FOES.pick(dice, self.danger, False, True),
        180.0,
    );
    sparking(build, dice.uniform(3.0, 5.0), 10.5, 2.2, 5.0, 1);
    crate_pile(build, 4, 1, 0, 0, 2);
    build.supply(float(self.long) - 3.0, float(self.wide) - 3.0, g, Q2_HEALTH, "q2");
}

impl ShellHoist.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Shell hoist";
    self.source = BIGGUN;
    self.district = level_district(BIGGUN);
    self.top = dice.between(20, 24);
    self.long = self.top // 2 + 16;
    self.wide = dice.between(16, 18);
    self.hoist = dice.chance(0.6);
    self.low = -2;
    self.high = self.top + 9;
    cy = float(self.wide // 2);
    m = self.top // 2;
    self.enter = Port(face=2, along=cy, floor=0);
    self.leaves = [
        Port(face=0, along=cy, floor=self.top),
        Port(face=0, along=cy, floor=0),
        Port(face=3, along=float(m + 6), floor=m),
    ];
    visitor.place(self);
}

impl ShellHoist.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    cy = self.wide // 2;
    h = self.top;
    m = h // 2;
    shaft = build.room(1, 1, 0, self.long - 1, self.wide - 1, h + 8, variant=dice.below(3));
    build.level(shaft, m);
    build.level(shaft, h);
    sunken(build, shaft, 7, cy + 3, self.long - 12, self.wide - 1, 0);
    tx = self.long - 7;
    build.solid(tx, 1, h - 1, self.long - 1, self.wide - 1, h);
    build.solid(m + 2, 1, m - 1, tx, 5, m);
    stair(build, 2, 1, 0, 0, m, 3);
    plat(build, shaft, tx - 3, 5, tx, 8, m, h);
    if self.hoist {
        build.train(
            [4.0, 4.0, 1.0],
            [
                [float(tx - 4), float(self.wide - 6), 0.0],
                [float(tx - 4), float(self.wide - 6), float(h - 1)],
            ],
            80.0,
            3.0,
        );
        keep_box(build, shaft, tx, self.wide - 6, tx + 1, self.wide - 2, h);
    } else {
        plat(build, shaft, tx - 3, self.wide - 5, tx, self.wide - 2, 0, h);
    }
    stash(build, 4, 8, 0, False, 1, "item_adrenaline");
    build.jump_pad(float(m + 5), 8.0, 0, float(m + 5), 2.5, m);
    keep_box(build, shaft, m + 3, 4, m + 8, 5, m);
    open_ways(build, shaft, self);
    ledge = build.touch(float(m + 2), 1.0, float(m), float(m + 4), 5.0, float(m + 6));
    squad(
        build,
        ledge,
        [
            [float(self.long) - 3.5, float(cy) + 0.5, float(h)],
            [float(tx) - 6.0, float(cy) + 1.0, float(m + 3)],
        ],
        [BIGGUN_FOES.pick(dice, self.danger, True), "monster_flyer"],
        180.0,
    );
    ledge +>:Fires:+> quake(build, float(tx), float(cy), float(h), 2);
    charges(
        build,
        ledge,
        [
            [float(self.long) - 2.0, 2.0, float(h + 3)],
            [float(self.long) - 2.0, float(self.wide) - 2.0, float(h + 4)],
            [float(tx) + 2.0, float(cy), float(h + 5)],
            [float(tx) - 3.0, float(cy) + 3.0, float(m + 5)],
            [4.0, float(cy) + 3.0, float(m + 4)],
        ],
        0.5,
    );
    alarm = build.timer(dice.uniform(3.0, 5.0));
    alarm +>:Fires:+> build.sparks(float(tx) - 0.2, 3.0, float(h) - 2.0, 2);
    alarm +>:Fires:+> build.sparks(float(tx) - 0.2, float(self.wide) - 3.0, float(h) - 2.0, 2);
    build.foe(
        float(m + 3) + 0.5,
        3.0,
        m,
        "monster_soldier_ss",
        0.0,
        patrol=[[float(m + 3) + 0.5, 3.0], [float(tx) - 1.5, 3.0]],
    );
    build.foe(
        float(self.long // 2), float(cy) + 2.5, 0, BIGGUN_FOES.pick(dice, self.danger), 180.0
    );
    build.foe(
        float(self.long) - 3.5,
        3.5,
        h,
        "monster_soldier_ss",
        90.0,
        patrol=[[float(self.long) - 3.5, 3.5], [float(self.long) - 3.5, float(self.wide) - 3.5]],
    );
    sparking(build, dice.uniform(3.0, 5.0), 1.2, float(cy) + 2.0, float(m) + 2.0, 0);
    build.supply(float(self.long) - 3.0, float(self.wide) - 3.0, h, Q2_HEALTH, "q2");
    build.supply(float(tx) - 2.0, 3.0, m, "ammo_grenades", "q2");
}

impl GunStores.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Gun stores";
    self.source = BIGGUN;
    self.district = level_district(BIGGUN);
    self.run = dice.between(10, 12);
    self.flight = dice.between(3, 5);
    self.long = 3 * self.run + 2 * self.flight + 2;
    self.wide = dice.between(19, 21);
    self.low = -1;
    self.high = 2 * self.flight + 12;
    cy = self.wide // 2;
    run0 = 1 + self.run + self.flight;
    self.enter = Port(face=2, along=float(cy), floor=0);
    self.leaves = [
        Port(face=0, along=float(cy), floor=2 * self.flight),
        Port(face=3, along=float(run0 + 3), floor=self.flight + 1),
    ];
    visitor.place(self);
}

impl GunStores.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    cy = self.wide // 2;
    y0 = cy - 2;
    y1 = cy + 2;
    f = self.flight;
    run = self.run;
    tops = [0, f, 2 * f];
    starts = [1, 1 + run + f, 1 + 2 * run + 2 * f];
    hall = build.room(1, y0, 0, self.long - 1, y1, 2 * f + 9, variant=dice.below(3));
    for z in tops {
        build.level(hall, z);
    }
    build.solid(starts[1], y0, 0, self.long - 1, y1, f);
    build.solid(starts[2], y0, f, self.long - 1, y1, 2 * f);
    for index in [0, 1] {
        stair(build, starts[index] + run, y0, tops[index], 0, f, 4);
    }
    build.solid(1, y0, 11, starts[1], y1, 2 * f + 9);
    closets: list[list[int]] = [];
    for index in [0, 1, 2] {
        z = tops[index];
        for at in [starts[index] + 1, starts[index] + run - 4] {
            closets.append([at, y1 + 1, self.wide - 1, z, y1]);
            closets.append([at, 1, y0 - 1, z, y0 - 1]);
        }
    }
    for box in closets {
        room = build.room(
            box[0], box[1], box[3] + 1, box[0] + 4, box[2], box[3] + 7, variant=dice.below(3)
        );
        build.widen(room, box[0] + 1, box[4], box[3] + 1, box[0] + 4, box[4] + 1, box[3] + 7);
    }
    open_ways(build, hall, self);
    bx = starts[2] - 1;
    build.solid(bx, y0, 2 * f, bx + 1, y1, 2 * f + 9);
    build.widen(hall, bx, y0, 2 * f, bx + 1, y1, 2 * f + 8);
    door = build.opened(
        float(bx), float(y0), float(2 * f), float(bx + 1), float(y1), float(2 * f + 8)
    );
    lever_at = closets[4 + dice.below(4)];
    lever_y = float(self.wide - 1) if lever_at[1] > cy else 1.0;
    lever = build.push(
        float(lever_at[0]) + 2.0, lever_y, float(lever_at[3] + 2), 3 if lever_at[1] > cy else 1
    );
    lever +>:Fires:+> door;
    lever +>:Fires:+> build.objective("Bulkhead open.\nDestroy Big Gun.", False);
    build.touch(
        float(bx - 3),
        float(y0),
        float(2 * f),
        float(bx),
        float(y1),
        float(2 * f + 6),
        True,
        "Magazine lock-down.\nThe bulkhead's switch is in a magazine.",
    );
    charges(
        build,
        lever,
        [
            [float(starts[0] + 3), float(cy), 5.0],
            [float(starts[1] + 3), float(cy), float(f + 5)],
            [float(starts[2] + 3), float(cy), float(2 * f + 5)],
        ],
        0.5,
    );
    beyond = build.touch(
        float(bx + 1), float(y0), float(2 * f), float(bx + 3), float(y1), float(2 * f + 6)
    );
    squad(
        build,
        beyond,
        [[float(self.long) - 3.5, float(cy) + 0.5, float(2 * f)]],
        [BIGGUN_FOES.pick(dice, self.danger, True)],
        180.0,
    );
    build.foe(
        float(starts[1]) + 4.5,
        float(cy) + 0.5,
        f,
        "monster_soldier_ss",
        180.0,
        patrol=[
            [float(starts[1]) + 3.5, float(cy) + 0.5],
            [float(starts[1] + run) - 1.5, float(cy) + 0.5],
        ],
    );
    for index in range(dice.between(2, 3)) {
        box = closets[index * 3 + 1];
        build.foe(
            float(box[0]) + 2.0,
            float(box[1] + box[2]) * 0.5,
            box[3] + 1,
            BIGGUN_FOES.pick(dice, self.danger),
            90.0,
        );
    }
    kinds = ["ammo_rockets", "ammo_grenades", Q2_HEALTH, "ammo_bullets", Q2_ARMOR];
    for (index, closet) in enumerate(closets[2:7]) {
        build.supply(
            float(closet[0]) + 1.5,
            float(closet[1] + closet[2]) * 0.5,
            closet[3] + 1,
            kinds[index],
            "q2",
        );
    }
    sparking(build, dice.uniform(3.0, 5.0), float(starts[0] + 3), float(y0) + 0.1, 4.0, 1);
    sparking(
        build, dice.uniform(3.0, 5.0), float(starts[2] + 3), float(y1) - 0.1, float(2 * f) + 4.0, 3
    );
}

impl GunTurret.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Gun turret";
    self.source = BIGGUN;
    self.district = level_district(BIGGUN);
    self.long = dice.between(32, 36);
    self.wide = dice.between(32, 34);
    self.gallery = 9;
    self.tall = self.gallery + 6 + dice.between(9, 11);
    self.hoist = dice.chance(0.5);
    self.flights = dice.between(1, 2);
    self.low = -2;
    self.high = self.tall + 1;
    cx = float(self.long // 2);
    cy = float(self.wide // 2);
    self.enter = Port(face=2, along=cy, floor=0);
    self.leaves = [
        Port(face=0, along=cy, floor=0),
        Port(face=0, along=cy, floor=self.gallery),
        Port(face=1, along=cx, floor=self.gallery + 1),
        Port(face=1, along=cx + 8.0, floor=0),
    ];
    visitor.place(self);
}

impl GunTurret.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    cx = self.long // 2;
    cy = self.wide // 2;
    g = self.gallery;
    b = g + 6;
    hall = build.room(1, 1, 0, self.long - 1, self.wide - 1, self.tall, variant=dice.below(3));
    build.level(hall, g);
    build.level(hall, b);
    sunken(build, hall, 16, 1, cx + 5, 11, 0);
    sunken(build, hall, cx + 5, cy, self.long - 1, self.wide - 1, 0);
    sunken(build, hall, 1, cy, cx - 5, self.wide - 1, 0);
    build.solid(cx - 5, 11, 0, cx + 5, self.wide - 11, b);
    build.solid(1, 1, g - 1, self.long - 1, 5, g);
    build.solid(1, self.wide - 5, g - 1, self.long - 1, self.wide - 1, g);
    build.solid(1, 5, g - 1, 5, self.wide - 5, g);
    build.solid(self.long - 5, 5, g - 1, self.long - 1, self.wide - 5, g);
    build.solid(16, 1, g, cx + 6, 5, g + 1);
    build.solid(cx - 6, self.wide - 5, g, cx + 6, self.wide - 1, g + 1);
    stair(build, cx - 1, 5, g, 1, 6, 3);
    if self.flights > 1 {
        stair(build, cx - 1, self.wide - 6, g, 3, 6, 3);
    }
    stair(build, 6, 5, 0, 0, g, 3);
    keep_box(build, hall, 6 + g - 3, 4, 6 + g, 5, g);
    if self.hoist {
        build.train(
            [3.0, 3.0, 1.0],
            [[float(self.long - 9), 5.0, 0.0], [float(self.long - 9), 5.0, float(g - 1)]],
            70.0,
            3.0,
        );
        keep_box(build, hall, self.long - 9, 4, self.long - 6, 5, g);
    } else {
        plat(build, hall, self.long - 9, 5, self.long - 6, 8, 0, g);
    }
    stash(build, cx - 5, cy + 1, 0, True, -1, Q2_ARMOR);
    open_ways(build, hall, self);
    shelling(
        build,
        dice.uniform(6.0, 9.0),
        [
            [float(cx), float(cy), float(b + 4)],
            [float(cx) - 3.0, float(cy) + 3.0, float(b + 6)],
            [float(cx) + 3.0, float(cy) - 3.0, float(b + 5)],
            [float(cx) - 4.0, float(cy) - 4.0, float(b + 7)],
            [float(cx) + 4.0, float(cy) + 4.0, float(b + 7)],
            [float(cx), float(cy), float(b + 8)],
        ],
    );
    build.jump_pad(
        float(cx + 8), float(self.wide - 8), -1, float(cx + 8), float(self.wide) - 2.5, g
    );
    keep_box(build, hall, cx + 6, self.wide - 5, cx + 11, self.wide - 4, g);
    up = build.touch(float(6 + g - 3), 1.0, float(g), float(6 + g), 5.0, float(g + 6));
    squad(
        build,
        up,
        [
            [float(cx) - 8.0, float(cy) + 0.5, float(g + 3)],
            [float(cx) + 8.0, float(cy) + 0.5, float(g + 3)],
            [float(cx) + 0.5, float(cy) + 0.5, float(b)],
        ],
        [
            "monster_flyer",
            BIGGUN_FOES.pick(dice, self.danger, False, True),
            BIGGUN_FOES.pick(dice, self.danger, True),
        ],
        180.0,
    );
    onto = build.touch(
        float(cx - 1), float(cy - 5), float(b), float(cx + 2), float(cy - 3), float(b + 6)
    );
    charges(
        build,
        onto,
        [
            [float(cx) + 4.0, float(cy) + 4.0, float(b + 2)],
            [float(cx) - 4.0, float(cy) + 4.0, float(b + 2)],
            [float(cx) + 4.0, float(cy) - 4.0, float(b + 3)],
            [float(cx) - 4.0, float(cy) - 4.0, float(b + 3)],
        ],
        0.3,
    );
    build.foe(
        3.0,
        3.0,
        g,
        "monster_soldier_ss",
        0.0,
        patrol=[
            [3.0, 3.0],
            [float(self.long) - 3.0, 3.0],
            [float(self.long) - 3.0, float(self.wide) - 3.0],
            [3.0, float(self.wide) - 3.0],
        ],
    );
    build.foe(
        float(cx) - 8.5,
        float(cy) + 0.5,
        0,
        "monster_gunner",
        90.0,
        patrol=[[float(cx) - 8.5, float(cy) - 7.5], [float(cx) - 8.5, float(cy) + 7.5]],
    );
    for index in range(dice.between(2, 3)) {
        build.foe(
            float(cx) + 8.5,
            float(cy - 6 + index * 6) + 0.5,
            0,
            BIGGUN_FOES.pick(dice, self.danger),
            180.0,
        );
    }
    sparking(build, dice.uniform(3.0, 5.0), float(cx) - 5.2, float(cy) - 2.0, 3.0, 2);
    build.supply(float(cx) + 0.5, float(cy) + 0.5, b, "ammo_rockets", "q2");
    build.supply(float(self.long) - 3.0, float(self.wide) - 3.0, g, Q2_HEALTH, "q2");
    build.supply(3.0, float(self.wide) - 7.0, 0, Q2_HEALTH, "q2");
}

impl GunBay.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Gun bay (" + ("gold" if self.key == "key_gold" else "silver") + ")";
    self.source = BIGGUN;
    self.district = level_district(BIGGUN);
    self.long = dice.between(24, 27);
    self.hall_wide = dice.between(18, 20);
    self.wide = self.hall_wide + 4;
    self.pad = dice.between(4, 5);
    self.tall = dice.between(13, 15);
    self.low = -2;
    self.high = self.tall + 1;
    self.enter = Port(face=2, along=float(self.hall_wide // 2), floor=0);
    self.leaves = [];
    visitor.place(self);
}

impl GunBay.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    side = self.hall_wide - 1;
    cy = side // 2;
    p = self.pad;
    bay = build.room(1, 1, 0, self.long - 1, side, self.tall, variant=dice.below(3));
    build.level(bay, p);
    build.doorway(bay, self.enter);
    sunken(build, bay, 8, 1, self.long - 8 - p, side, 0);
    px = self.long - 7;
    build.solid(px, cy - 3, 0, self.long - 1, cy + 4, p);
    lever = build.push(1.0, float(cy) + 4.5, 1.5, 0);
    lever +>:Fires:+> build.rising_steps(px - p, cy - 1, 0, 0, p, 3);
    build.touch(
        2.0,
        float(cy - 3),
        0.0,
        4.0,
        float(cy + 4),
        6.0,
        True,
        "The pad's steps are raised from the switch by the door",
    );
    key_ambush(
        build,
        self.key,
        float(self.long) - 3.5,
        float(cy) + 0.5,
        p,
        side,
        0,
        [3, 10],
        [BIGGUN_FOES.pick(dice, self.danger, True), BIGGUN_FOES.pick(dice, self.danger)],
    );
    on_pad = build.touch(
        float(px), float(cy - 3), float(p), float(px + 2), float(cy + 4), float(p + 6)
    );
    charges(
        build,
        on_pad,
        [
            [4.0, 3.0, 4.0],
            [4.0, float(side) - 3.0, 4.0],
            [float(px) - 4.0, 3.0, 5.0],
            [float(px) - 8.0, float(side) - 3.0, 5.0],
            [10.0, float(cy), 7.0],
        ],
        0.4,
    );
    squad(build, on_pad, [[float(px) - 3.5, 3.5, 0.0]], ["monster_soldier_ss"], 0.0);
    heavy = "monster_tank_commander"
        if self.danger > 0.8
        else ("monster_tank" if self.danger > 0.4 else "monster_gladiator");
    build.foe(float(px) - 8.5, float(cy) + 0.5, 0, heavy, 180.0);
    build.foe(5.5, 3.5, 0, "monster_soldier_ss", 0.0, patrol=[[5.5, 3.5], [float(px) - 3.5, 3.5]]);
    sparking(build, dice.uniform(4.0, 6.0), float(self.long) - 1.2, float(cy) - 4.5, 3.0, 2);
    crate_pile(build, 4, side - 3, 0, 0, 1);
    build.supply(2.5, float(side) - 2.5, 0, Q2_HEALTH, "q2");
}

impl GunBreech.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Gun breech" + (" (" + self.key[4:] + " door)" if self.key else "");
    self.source = BIGGUN;
    self.district = level_district(BIGGUN);
    self.long = dice.between(36, 40);
    self.wide = dice.between(22, 26);
    self.tall = dice.between(18, 22);
    self.shot = dice.chance(0.4);
    self.low = -2;
    self.high = self.tall + 1;
    self.enter = Port(face=2, along=float(self.wide // 2), floor=0);
    self.leaves = [];
    visitor.place(self);
}

impl GunBreech.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    cy = self.wide // 2;
    wall = 8;
    hall = build.room(1, 1, 0, wall, self.wide - 1, 10, variant=dice.below(3));
    build.doorway(hall, self.enter);
    ex = self.long - 9;
    chamber = build.room(wall + 1, 1, 0, ex, self.wide - 1, self.tall, variant=dice.below(3));
    build.level(chamber, 4);
    build.widen(chamber, wall, cy - 2, 0, wall + 1, cy + 2, 8);
    if self.key {
        key_doors(build, float(wall), float(cy - 2), float(cy + 2), self.key);
    }
    bx = wall + 8;
    sunken(build, chamber, wall + 1, 1, bx + 3, self.wide - 1, 0);
    build.solid(bx - 3, cy - 3, -1, bx + 3, cy + 3, self.tall - 4);
    build.solid(ex - 6, self.wide - 6, 0, ex, self.wide - 1, 4);
    stair(build, ex - 6, self.wide - 10, 0, 1, 4, 3);
    escape = build.room(ex + 1, 1, 0, self.long - 1, self.wide - 1, 10, variant=dice.below(3));
    build.widen(escape, ex, cy - 2, 0, ex + 1, cy + 2, 8);
    door = build.opened(float(ex), float(cy - 2), 0.0, float(ex + 1), float(cy + 2), 8.0);
    build.way_out(float(self.long) - 4.0, float(cy), 0);
    if self.shot {
        control = build.push(float(bx - 3), float(cy) + 0.5, 8.0, 2, True);
    } else {
        control = build.push(float(ex - 3), float(self.wide - 1), 5.2, 3);
    }
    build.touch(
        float(wall + 1),
        float(cy - 2),
        0.0,
        float(wall + 3),
        float(cy + 2),
        6.0,
        True,
        "Destroy Big Gun.\nThe breech's control starts the countdown.",
    );
    points: list[list[float]] = [];
    for index in range(20) {
        side = 1.0 if index % 2 == 0 else -1.0;
        points.append([
            float(bx) + side * 3.4,
            float(cy) + float(index % 5 - 2) * 1.5,
            float(2 + index % 14),
        ]);
    }
    charges(build, control, points, 0.5);
    control +>:Fires:+> quake(build, float(bx), float(cy), 4.0, 6);
    control +>:Fires:+> build.objective("Big Gun destroyed.\nGet out.");
    late = build.delay(4.0);
    control +>:Fires:+> late;
    late +>:Fires:+> door;
    squad(
        build,
        late,
        [[float(ex) - 3.5, 3.5, 0.0], [float(ex) - 3.5, float(self.wide) - 3.5, 0.0]],
        [BIGGUN_FOES.pick(dice, self.danger, True), "monster_soldier_ss"],
        180.0,
    );
    for index in range(dice.between(2, 3)) {
        build.foe(
            float(wall) - 3.5,
            2.5 + float(index) * 4.0,
            0,
            BIGGUN_FOES.pick(dice, self.danger, index == 0),
            180.0,
        );
    }
    build.foe(
        float(bx) + 6.5, float(cy) + 0.5, 0, BIGGUN_FOES.pick(dice, self.danger, True), 180.0
    );
    build.foe(
        float(bx) - 6.5,
        3.5,
        0,
        "monster_soldier_ss",
        0.0,
        patrol=[[float(bx) - 6.5, 3.5], [float(bx) + 6.5, 3.5]],
    );
    build.foe(
        float(bx) + 0.5,
        float(cy) + 0.5,
        self.tall - 4,
        BIGGUN_FOES.pick(dice, self.danger, False, True),
        180.0,
    );
    build.supply(2.5, 2.5, 0, Q2_HEALTH, "q2");
}

impl make_biggun(name: str, key: str) -> Prefab {
    if name == "yard" {
        return GunYard();
    }
    if name == "lasers" {
        return LaserGuard();
    }
    if name == "hoist" {
        return ShellHoist();
    }
    if name == "stores" {
        return GunStores();
    }
    if name == "turret" {
        return GunTurret();
    }
    if name == "bay" {
        return GunBay(key=key or "key_silver");
    }
    return GunBreech(key=key);
}
