impl shadow_caster(collision: CollisionMap) -> CollisionMap {
    return collision.for_body(0.0, 0.0, Vec3(x=-15.0, y=-15.0, z=0.0), Vec3(x=15.0, y=15.0, z=2.0));
}

impl shadow_strength(fraction: float) -> float {
    return max(0.0, min(1.0, 1.0 - fraction));
}

impl ShadowCut.matches(pos: Vec3, normal: Vec3, yaw: float) -> bool {
    return self.pos.sub(pos).length() < 0.01
        and self.normal.sub(normal).length() < 0.0001
        and abs(self.yaw - yaw) < 0.0001;
}

impl ShadowSight.misses(centre: Vec3, radius: float) -> bool {
    toward = centre.sub(self.eye);
    depth = toward.dot(self.forward);
    aside = toward.sub(self.forward.scale(depth)).length();
    return aside * self.cosine - depth * self.sine > radius;
}

impl CastShadows.begin with World entry {
    self.world = here;
    self.movers = [i for i in range(len(self.collision.models)) if self.collision.models[i] > 0];
    person = self.player;
    if person is not None {
        self.cast(person, self.player_height, person.yaw);
    }
    visit [here ->:HasOpponent:->];
    visit [here ->:HasCorpse:->];
}

impl CastShadows.shade with Opponent entry {
    if here.arena and not here.dormant and here.visual.visible {
        self.cast(here, here.eye_height, self.legs_yaw(here.visual, here.yaw));
    }
}

impl CastShadows.rest with Corpse entry {
    self.cast(here, here.eye_height, self.legs_yaw(here.body, here.yaw));
}

impl CastShadows.legs_yaw(visual: Visual, yaw: float) -> float {
    if isinstance(visual, PlayerRig) {
        return math.radians(visual.legs_angles.y);
    }
    return yaw;
}

impl CastShadows.cast(body: Entity, height: float, yaw: float) {
    world = self.world;
    if world is None {
        return;
    }
    if isinstance(body, Actor) {
        for power in [body ->:Empowered:->][?:Powerup] {
            if power.kind == "invisibility" and power.remaining != 0.0 {
                return;
            }
        }
    }
    origin = self.blend.place(body.tick_pose, body.pos).sub(Vec3(z=height));
    sight = self.sight;
    if sight is not None
        and sight.misses(
            origin.sub(Vec3(z=SHADOW_DISTANCE * 0.5)), SHADOW_DISTANCE * 0.5 + SHADOW_RADIUS * 1.5
        )
    {
        return;
    }
    trace = self.collision.trace(origin, origin.sub(Vec3(z=SHADOW_DISTANCE)), exclude=self.movers);
    if trace.fraction >= 1.0 or trace.start_solid {
        return;
    }
    fragments: list[list[Vec3]] = [];
    cut_before = False;
    for cut in self.kept {
        if cut.matches(trace.end, trace.normal, yaw) {
            fragments = cut.fragments;
            cut_before = True;
            break;
        }
    }
    if not cut_before {
        fragments = mark_fragments(world, trace.end, trace.normal, yaw, SHADOW_RADIUS);
    }
    self.cuts.append(ShadowCut(pos=trace.end, normal=trace.normal, yaw=yaw, fragments=fragments));
    if not fragments {
        return;
    }
    shade = shadow_strength(trace.fraction);
    self.marks.append(
        ImpactMark(
            pos=trace.end,
            normal=trace.normal,
            shader=SHADOW_MARK,
            radius=SHADOW_RADIUS,
            angle=yaw,
            color=Vec3(x=shade, y=shade, z=shade),
            fragments=fragments,
        ),
    );
}
