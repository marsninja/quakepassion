impl Mortality.random -> float {
    self.roll = (self.roll * 48271) % 2147483647;
    return float(self.roll) / 2147483647.0;
}

impl Mortality.struck -> bool {
    return self.dead and self.rule.shootable and not self.gibbed;
}

impl Mortality.wants_back(held: bool) -> bool {
    if not self.dead {
        return False;
    }
    rule = self.rule;
    pressed = held and not self.held;
    self.held = held;
    if self.clock <= self.ready {
        if rule.latches and pressed {
            self.latched = True;
        }
        return False;
    }
    if rule.forced > 0.0 and self.clock - self.ready > rule.forced {
        return True;
    }
    if rule.release_first {
        if not self.released {
            self.released = not held;
            return False;
        }
        return held;
    }
    if rule.latches {
        return pressed or self.latched;
    }
    return held;
}

impl in_touch(player: Player, walking: bool, away: bool = False) -> bool {
    return walking and not away and player.health > 0;
}

impl mortality_of(player: Player) -> Mortality {
    found = [player ->:HasMortality:->][?:Mortality];
    if found {
        return found[0];
    }
    fallen = Mortality();
    player +>:HasMortality:+> fallen;
    return fallen;
}

impl body_struck(player: Player) -> bool {
    for fallen in [player ->:HasMortality:->][?:Mortality] {
        if fallen.struck() {
            return True;
        }
    }
    return False;
}

impl death_pending(player: Player) -> bool {
    if player.health > 0 {
        return False;
    }
    for fallen in [player ->:HasMortality:->][?:Mortality] {
        return not fallen.dead;
    }
    return False;
}

impl body_gibbed(player: Player) -> bool {
    for fallen in [player ->:HasMortality:->][?:Mortality] {
        if fallen.dead and fallen.gibbed {
            return True;
        }
    }
    return False;
}

impl take_form(body: Player, collision: CollisionMap, form: BodyForm) {
    origin = body.pos.sub(Vec3(z=collision.eye_height - form.lift));
    collision.top_drop = form.top_drop;
    collision.eye_height = form.eye_height;
    body.pos = origin.add(Vec3(z=form.eye_height));
}

impl stand_again(player: Player, collision: CollisionMap, profile: MovementProfile) {
    for fallen in [player ->:HasMortality:->][?:Mortality] {
        fallen.dead = False;
        fallen.gibbed = False;
        fallen.clock = 0.0;
    }
    player.crouched = False;
    take_form(player, collision, BodyForm(eye_height=profile.stand_eye_height));
}

impl head_velocity(style: str, overkill: int, dice: GibDice) -> Vec3 {
    if style != "q2" {
        return gib_velocity(style, overkill, dice);
    }
    return Vec3(
        x=100.0 * dice.signed(), y=100.0 * dice.signed(), z=200.0 + 100.0 * dice.roll()
    ).scale(0.7 if overkill < 50 else 1.2);
}

impl LieDead.lie with Player entry {
    if here.health > 0 or self.dt <= 0.0 {
        return;
    }
    fallen = mortality_of(here);
    rule = fallen.rule;
    if not fallen.dead {
        self.fall(here, fallen);
    }
    fallen.clock += self.dt;
    if not fallen.gibbed
        and (self.died or rule.shootable)
        and here.death_overkill > fallen.spared
        and gibs_at(rule.gibs, -here.death_overkill)
    {
        self.burst_body(here, fallen);
    }
    if rule.tossed {
        self.toss(here, fallen);
        return;
    }
    if here.grounded and (rule.head_drags or not fallen.gibbed) {
        self.drag(here, rule.drag);
    }
    here spawn MovePlayer(
        collision=self.collision,
        water_depth=self.water_depth,
        current=self.current,
        profile=self.profile,
        dt=self.dt,
    );
}

impl LieDead.fall(body: Player, fallen: Mortality) {
    rule = fallen.rule;
    self.died = True;
    fallen.dead = True;
    fallen.gibbed = False;
    fallen.spared = -1;
    world = self.world;
    if rule.whole_in_void
        and world is not None
        and in_no_drop(world, body.pos.sub(Vec3(z=self.collision.eye_height)))
    {
        fallen.spared = body.death_overkill;
    }
    fallen.clock = 0.0;
    fallen.held = True;
    fallen.released = False;
    fallen.latched = False;
    take_form(body, self.collision, rule.lying);
    body.crouched = False;
    fallen.roll = 1
        + (
            fallen.roll * 31
            + int(abs(body.pos.x) * 8.0) * 7919
            + int(abs(body.pos.y) * 8.0) * 104729
            + int(abs(body.yaw) * 1000.0)
        )
            % 2147483646;
    fallen.random();
    if rule.tossed {
        body.grounded = False;
        if body.velocity.z < 10.0 {
            body.velocity.z += fallen.random() * rule.kick;
        }
    }
    fallen.ready = rule.delay;
    if rule.sequences and not gibs_at(rule.gibs, -body.death_overkill) {
        choice = min(len(rule.sequences) - 1, int(fallen.random() * float(len(rule.sequences))));
        fallen.ready += rule.weapon_sequences.get(self.weapon, rule.sequences[choice]);
    }
}

impl LieDead.burst_body(body: Player, fallen: Mortality) {
    rule = fallen.rule;
    gibs = rule.gibs;
    if gibs is None {
        return;
    }
    world = self.world;
    seed = int(fallen.random() * 2147483646.0) + 1;
    if world is not None {
        self.thrown = throw_gibs(
            world,
            body,
            gibs,
            body.pos.sub(Vec3(z=self.collision.eye_height)),
            body.death_overkill,
            seed,
            body.velocity,
        );
    }
    fallen.gibbed = True;
    self.burst = True;
    if rule.head_thrown {
        flung = head_velocity(
            gibs.style, body.death_overkill, GibDice(seed=int(fallen.random() * 2147483646.0) + 1)
        );
        body.velocity = body.velocity.add(flung) if rule.head_keeps_speed else flung;
        body.grounded = False;
    }
    take_form(body, self.collision, rule.head);
}

impl LieDead.drag(body: Player, amount: float) {
    speed = body.velocity.length() - amount;
    body.velocity = body.velocity.normalized().scale(speed) if speed > 0.0 else Vec3();
}

impl LieDead.toss(body: Player, fallen: Mortality) {
    if body.grounded {
        self.drag(body, fallen.rule.drag);
        return;
    }
    bounce = fallen.rule.head_bounce if fallen.gibbed else 0.0;
    start = body.pos.sub(Vec3(z=self.collision.eye_height));
    body.velocity.z -= self.profile.gravity * self.dt;
    hit = self.collision.trace(start, start.add(body.velocity.scale(self.dt)));
    if hit.start_solid {
        body.velocity = Vec3();
        body.grounded = True;
        return;
    }
    body.pos = hit.end.add(Vec3(z=self.collision.eye_height));
    if hit.fraction >= 1.0 {
        return;
    }
    body.velocity = body.velocity.sub(
        hit.normal.scale(body.velocity.dot(hit.normal) * (1.0 + bounce))
    );
    if hit.normal.z > 0.7 and (bounce <= 0.0 or body.velocity.z < 60.0) {
        body.velocity = Vec3();
        body.grounded = True;
    }
}
