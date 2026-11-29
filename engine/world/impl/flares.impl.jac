impl FlareSight.add(frame: int, now: float, shade: Vec3, spot: FlarePlace) {
    if self.added != frame - 1 {
        self.visible = False;
        self.fade_time = now - 2.0;
    }
    self.added = frame;
    self.shade = shade;
    self.spot = spot;
}

impl FlareSight.settle(seen: bool, now: float, rate: float) {
    fade = 0.0;
    if seen {
        if not self.visible {
            self.visible = True;
            self.fade_time = now - 0.001;
        }
        fade = (now - self.fade_time) * rate;
    } else {
        if self.visible {
            self.visible = False;
            self.fade_time = now - 0.001;
        }
        fade = 1.0 - (now - self.fade_time) * rate;
    }
    self.intensity = max(0.0, min(1.0, fade));
}

impl LightFlare.sight(portal: bool) -> FlareSight {
    return self.portal if portal else self.main;
}

impl LightFlare.shade_from(eye: Vec3) -> Vec3 {
    facing = eye.sub(self.origin).normalized().dot(self.normal);
    return self.color.scale(max(0.0, facing));
}

impl seed_flares(world: World, surfaces: list[FlareSurface]) {
    for surface in surfaces {
        world +>:HasFlare:+> LightFlare(
            face=surface.face,
            origin=surface.origin,
            color=surface.color,
            normal=surface.normal,
            fog=surface.fog,
            main=FlareSight(),
            portal=FlareSight(),
        );
    }
}

impl WatchFlares.begin with World entry {
    visit [here ->:HasFlare:->];
}

impl WatchFlares.watch with LightFlare entry {
    sight = here.sight(self.portal);
    if here.face in self.shown {
        spot = self.lens.place(here.origin);
        if spot.on_screen {
            sight.add(self.frame, self.now, here.shade_from(self.eye), spot);
            self.adds += 1;
        }
    }
    if sight.added < self.frame - 1 {
        sight.intensity = 0.0;
        return;
    }
    self.tests += 1;
    seen = sight.spot.depth - self.lens.scene_depth(sight.spot) < FLARE_DEPTH_SLACK;
    sight.settle(seen, self.now, self.fade_rate);
    if sight.intensity > 0.0 {
        self.lit.append(here);
    }
}
