impl bobbing(
    build: Raising,
    space: Space,
    x: int,
    y: int,
    bottom: int,
    top: int,
    foot: list[int],
    head: list[int],
) {
    build.train(
        [4.0, 4.0, 1.0],
        [[float(x), float(y), float(bottom - 1)], [float(x), float(y), float(top - 1)]],
        70.0,
        2.0,
    );
    for end in range(2) {
        level = bottom if end == 0 else top;
        sides = foot if end == 0 else head;
        for face in sides {
            if face == 0 {
                keep_box(build, space, x + 4, y, x + 5, y + 4, level);
            } elif face == 2 {
                keep_box(build, space, x - 1, y, x, y + 4, level);
            } elif face == 1 {
                keep_box(build, space, x, y + 4, x + 4, y + 5, level);
            } else {
                keep_box(build, space, x, y - 1, x + 4, y, level);
            }
        }
    }
}

impl lane_y(wide: int, flip: bool, y: int, deep: int) -> list[int] {
    if flip {
        return [wide - y - deep, wide - y];
    }
    return [y, y + deep];
}

impl VoidLanding.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Void landing";
    self.source = Q3DM19;
    self.district = level_district(Q3DM19);
    self.long = dice.between(34, 36);
    self.wide = dice.between(20, 22);
    self.deep = VOID_DROP + 6;
    self.terrace_side = dice.below(2);
    self.far_z = [-2, 0, 2][dice.below(3)];
    self.balcony = dice.between(10, 11);
    self.bob = dice.chance(0.6);
    self.tall = self.balcony + OPEN_AIR;
    self.low = -self.deep - 1;
    self.high = self.tall + 1;
    middle = float(self.wide // 2);
    ty = 2 if self.terrace_side == 0 else self.wide - 10;
    self.enter = Port(face=2, along=middle, floor=0);
    self.leaves = [
        Port(face=0, along=float(ty) + 4.0, floor=self.far_z),
        Port(face=1 if self.terrace_side == 0 else 3, along=3.5, floor=self.balcony),
        Port(
            face=0, along=float(self.wide - 5) if self.terrace_side == 0 else 5.0, floor=self.far_z
        ),
    ];
    visitor.place(self);
}

impl VoidLanding.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    middle = self.wide // 2;
    py = float(middle) + 0.5;
    low = -self.deep;
    b = self.balcony;
    ty = 2 if self.terrace_side == 0 else self.wide - 10;
    void = build.room(
        1, 1, low, self.long - 1, self.wide - 1, self.tall, variant=dice.below(3), sky=True
    );
    for z in [0, -6, b, self.far_z] {
        build.level(void, z);
    }
    deck(build, 1, 1, 14, self.wide - 1, 0, 3);
    deck(build, 1, 1, 6, self.wide - 1, b, 2);
    bs = self.wide - 6 if self.terrace_side == 0 else 2;
    throw(build, void, 10.0, py, 0, 3.0, py, b, None, [5, middle - 2, 6, middle + 3]);
    if self.bob {
        build.widen(void, 6, bs, -3, 10, bs + 4, 0);
        bobbing(build, void, 6, bs, 0, b, [0, 1, 3], [2]);
    }
    deck(build, 14, ty, 24, ty + 8, -6, 2);
    stair(build, 19, ty + 2, -6, 2, 6, 3);
    keep_box(build, void, 13, ty + 2, 14, ty + 5, 0);
    deck(build, self.long - 7, 1, self.long - 1, self.wide - 1, self.far_z, 3);
    throw(
        build,
        void,
        21.0,
        float(ty) + 4.0,
        -6,
        float(self.long) - 3.5,
        float(ty) + 4.0,
        self.far_z,
        [23, ty + 2, 24, ty + 6],
        [self.long - 7, ty + 2, self.long - 6, ty + 6],
    );
    keep_box(build, void, 20, ty + 7, 23, ty + 8, -6);
    other_y = float(ty) + 12.0 if self.terrace_side == 0 else float(ty) - 4.0;
    throw(
        build,
        void,
        float(self.long) - 3.5,
        other_y,
        self.far_z,
        11.5,
        other_y,
        0,
        None,
        [13, int(other_y) - 1, 14, int(other_y) + 2],
    );
    void_pads(
        build,
        void,
        1,
        1,
        self.long - 1,
        self.wide - 1,
        low,
        [[19.0, other_y, float(self.long) - 3.5, other_y, float(self.far_z)]],
        [[self.long - 7, int(other_y) - 1, self.long - 6, int(other_y) + 2, self.far_z]],
    );
    build.teleporter(26.0, float(ty) + 4.0, low, 20.5, float(ty) + 6.5, -6, 180.0);
    build.doorway(void, self.enter);
    for port in self.taken {
        build.doorway(void, port);
    }
    build.start(2.5, py, 0, 0.0);
    build.supply(2.5, py - 2.0, 0, "ammo_shells", "q2");
    build.supply(3.0, float(self.wide) - float(bs) - 2.0, b, Q3_ARMOR, "q3");
    build.supply(22.0, float(ty) + 1.5, -6, "weapon_plasmagun", "q3");
    build.foe(3.5, py, b, APOCALYPSE_FOES.pick(dice, self.danger, True), 0.0);
    build.foe(12.0, py, 0, APOCALYPSE_FOES.pick(dice, self.danger), 180.0);
    build.foe(16.5, float(ty) + 6.0, -6, APOCALYPSE_FOES.pick(dice, self.danger), 0.0);
    brink = build.touch(19.0, float(ty), -6.0, 24.0, float(ty + 8), 0.0);
    far_side = wake_later(build, brink, 1.5);
    for index in range(dice.between(1, 2)) {
        build.foe(
            float(self.long) - 2.5,
            3.5 + float(index) * float(self.wide - 7),
            self.far_z,
            APOCALYPSE_FOES.pick(dice, self.danger),
            180.0,
            waits=far_side,
        );
    }
    build.supply(float(self.long) - 3.5, py, self.far_z, Q3_HEALTH, "q3");
}

impl BobbingCrossing.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Bobbing crossing";
    self.source = Q3DM19;
    self.district = level_district(Q3DM19);
    self.long = dice.between(36, 38);
    self.wide = dice.between(24, 26);
    self.deep = VOID_DROP + 4;
    self.side = dice.below(2);
    self.high_z = dice.between(8, 10);
    self.far_z = [0, 2, 4][dice.below(3)];
    self.tall = self.high_z + OPEN_AIR;
    self.low = -self.deep - 1;
    self.high = self.tall + 1;
    middle = float(self.wide // 2);
    self.enter = Port(face=2, along=middle, floor=0);
    self.leaves = [
        Port(face=0, along=middle, floor=self.far_z),
        Port(face=1 if self.side == 0 else 3, along=float(self.long - 3), floor=self.far_z),
        Port(face=3 if self.side == 0 else 1, along=4.0, floor=0),
    ];
    visitor.place(self);
}

impl BobbingCrossing.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    middle = self.wide // 2;
    wide = self.wide;
    flip = self.side == 1;
    low = -self.deep;
    hi = self.high_z;
    fz = self.far_z;
    far = self.long - 7;
    void = build.room(
        1, 1, low, self.long - 1, wide - 1, self.tall, variant=dice.below(3), sky=True
    );
    for z in [0, -4, hi, fz] {
        build.level(void, z);
    }
    near_y = lane_y(wide, flip, 1, middle + 3);
    far_y = lane_y(wide, flip, middle - 4, wide - 1 - middle + 4);
    deck(build, 1, near_y[0], 9, near_y[1], 0, 3);
    deck(build, far, far_y[0], self.long - 1, far_y[1], fz, 3);
    rock_y = lane_y(wide, flip, middle - 1, 6);
    bob_y = rock_y[0] + 1;
    bobbing(build, void, 9, bob_y, 0, hi, [2], [0]);
    deck(build, 13, rock_y[0], 23, rock_y[1], hi, 6);
    ry = float(bob_y) + 2.0;
    throw(
        build,
        void,
        20.5,
        ry,
        hi,
        float(self.long) - 3.5,
        ry,
        fz,
        [22, bob_y, 23, bob_y + 4],
        [far, bob_y, far + 1, bob_y + 4],
    );
    low_y = lane_y(wide, flip, wide - 7, 6);
    ly = float(low_y[0]) + 3.0;
    deck(build, 14, low_y[0], far - 4, low_y[1], -4, 2);
    out_y = float(bob_y) + (3.0 if not flip else 1.0);
    throw(build, void, 5.0, out_y, 0, 16.5, ly, -4, [8, bob_y, 9, bob_y + 4], None);
    keep_box(build, void, 14, low_y[0], 15, low_y[1], -4);
    bobbing(build, void, far - 4, low_y[0] + 1, -4, fz, [2], [0]);
    edge_y = rock_y[1] - 1 if not flip else rock_y[0];
    throw(build, void, 22.0, ly, -4, 17.0, ry, hi, None, [14, edge_y, 22, edge_y + 1]);
    back_y = lane_y(wide, flip, middle - 4, 2);
    back_at = float(back_y[0]) + 1.0;
    throw(
        build,
        void,
        float(self.long) - 3.0,
        back_at,
        fz,
        4.5,
        back_at,
        0,
        [far, back_y[0], far + 1, back_y[1]],
        [8, back_y[0], 9, back_y[1]],
    );
    void_pads(
        build,
        void,
        1,
        1,
        self.long - 1,
        wide - 1,
        low,
        [
            [16.0, back_at, 4.0, back_at, 0.0],
            [float(far) - 8.0, back_at, float(self.long) - 3.5, back_at, float(fz)],
        ],
        [[8, back_y[0], 9, back_y[1], 0], [far, back_y[0], far + 1, back_y[1], fz]],
    );
    build.doorway(void, self.enter);
    for port in self.taken {
        build.doorway(void, port);
    }
    build.supply(15.0, ry, hi, Q3_ARMOR, "q3");
    build.foe(18.0, ry + 1.5, hi, APOCALYPSE_FOES.pick(dice, self.danger), 180.0);
    patrol_y = float(low_y[0]) + 1.5;
    build.foe(
        float(far) - 8.0,
        patrol_y,
        -4,
        APOCALYPSE_FOES.pick(dice, self.danger),
        180.0,
        patrol=[[float(far) - 8.0, patrol_y], [18.0, patrol_y]],
    );
    build.supply(float(far) - 6.0, float(low_y[0]) + 4.5, -4, "ammo_rockets", "q3");
    landed = build.touch(14.0, float(low_y[0]), -4.0, 19.0, float(low_y[1]), 2.0);
    far_side = wake_later(build, landed, 2.0);
    for index in range(dice.between(2, 3)) {
        build.foe(
            float(self.long) - 2.5,
            float(far_y[0]) + 4.0 + float(index) * float(far_y[1] - far_y[0] - 7) / 2.0,
            fz,
            APOCALYPSE_FOES.pick(dice, self.danger, index == 1),
            180.0,
            waits=far_side,
        );
    }
    build.supply(float(self.long) - 4.5, float(middle) + 0.5, fz, Q3_HEALTH, "q3");
}

impl SpireStair.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Spire stair";
    self.source = Q3DM19;
    self.district = level_district(Q3DM19);
    self.long = dice.between(24, 26);
    self.wide = dice.between(22, 24);
    bx1 = self.long - 5;
    by1 = self.wide - 3;
    path = ring_path(9, 3, bx1, by1, 3);
    lap = len(path);
    starts = [0, (bx1 - 9 - 3) + (by1 - 3 - 3) + (bx1 - 9 - 3)];
    self.start = starts[dice.below(2)];
    fits: list[int] = [];
    for steps in range(12, 31) {
        same = True;
        for index in range(4) {
            if path[(self.start + steps + index) % lap][4] != 0 {
                same = False;
            }
        }
        if same {
            fits.append(steps);
        }
    }
    self.steps = fits[dice.below(len(fits))] if fits else 16;
    self.tall = self.steps + 3 + OPEN_AIR;
    self.low = -VOID_DROP - 1;
    self.high = self.tall + 1;
    middle = float(self.wide // 2);
    self.enter = Port(face=2, along=middle, floor=0);
    self.leaves = [
        Port(face=0, along=middle, floor=self.steps),
        Port(face=1, along=4.0, floor=0),
        Port(face=3, along=4.0, floor=0),
        Port(face=1, along=float(self.long - 2), floor=self.steps),
    ];
    visitor.place(self);
}

impl SpireStair.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    middle = self.wide // 2;
    py = float(middle) + 0.5;
    low = -VOID_DROP;
    bx1 = self.long - 5;
    by1 = self.wide - 3;
    void = build.room(
        1, 1, low, self.long - 1, self.wide - 1, self.tall, variant=dice.below(3), sky=True
    );
    build.level(void, 0);
    build.level(void, self.steps);
    build.level(void, self.steps // 2);
    deck(build, 1, 1, 7, self.wide - 1, 0, 3);
    foot_y = 3 if self.start == 0 else by1 - 3;
    deck(build, 7, foot_y, 9, foot_y + 3, 0, 3);
    build.solid(12, 6, low, bx1 - 3, by1 - 3, self.steps + 3);
    spiral(build, 9, 3, bx1, by1, 0, self.steps, 3, 4, self.start);
    deck(build, bx1, 1, self.long - 1, self.wide - 1, self.steps, 2);
    keep_box(build, void, bx1, 1, bx1 + 1, 3, self.steps);
    perch = self.steps + 3;
    build.level(void, perch);
    sx = float(12 + bx1 - 3) * 0.5;
    throw(
        build,
        void,
        float(self.long) - 2.5,
        py,
        self.steps,
        sx,
        py,
        perch,
        [bx1, middle - 1, bx1 + 1, middle + 2],
        [bx1 - 4, middle - 1, bx1 - 3, middle + 2],
    );
    throw(
        build,
        void,
        sx - 1.0,
        py + 3.0,
        perch,
        4.0,
        py + 3.0,
        0,
        [12, middle + 2, 13, middle + 5],
        [6, middle + 2, 7, middle + 5],
    );
    build.supply(sx, py - 3.0, perch, "weapon_railgun", "q3");
    open_y = float(self.wide) - 2.0 if self.start == 0 else 2.0;
    void_pads(
        build,
        void,
        1,
        1,
        self.long - 1,
        self.wide - 1,
        low,
        [
            [10.5, open_y, 4.0, open_y, 0.0],
            [
                float(bx1) - 1.0,
                2.0 if self.start == 0 else float(self.wide) - 2.0,
                4.0,
                2.0 if self.start == 0 else float(self.wide) - 2.0,
                0.0,
            ],
        ],
        [
            [6, int(open_y) - 1, 7, int(open_y) + 1, 0],
            [6, 1, 7, 4, 0],
            [6, self.wide - 4, 7, self.wide - 1, 0],
        ],
    );
    build.doorway(void, self.enter);
    for port in self.taken {
        build.doorway(void, port);
    }
    path = ring_path(9, 3, bx1, by1, 3);
    lap = len(path);
    half = path[(self.start + self.steps // 2) % lap];
    hx = float(half[0] + half[2]) * 0.5;
    hy = float(half[1] + half[3]) * 0.5;
    build.foe(hx, hy, self.steps // 2 + 1, APOCALYPSE_FOES.pick(dice, self.danger), 180.0);
    quarter = path[(self.start + self.steps // 4) % lap];
    build.supply(
        float(quarter[0] + quarter[2]) * 0.5,
        float(quarter[1] + quarter[3]) * 0.5,
        self.steps // 4 + 1,
        Q3_ARMOR,
        "q3",
    );
    climbed = build.touch(
        float(half[0]),
        float(half[1]),
        float(self.steps // 2 + 1),
        float(half[2]),
        float(half[3]),
        float(self.steps // 2 + 7),
    );
    guards = wake_later(build, climbed, 1.0);
    for index in range(dice.between(2, 3)) {
        build.foe(
            float(self.long) - 2.5,
            3.5 + float(index) * float(self.wide - 7) / 2.0,
            self.steps,
            APOCALYPSE_FOES.pick(dice, self.danger, index == 0),
            180.0,
            waits=guards,
        );
    }
    build.foe(4.0, 3.5, 0, APOCALYPSE_FOES.pick(dice, self.danger), 0.0);
    build.supply(float(self.long) - 2.5, py, self.steps, Q3_HEALTH, "q3");
    build.supply(4.0, float(self.wide) - 3.5, 0, "ammo_cells", "q3");
}

impl ApocalypseKeep.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Apocalypse keep";
    self.source = Q3DM19;
    self.district = level_district(Q3DM19);
    self.long = dice.between(32, 34);
    self.wide = dice.between(28, 30);
    self.keep_top = dice.between(10, 12);
    self.train_side = dice.below(2);
    self.two_pads = dice.chance(0.5);
    self.tall = self.keep_top + OPEN_AIR;
    self.low = -VOID_DROP - 10;
    self.high = self.tall + 1;
    cy = float(self.wide // 2);
    self.enter = Port(face=2, along=cy, floor=0);
    self.leaves = [
        Port(face=0, along=cy, floor=self.keep_top),
        Port(
            face=1 if self.train_side == 0 else 3, along=float(self.long // 2), floor=self.keep_top
        ),
        Port(face=0, along=6.0, floor=2),
        Port(face=3 if self.train_side == 0 else 1, along=float(self.long - 7), floor=2),
    ];
    visitor.place(self);
}

impl ApocalypseKeep.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    cx = self.long // 2;
    cy = self.wide // 2;
    kt = self.keep_top;
    low = -VOID_DROP - 9;
    void = build.room(
        1, 1, low, self.long - 1, self.wide - 1, self.tall, variant=dice.below(3), sky=True
    );
    for z in [0, 2, -1, kt] {
        build.level(void, z);
    }
    deck(build, 1, 4, cx - 6, self.wide - 4, 0, 3);
    deck(build, cx - 6, cy - 4, cx - 4, cy + 4, 0, 3);
    deck(build, cx + 6, 4, self.long - 1, self.wide - 4, 2, 3);
    deck(build, cx + 4, cy - 4, cx + 6, cy + 4, 2, 3);
    up0 = 4 if self.train_side == 0 else cy + 4;
    up1 = cy - 4 if self.train_side == 0 else self.wide - 4;
    down0 = cy + 4 if self.train_side == 0 else 4;
    down1 = self.wide - 4 if self.train_side == 0 else cy - 4;
    deck(build, cx - 6, up0, cx + 6, up1, 1, 3);
    deck(build, cx - 6, down0, cx + 6, down1, -1, 3);
    stair_y = down1 - 4 if self.train_side == 0 else down0 + 1;
    stair(build, cx + 3, stair_y, -1, 0, 3, 3);
    if self.train_side == 0 {
        deck(build, self.long - 9, 1, self.long - 5, 4, 2, 3);
    } else {
        deck(build, self.long - 9, self.wide - 4, self.long - 5, self.wide - 1, 2, 3);
    }
    build.solid(cx - 4, cy - 4, -3, cx + 4, cy + 4, kt);
    throw(
        build,
        void,
        float(cx) - 8.0,
        float(cy) + 0.5,
        0,
        float(cx) - 1.5,
        float(cy) + 0.5,
        kt,
        None,
        [cx - 4, cy - 1, cx - 3, cy + 2],
    );
    if self.two_pads {
        throw(
            build,
            void,
            float(cx) + 8.0,
            float(cy) + 0.5,
            2,
            float(cx) + 1.5,
            float(cy) + 0.5,
            kt,
            None,
            [cx + 3, cy - 1, cx + 4, cy + 2],
        );
    } else {
        side_y = float(cy) + 5.5 if self.train_side == 0 else float(cy) - 4.5;
        throw(
            build,
            void,
            float(self.long) - 5.5,
            side_y,
            2,
            float(self.long) - 5.5,
            float(cy) + 0.5,
            kt,
            None,
            [self.long - 8, cy - 2, self.long - 3, cy + 2],
        );
    }
    ty = cy - 8 if self.train_side == 0 else cy + 4;
    build.widen(void, cx - 2, ty, -2, cx + 2, ty + 4, 1);
    bobbing(
        build,
        void,
        cx - 2,
        ty,
        1,
        kt,
        [0, 2, 3 if self.train_side == 0 else 1],
        [1 if self.train_side == 0 else 3],
    );
    deck(build, cx + 4, cy - 2, self.long - 1, cy + 2, kt, 2);
    if self.train_side == 0 {
        deck(build, cx - 2, cy + 4, cx + 2, self.wide - 1, kt, 2);
    } else {
        deck(build, cx - 2, 1, cx + 2, cy - 4, kt, 2);
    }
    void_pads(
        build,
        void,
        1,
        1,
        self.long - 1,
        self.wide - 1,
        low,
        [
            [6.0, 1.5, 6.0, 5.0, 0.0],
            [6.0, float(self.wide) - 1.5, 6.0, float(self.wide) - 5.0, 0.0],
        ],
        [[5, 4, 8, 5, 0], [5, self.wide - 5, 8, self.wide - 4, 0]],
    );
    shelf_y0 = 1 if self.train_side == 1 else self.wide - 9;
    lip_y = 4 if self.train_side == 1 else self.wide - 5;
    pad_y = 2.0 if self.train_side == 1 else float(self.wide) - 2.0;
    land_y = 7.0 if self.train_side == 1 else float(self.wide) - 7.0;
    lip = [8, lip_y, cx - 6, lip_y + 1];
    foot_shelf(
        build,
        void,
        8,
        shelf_y0,
        cx - 2,
        shelf_y0 + 8,
        -9,
        lip,
        0,
        float(cx) - 5.5,
        pad_y,
        float(cx) - 8.0,
        land_y,
        0,
        lip,
    );
    build.doorway(void, self.enter);
    for port in self.taken {
        build.doorway(void, port);
    }
    build.supply(float(cx) + 0.5, float(cy) + 0.5, kt, "item_quad", "q3");
    build.foe(
        float(cx) + 2.5, float(cy) - 2.5, kt, APOCALYPSE_FOES.pick(dice, self.danger, True), 180.0
    );
    walk_y = float(cy) + 6.5 if self.train_side == 0 else float(cy) - 6.0;
    build.foe(
        float(cx) - 5.5,
        walk_y,
        -1,
        "monster_knight",
        0.0,
        patrol=[[float(cx) - 5.5, walk_y], [float(cx) + 2.0, walk_y]],
    );
    for index in range(dice.between(2, 3)) {
        build.foe(
            float(self.long) - 4.5,
            6.5 + float(index) * float(self.wide - 13) / 2.0,
            2,
            APOCALYPSE_FOES.pick(dice, self.danger),
            180.0,
        );
    }
    landed = build.touch(
        float(cx - 4), float(cy - 4), float(kt), float(cx + 4), float(cy + 4), float(kt + 6)
    );
    bridges = wake_later(build, landed, 1.0);
    build.foe(
        float(self.long) - 3.0,
        float(cy) + 0.5,
        kt,
        APOCALYPSE_FOES.pick(dice, self.danger),
        180.0,
        waits=bridges,
    );
    build.foe(
        float(cx) + 0.5,
        float(self.wide) - 3.0 if self.train_side == 0 else 3.0,
        kt,
        APOCALYPSE_FOES.pick(dice, self.danger),
        270.0 if self.train_side == 0 else 90.0,
        waits=bridges,
    );
    build.supply(4.0, float(cy) + 3.5, 0, Q3_HEALTH, "q3");
    build.supply(float(self.long) - 3.0, float(cy) + 1.5, kt, Q3_HEALTH, "q3");
    build.supply(4.0, float(cy) - 3.5, 0, "ammo_rockets", "q3");
    build.supply(float(cx) - 3.5, pad_y, -9, "item_armor_shard", "q3");
}

impl SkyAltar.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Sky altar (" + ("gold" if self.key == "key_gold" else "silver") + ")";
    self.source = Q3DM19;
    self.district = level_district(Q3DM19);
    self.long = dice.between(30, 32);
    self.hall_wide = dice.between(20, 22);
    self.wide = self.hall_wide + 4;
    self.under = dice.between(-7, -5);
    self.altar_z = dice.between(11, 13);
    self.side = dice.below(2);
    self.bob = dice.chance(0.6);
    self.tall = self.altar_z + OPEN_AIR;
    self.low = self.under - VOID_DROP - 1;
    self.high = self.tall + 1;
    self.enter = Port(face=2, along=float(self.hall_wide // 2), floor=0);
    self.leaves = [];
    visitor.place(self);
}

impl SkyAltar.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    side = self.hall_wide - 1;
    cy = side // 2;
    ch = self.under;
    az = self.altar_z;
    low = ch - VOID_DROP;
    rx1 = self.long - 2;
    ry1 = side - 2;
    room = build.room(1, 1, low, self.long - 1, side, self.tall, variant=dice.below(3), sky=True);
    for z in [0, ch, az] {
        build.level(room, z);
    }
    build.doorway(room, self.enter);
    deck(build, 1, 1, 10, side, 0, 3);
    build.solid(14, 3, ch - 6, rx1, ry1, az);
    chapel = build.room(16, 5, ch, rx1 - 2, ry1 - 2, az - 3, variant=dice.below(3));
    build.level(chapel, ch);
    build.widen(chapel, 14, cy - 2, ch, 16, cy + 2, ch + 8);
    if self.bob {
        bobbing(build, room, 10, cy - 2, ch, 0, [0], [2]);
    } else {
        deck(build, 10, cy - 3, 14, cy + 3, ch, 2);
        throw(
            build,
            room,
            6.0,
            float(cy) + 0.5,
            0,
            12.0,
            float(cy) + 0.5,
            ch,
            [9, cy - 1, 10, cy + 2],
            None,
        );
    }
    hx = (16 + rx1 - 2) // 2 - 3;
    hy = 6 if self.side == 0 else ry1 - 8;
    build.widen(room, hx, hy, az - 3, hx + 6, hy + 6, az);
    throw(
        build,
        room,
        float(hx) + 1.0,
        float(hy) + 3.0,
        ch,
        float(hx) + 7.5,
        float(hy) + 3.0,
        az,
        None,
        [hx + 6, hy + 1, hx + 7, hy + 5],
    );
    build.teleporter(float(hx) - 2.5, float(cy) + 0.5, az, 4.0, float(cy) + 0.5, 0, 0.0);
    void_pads(
        build,
        room,
        1,
        1,
        self.long - 1,
        side,
        low,
        [[15.0, 2.0, 6.0, 2.0, 0.0]],
        [[9, 1, 10, 3, 0]],
    );
    key_ambush(
        build,
        self.key,
        float(rx1) - 3.0,
        float(cy) + 0.5,
        az,
        side,
        0,
        [2, 6],
        [APOCALYPSE_FOES.pick(dice, self.danger, True), APOCALYPSE_FOES.pick(dice, self.danger)],
    );
    build.foe(float(rx1) - 2.5, 4.5, az, APOCALYPSE_FOES.pick(dice, self.danger), 180.0);
    build.foe(
        float(rx1) - 4.5,
        float(ry1) - 4.5 if self.side == 0 else 7.5,
        ch,
        APOCALYPSE_FOES.pick(dice, self.danger),
        180.0,
    );
    build.supply(2.5, 2.5, 0, Q3_HEALTH, "q3");
    build.supply(18.0, 7.0 if self.side == 1 else float(ry1) - 4.0, ch, "ammo_rockets", "q3");
}

impl VoidGate.choose with Lay entry {
    dice = visitor.dice_for(self);
    self.title = "Void gate" + (" (" + self.key[4:] + " door)" if self.key else "");
    self.source = Q3DM19;
    self.district = level_district(Q3DM19);
    self.long = dice.between(32, 34);
    self.wide = dice.between(18, 20);
    self.shuttle = dice.chance(0.5);
    self.exit_z = 0 if self.shuttle else dice.between(2, 4);
    self.tall = self.exit_z + OPEN_AIR;
    self.low = -VOID_DROP - 1;
    self.high = self.tall + 1;
    self.enter = Port(face=2, along=float(self.wide // 2), floor=0);
    self.leaves = [];
    visitor.place(self);
}

impl VoidGate.rise with Raise entry {
    build = visitor.build;
    dice = build.begin(self);
    middle = self.wide // 2;
    py = float(middle) + 0.5;
    low = -VOID_DROP;
    wall = 7;
    hall = build.room(1, 1, 0, wall, self.wide - 1, 10, variant=dice.below(3));
    void = build.room(
        wall + 1, 1, low, self.long - 1, self.wide - 1, self.tall, variant=dice.below(3), sky=True
    );
    build.level(void, 0);
    build.level(void, self.exit_z);
    build.doorway(hall, self.enter);
    build.widen(void, wall, middle - 2, 0, wall + 1, middle + 2, 8);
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
    ex = wall + 8;
    deck(build, wall + 1, 1, ex, self.wide - 1, 0, 3);
    ix = self.long - 9;
    deck(build, ix, middle - 4, self.long - 1, middle + 5, self.exit_z, 2);
    throw(
        build,
        void,
        float(ex) - 2.5,
        py - 3.0,
        0,
        float(ix) + 3.0,
        py - 3.0,
        self.exit_z,
        [ex - 1, middle - 5, ex, middle - 1],
        [ix, middle - 5, ix + 1, middle - 1],
    );
    if self.shuttle {
        build.train(
            [4.0, 4.0, 1.0],
            [[float(ex), float(middle), -1.0], [float(ix) - 4.0, float(middle), -1.0]],
            90.0,
            2.0,
        );
        keep_box(build, void, ex - 1, middle, ex, middle + 4, 0);
        keep_box(build, void, ix, middle, ix + 1, middle + 4, 0);
    }
    build.way_out(float(self.long) - 3.5, py + 1.0, self.exit_z);
    void_pads(
        build,
        void,
        wall + 1,
        1,
        self.long - 1,
        self.wide - 1,
        low,
        [[float(ex) + 4.0, 3.0, float(ex) - 3.0, 3.0, 0.0]],
        [[ex - 1, 2, ex, 5, 0]],
    );
    door = build.touch(
        float(wall + 1), float(middle - 2), 0.0, float(wall + 3), float(middle + 2), 6.0
    );
    guards = build.waiting();
    door +>:Fires:+> guards;
    for index in range(dice.between(2, 3)) {
        build.foe(
            float(ix) + 2.5 + float(index % 2) * 2.0,
            py - 3.0 + float(index) * 3.0,
            self.exit_z,
            APOCALYPSE_FOES.pick(dice, self.danger, index == 0),
            180.0,
            waits=guards,
        );
    }
    for index in range(dice.between(1, 2)) {
        build.foe(
            float(wall) - 3.5,
            2.5 + float(index) * 4.0,
            0,
            APOCALYPSE_FOES.pick(dice, self.danger),
            180.0,
        );
    }
    build.supply(2.5, 2.5, 0, Q3_HEALTH, "q3");
    build.supply(float(ex) - 2.0, float(self.wide) - 2.5, 0, Q3_HEALTH, "q3");
}

impl make_q3dm19(name: str, key: str) -> Prefab {
    if name == "landing" {
        return VoidLanding();
    }
    if name == "crossing" {
        return BobbingCrossing();
    }
    if name == "spire" {
        return SpireStair();
    }
    if name == "keep" {
        return ApocalypseKeep();
    }
    if name == "altar" {
        return SkyAltar(key=key or "key_silver");
    }
    return VoidGate(key=key);
}
