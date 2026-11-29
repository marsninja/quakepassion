impl HullStep.near(view: CollisionMap, origin: Vec3, margin: float) -> bool {
    box = self.bounds;
    if box is None {
        return view.reaches(self.index, origin, margin);
    }
    return origin.x >= box.mins.x - margin
        and origin.x <= box.maxs.x + margin
        and origin.y >= box.mins.y - margin
        and origin.y <= box.maxs.y + margin
        and origin.z >= box.mins.z - margin
        and origin.z <= box.maxs.z + margin;
}

impl HullStep.carry(point: Vec3) -> Vec3 {
    local = point.sub(self.offset_from);
    if self.turn_from is not None {
        local = self.turn_from.inverse(local);
    }
    if self.turn_to is not None {
        local = self.turn_to.apply(local);
    }
    return self.offset_to.add(local);
}

impl Pushable.origin -> Vec3 {
    body = self.entity;
    if isinstance(body, Opponent) {
        return body.standing().sub(self.lift);
    }
    return body.pos.sub(self.lift);
}

impl Pushable.settled -> bool {
    body = self.entity;
    if isinstance(body, Player) {
        return body.velocity.z <= 0.0;
    }
    return True;
}

impl Pushable.present -> bool {
    body = self.entity;
    if isinstance(body, Opponent) {
        return not body.dormant and (body.health > 0 or (not body.gibbed and body.visual.visible));
    }
    if isinstance(body, Pickup) {
        return not in_flight(body) and not [body <-:Drops:<-];
    }
    return True;
}

impl Pushable.blocks(game: str) -> bool {
    body = self.entity;
    if isinstance(body, Player) {
        return body.health > 0;
    }
    if isinstance(body, Pickup) {
        return game != "q1" and body.active;
    }
    return False;
}

impl hull_contact(view: CollisionMap, index: int, start: Vec3, finish: Vec3) -> Trace {
    body = view.body;
    return hull_sweep(
        view.hulls[index],
        start,
        finish,
        view.offsets[index],
        view.top_drop,
        False,
        view.turns.get(index, None),
        body if body is not None and body.planes else None,
    );
}

impl reach_margin(view: CollisionMap) -> float {
    body = view.body;
    if body is None {
        return 1.0;
    }
    return 1.0
        + max(
            max(abs(body.lo.x), abs(body.lo.y)),
            max(abs(body.lo.z), max(max(abs(body.hi.x), abs(body.hi.y)), abs(body.hi.z))),
        );
}

impl stands_on(body: Pushable, step: HullStep) -> bool {
    origin = body.origin();
    if body.view.passes(step.index) or not step.near(body.view, origin, body.margin) {
        return False;
    }
    support = hull_contact(body.view, step.index, origin, origin.add(Vec3(z=-0.25)));
    return not support.start_solid and support.fraction < 1.0 and support.normal.z >= 0.7;
}

impl caught_by(body: Pushable, step: HullStep) -> bool {
    origin = body.origin();
    if body.view.passes(step.index) or not step.near(body.view, origin, body.margin) {
        return False;
    }
    return hull_contact(body.view, step.index, origin, origin).start_solid;
}

impl clear_at(body: Pushable, origin: Vec3) -> bool {
    return not body.view.trace(origin, origin).start_solid;
}

impl held_by(body: Pushable, steps: list[HullStep]) -> HullStep | None {
    if not body.settled() {
        return None;
    }
    for step in steps {
        if stands_on(body, step) {
            return step;
        }
    }
    return None;
}

impl riders_of(hulls: list[int], bodies: list[Pushable]) -> list[Pushable] {
    steps = [HullStep(index=index, offset_from=Vec3(), offset_to=Vec3()) for index in hulls];
    return [body for body in bodies if held_by(body, steps) is not None and body.present()];
}

impl place_steps(collision: CollisionMap, steps: list[HullStep], forward: bool) {
    for step in steps {
        collision.set_offset(step.index, step.offset_to if forward else step.offset_from);
        turn = step.turn_to if forward else step.turn_from;
        if turn is not None or step.index in collision.turns {
            collision.set_turn(step.index, turn);
        }
    }
}

impl steps_extent(collision: CollisionMap, steps: list[HullStep]) -> AABB {
    lo = Vec3(x=1.0e30, y=1.0e30, z=1.0e30);
    hi = Vec3(x=-1.0e30, y=-1.0e30, z=-1.0e30);
    whole = len(collision.bounds) == len(collision.hulls);
    for step in steps {
        box = step.bounds;
        if box is None {
            if not whole {
                return AABB(
                    mins=Vec3(x=-1.0e30, y=-1.0e30, z=-1.0e30),
                    maxs=Vec3(x=1.0e30, y=1.0e30, z=1.0e30),
                );
            }
            box = collision.bounds[step.index];
        }
        lo = Vec3(x=min(lo.x, box.mins.x), y=min(lo.y, box.mins.y), z=min(lo.z, box.mins.z));
        hi = Vec3(x=max(hi.x, box.maxs.x), y=max(hi.y, box.maxs.y), z=max(hi.z, box.maxs.z));
    }
    return AABB(mins=lo, maxs=hi);
}

impl push_move(
    collision: CollisionMap, steps: list[HullStep], bodies: list[Pushable], game: str
) -> Pushable | None {
    extent = steps_extent(collision, steps);
    nearby: list[Pushable] = [];
    reach: list[list[HullStep]] = [];
    for body in bodies {
        spot = body.entity.pos;
        lift = body.lift;
        slack = body.margin;
        x = spot.x - lift.x;
        y = spot.y - lift.y;
        z = spot.z - lift.z;
        if x < extent.mins.x - slack
            or x > extent.maxs.x + slack
            or y < extent.mins.y - slack
            or y > extent.maxs.y + slack
            or z < extent.mins.z - slack
            or z > extent.maxs.z + slack
        {
            continue;
        }
        origin = Vec3(x=x, y=y, z=z);
        close = [step for step in steps if step.near(body.view, origin, slack)];
        if close and body.present() {
            nearby.append(body);
            reach.append(close);
        }
    }
    holds = [held_by(nearby[i], reach[i]) for i in range(len(nearby))];
    place_steps(collision, steps, True);
    moved: list[Pushable] = [];
    places: list[Vec3] = [];
    carriers: list[HullStep] = [];
    indices = [step.index for step in steps];
    for i in range(len(nearby)) {
        body = nearby[i];
        step = holds[i];
        rider = step is not None;
        if step is None {
            for candidate in reach[i] {
                if caught_by(body, candidate) {
                    step = candidate;
                    break;
                }
            }
        }
        if step is None {
            continue;
        }
        origin = body.origin();
        destination = step.carry(origin);
        if game == "q1" {
            path = body.view.trace(origin, destination, exclude=indices);
            destination = path.end if not path.start_solid else origin;
        }
        if clear_at(body, destination) {
            moved.append(body);
            places.append(destination);
            carriers.append(step);
            continue;
        }
        if game != "q1" and rider and clear_at(body, origin) {
            continue;
        }
        if not body.blocks(game) {
            moved.append(body);
            places.append(destination);
            carriers.append(step);
            continue;
        }
        place_steps(collision, steps, False);
        return body;
    }
    for i in range(len(moved)) {
        body = moved[i];
        entity = body.entity;
        if isinstance(entity, Opponent) and entity.stride_time > 0.0 {
            entity.pos = entity.pos.add(places[i].sub(body.origin()));
        } else {
            entity.pos = places[i].add(body.lift);
        }
        if not isinstance(entity, Player) {
            continue;
        }
        if held_step(body, nearby, holds) is not None {
            entity.grounded = True;
        }
        if body.client and game != "q1" and carriers[i].yaw != 0.0 {
            entity.yaw += math.radians(carriers[i].yaw);
        }
        if isinstance(entity, Opponent) {
            entity.route = [];
            entity.route_wait = 0.0;
        }
    }
    return None;
}

impl held_step(body: Pushable, bodies: list[Pushable], holds: list[HullStep | None]) -> HullStep
    | None {
    for i in range(len(bodies)) {
        if bodies[i] is body {
            return holds[i];
        }
    }
    return None;
}

impl clear_item(world: World, item: Pickup, game: str) {
    if game == "q2" {
        explode(world, item.pos, "q2_explosion");
    }
    remove_pickup(world, item);
}

impl GatherPushables.begin with World entry {
    person = self.player;
    if person is not None {
        self.bodies.append(
            Pushable(
                entity=person,
                view=self.collision,
                lift=Vec3(z=self.collision.eye_height),
                client=True,
                margin=reach_margin(self.collision),
            ),
        );
    }
    rosters = [here ->:HasPushRoster:->][?:PushRoster];
    if not rosters {
        fresh = PushRoster();
        here +>:HasPushRoster:+> fresh;
        rosters = [fresh];
    }
    roster = rosters[0];
    monsters = [here ->:HasOpponent:->];
    items = [here ->:HasPickup:->];
    if roster.serial == here.item_serial
        and roster.monsters == len(monsters)
        and roster.items == len(items)
        and roster.game == self.game
    {
        self.bodies.extend(roster.bodies);
        return;
    }
    roster.serial = here.item_serial;
    roster.monsters = len(monsters);
    roster.items = len(items);
    roster.game = self.game;
    roster.bodies = [];
    self.roster = roster;
    visit monsters;
    visit items;
}

impl GatherPushables.monster with Opponent entry {
    rule = here.rule;
    if rule.script
        or rule.decoration
        or rule.movement == "none"
        or (rule.inert and self.game == "q1")
    {
        return;
    }
    key = "monster:" + monster_body_key(here);
    if key not in self.views {
        self.views[key] = monster_collision(self.collision, here);
    }
    self.enlist(
        Pushable(
            entity=here,
            view=self.views[key],
            lift=Vec3(z=here.eye_height),
            client=here.arena,
            margin=reach_margin(self.views[key]),
        ),
    );
}

impl GatherPushables.item with Pickup entry {
    key = "item:" + self.game;
    if key not in self.views {
        self.views[key] = item_view(self.collision, self.game);
    }
    self.enlist(
        Pushable(
            entity=here,
            view=self.views[key],
            lift=item_lift(self.game, here.rule),
            margin=reach_margin(self.views[key]),
        ),
    );
}

impl GatherPushables.enlist(body: Pushable) {
    self.bodies.append(body);
    roster = self.roster;
    if roster is not None {
        roster.bodies.append(body);
    }
}
