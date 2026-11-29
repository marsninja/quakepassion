impl GibDice.roll -> float {
    self.seed = (self.seed * 48271) % 2147483647;
    return float(self.seed) / 2147483647.0;
}

impl GibDice.signed -> float {
    return self.roll() * 2.0 - 1.0;
}

impl gib_velocity(style: str, overkill: int, dice: GibDice) -> Vec3 {
    if style == "q3" {
        return Vec3(
            x=dice.signed() * 250.0, y=dice.signed() * 250.0, z=250.0 + dice.signed() * 250.0
        );
    }
    if style == "q2" {
        v = Vec3(x=100.0 * dice.signed(), y=100.0 * dice.signed(), z=200.0 + 100.0 * dice.roll());
        v = v.scale(0.7 if overkill < 50 else 1.2);
        return Vec3(
            x=max(-300.0, min(300.0, v.x)),
            y=max(-300.0, min(300.0, v.y)),
            z=max(200.0, min(500.0, v.z)),
        );
    }
    v = Vec3(x=100.0 * dice.signed(), y=100.0 * dice.signed(), z=200.0 + 100.0 * dice.roll());
    health = -overkill;
    if health > -50 {
        return v.scale(0.7);
    }
    if health > -200 {
        return v.scale(2.0);
    }
    return v.scale(10.0);
}

impl gibs_at(rule: GibRule | None, health: int) -> bool {
    return rule is not None and health <= rule.threshold;
}

impl launch_gib(
    world: World,
    victim: Entity,
    model: ModelResource,
    rule: GibRule,
    origin: Vec3,
    overkill: int,
    dice: GibDice,
    head: bool = False,
    base: Vec3 = Vec3(),
) -> Gib {
    gib = Gib(pos=origin.add(Vec3(z=8.0 if head else 0.0)), yaw=victim.yaw);
    velocity = gib_velocity(rule.style, overkill, dice);
    if rule.style == "q2" {
        velocity = base.add(velocity.scale(0.5));
        gib.toss = True;
    }
    if rule.style == "q3" {
        gib.backoff = 2.0;
        gib.damping = 0.6;
        gib.stop_speed = 40.0;
        gib.remaining = 5.0 + dice.roll() * 3.0;
    } else {
        gib.remaining = 10.0 + dice.roll() * 10.0;
        if head {
            gib.spin = Vec3(y=dice.signed() * 600.0);
        } else {
            gib.spin = Vec3(x=dice.roll() * 600.0, y=dice.roll() * 600.0, z=dice.roll() * 600.0);
        }
    }
    gib.lasting = head and rule.style == "q1";
    gib.velocity = velocity;
    gib.visual = attach_model(gib, model);
    area = area_of(victim);
    if area is not None {
        move_to_area(gib, area);
    }
    world +>:HasGib:+> gib;
    return gib;
}

impl throw_gibs(
    world: World,
    victim: Entity,
    rule: GibRule,
    origin: Vec3,
    overkill: int,
    seed: int,
    base: Vec3 = Vec3(),
) -> int {
    dice = GibDice(seed=max(1, seed % 2147483647));
    links = [edge victim ->:GibsInto:->];
    models = [victim ->:GibsInto:->][?:ModelResource];
    thrown = 0;
    for index in range(min(len(links), len(models))) {
        link = links[index];
        for piece in range(link.count) {
            launch_gib(world, victim, models[index], rule, origin, overkill, dice, link.head, base);
            thrown += 1;
        }
    }
    return thrown;
}

impl GibTick.begin with World entry {
    self.world = here;
    if self.dt > 0.0 {
        visit [here ->:HasGib:->];
    }
}

impl GibTick.fly with Gib entry {
    world = self.world;
    if world is None {
        return;
    }
    if not here.lasting {
        here.remaining -= self.dt;
        if here.remaining <= 0.0 {
            for link in [edge here ->:In:->] {
                del link;
            }
            here.visual.visible = False;
            world del --> here;
            return;
        }
    }
    if here.resting {
        return;
    }
    here.visual.pitch += math.radians(here.spin.x * self.dt);
    here.yaw += math.radians(here.spin.y * self.dt);
    here.visual.roll += math.radians(here.spin.z * self.dt);
    here.velocity.z -= 800.0 * self.dt;
    finish = here.pos.add(here.velocity.scale(self.dt));
    trace = self.collision.trace_point(here.pos, finish);
    if trace.start_solid {
        here.resting = True;
        return;
    }
    here.pos = here.pos.lerp(finish, trace.fraction);
    if trace.fraction >= 1.0 {
        return;
    }
    normal = trace.normal;
    here.pos = here.pos.add(normal.scale(0.1));
    here.velocity = here.velocity.sub(normal.scale(here.velocity.dot(normal) * here.backoff)).scale(
        here.damping
    );
    if normal.z > 0.7 and (here.toss or here.velocity.z < here.stop_speed) {
        here.velocity = Vec3();
        here.spin = Vec3();
        here.resting = True;
    }
}
