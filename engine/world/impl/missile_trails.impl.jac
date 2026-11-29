impl TrailEmitter.new_frame(clock: float) -> bool {
    if clock <= self.framed {
        return False;
    }
    self.framed = clock;
    return True;
}

impl EmitTrails.begin with World entry {
    found = [here ->:HasParticles:->][?:ParticleField];
    if not found {
        return;
    }
    self.field = found[0];
    visit [here ->:HasProjectile:->];
    visit [here ->:HasGib:->];
    visit [here ->:HasFixture:->];
}

impl EmitTrails.emitter_of(owner: Projectile | Gib | Fixture, at: Vec3) -> TrailEmitter {
    emitters = [owner ->:LeavesTrail:->][?:TrailEmitter];
    if emitters {
        return emitters[0];
    }
    field = self.field;
    emitter = TrailEmitter(last=at.add(Vec3()), since=field.clock if field is not None else 0.0);
    owner +>:LeavesTrail:+> emitter;
    return emitter;
}

impl EmitTrails.missile with Projectile entry {
    field = self.field;
    if field is None or here.phase != 0 {
        return;
    }
    end = self.blend.place(here.tick_pose, here.pos);
    emitter = self.emitter_of(here, end);
    effect = here.effect;
    start = emitter.last;
    if effect in QUAKE_MISSILE_TRAILS {
        quake_rocket_trail(field, start, end, QUAKE_MISSILE_TRAILS[effect]);
    } elif effect == "q2_rocket" {
        emitter.count = quake2_rocket_trail(field, start, end, emitter.count);
    } elif effect == "q2_bolt" {
        quake2_blaster_trail(field, start, end);
    } elif effect in ["q2_grenade", "q2_handgrenade"] {
        emitter.count = quake2_diminishing_trail(field, start, end, emitter.count, False);
    } elif effect == "q2_bfg" {
        if emitter.new_frame(field.clock) {
            quake2_bfg_particles(field, end);
        }
    } elif effect in ["q3_rocket", "q3_grenade"] {
        if here.velocity.length() > 0.0 {
            rocket = effect == "q3_rocket";
            emitter.since = quake3_smoke_trail(
                field,
                start,
                end,
                emitter.since,
                field.clock,
                64.0 if rocket else 32.0,
                2.0 if rocket else 0.7,
            );
        }
        emitter.since = field.clock;
    }
    emitter.last = end.add(Vec3());
}

impl EmitTrails.gib with Gib entry {
    field = self.field;
    if field is None {
        return;
    }
    end = self.blend.place(here.tick_pose, here.pos);
    emitter = self.emitter_of(here, end);
    start = emitter.last;
    if field.game == "q1" {
        for resource in [here.visual ->:UsesModel:->][?:ModelResource] {
            kind = quake_trail_kind(resource.model.flags);
            if kind >= 0 {
                quake_rocket_trail(field, start, end, kind);
            }
            break;
        }
    } elif field.game == "q2" {
        emitter.count = quake2_diminishing_trail(field, start, end, emitter.count, True);
    } elif field.game == "q3" {
        if not here.resting {
            quake3_blood_trail(field, start, end, emitter.since, field.clock);
        }
        emitter.since = field.clock;
    }
    emitter.last = end.add(Vec3());
}

impl EmitTrails.sparkle with Fixture entry {
    field = self.field;
    if field is None or here.effect != "teleporter" {
        return;
    }
    if self.emitter_of(here, here.pos).new_frame(field.clock) {
        quake2_teleporter_particles(field, here.pos);
    }
}
