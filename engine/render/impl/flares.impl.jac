impl flare_fog(level: Level, fog: int, origin: Vec3, eye: Vec3, forward: Vec3) -> float {
    if fog < 0 or fog >= len(level.bsp.fogs) {
        return 1.0;
    }
    coords = fog_coords(level.bsp.fogs[fog], origin, eye, forward);
    return 1.0 - fog_density(coords[0], coords[1]);
}

impl flare_reach(depth: float, size: float, tan_x: float) -> float {
    return (size / 640.0 + 8.0 / depth) * 2.0 * depth * tan_x;
}

impl ViewLens.place(point: Vec3) -> FlarePlace {
    c = self.combined;
    m = self.modelview;
    w = float(c.m3) * point.x + float(c.m7) * point.y + float(c.m11) * point.z + float(c.m15);
    x = float(c.m0) * point.x + float(c.m4) * point.y + float(c.m8) * point.z + float(c.m12);
    y = float(c.m1) * point.x + float(c.m5) * point.y + float(c.m9) * point.z + float(c.m13);
    z = float(c.m2) * point.x + float(c.m6) * point.y + float(c.m10) * point.z + float(c.m14);
    if x >= w or x <= -w or y >= w or y <= -w or z >= w or z <= -w {
        return FlarePlace();
    }
    eye_z = float(m.m2) * point.x + float(m.m6) * point.y + float(m.m10) * point.z + float(m.m14);
    return FlarePlace(on_screen=True, x=x / w, y=y / w, depth=-eye_z);
}

impl ViewLens.depth_from(spot: FlarePlace, value: float) -> float {
    p = self.projection;
    slant = float(p.m2) * spot.x / float(p.m0) + float(p.m6) * spot.y / float(p.m5);
    divisor = slant - float(p.m10) - (2.0 * value - 1.0);
    if divisor == 0.0 {
        return 1000000.0;
    }
    return -float(p.m14) / divisor;
}

impl ViewLens.scene_depth(spot: FlarePlace) -> float {
    return self.depth_from(spot, read_depth(spot.x, spot.y));
}

impl FlareRenderer.declare(shell: Shell) {
    self.cvars.flares = shell.register(self.cvars.flares);
    self.cvars.size = shell.register(self.cvars.size);
    self.cvars.fade = shell.register(self.cvars.fade);
}

impl FlareRenderer.upload(level: Level) {
    self.close();
    if level.flare_image is None {
        return;
    }
    self.texture = upload_skin(level.flare_image);
    rlTextureParameters(u32(self.texture), i32(10242), i32(33071));
    rlTextureParameters(u32(self.texture), i32(10243), i32(33071));
}

impl FlareRenderer.draw(
    world: World,
    level: Level,
    shown: dict[int, bool],
    quads: EffectQuads,
    eye: Vec3,
    forward: Vec3,
    now: float,
    portal: bool = False,
) {
    self.adds = 0;
    self.tests = 0;
    self.renders = 0;
    if self.texture == 0 or not self.cvars.flares.on() {
        return;
    }
    lens = ViewLens(
        combined=view_projection(), modelview=view_matrix(), projection=projection_matrix()
    );
    frame = 0;
    if portal {
        self.portal_frame += 1;
        frame = self.portal_frame;
    } else {
        self.frame += 1;
        frame = self.frame;
    }
    watch = world spawn WatchFlares(
        lens=lens,
        eye=eye,
        shown=shown,
        frame=frame,
        now=now,
        fade_rate=self.cvars.fade.number,
        portal=portal,
    );
    self.adds = watch.adds;
    self.tests = watch.tests;
    self.renders = len(watch.lit);
    if not watch.lit {
        return;
    }
    side = forward.cross(Vec3(z=1.0));
    if side.length() < 0.001 {
        side = Vec3(y=-1.0);
    }
    side = side.normalized();
    tan_x = 1.0 / max(0.0001, abs(float(lens.projection.m0)));
    quads.open();
    quads.side = side;
    quads.up = side.cross(forward).normalized();
    for flare in watch.lit {
        sight = flare.sight(portal);
        reach = flare_reach(sight.spot.depth, self.cvars.size.number, tan_x);
        color = sight.shade.scale(
            sight.intensity * flare_fog(level, flare.fog, flare.origin, eye, forward)
        );
        quads.add(
            self.texture,
            EFFECT_BLEND_ADD,
            flare.origin,
            Vec3(),
            Vec3(),
            -reach,
            -reach,
            reach,
            reach,
            0.0,
            1.0,
            1.0,
            0.0,
            effect_byte(color.x),
            effect_byte(color.y),
            effect_byte(color.z),
            255,
        );
    }
    quads.flush(depth_test=False);
}

impl FlareRenderer.close {
    if self.texture != 0 {
        rlUnloadTexture(u32(self.texture));
        self.texture = 0;
    }
}
