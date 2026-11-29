impl Guide.prepare -> Solver {
    solver = self.solver;
    if solver is not None {
        return solver;
    }
    made = Solver(atlas=self.atlas);
    made.prepare();
    self.solver = made;
    self.bridges = set([gate.model for gate in graph_gates(self.atlas) if gate.kind == "bridge"]);
    for place in graph_places(self.atlas) {
        for cx in range(
            int(place.box.mins.x // GUIDE_CELL), int(place.box.maxs.x // GUIDE_CELL) + 1
        ) {
            for cy in range(
                int(place.box.mins.y // GUIDE_CELL), int(place.box.maxs.y // GUIDE_CELL) + 1
            ) {
                self.cells.setdefault((cx, cy), []).append(place);
            }
        }
    }
    return made;
}

impl Guide.place_at(origin: Vec3, deepest: float = 256.0) -> int {
    for drop in [0.0, 8.0, 16.0, 24.0, 40.0, 64.0, 96.0, 128.0, 192.0, 256.0] {
        if drop > deepest {
            break;
        }
        point = origin.sub(Vec3(z=drop));
        for place in self.cells.get((int(point.x // GUIDE_CELL), int(point.y // GUIDE_CELL)), []) {
            box = place.box;
            if box.mins.x <= point.x <= box.maxs.x
                and box.mins.y <= point.y <= box.maxs.y
                and box.mins.z - 2.0 <= point.z <= box.maxs.z + 2.0
            {
                return place.area;
            }
        }
    }
    return 0;
}

impl Guide.held_now(world: World, player: Player) -> int {
    view = self.prepare().view;
    if view is None {
        return 0;
    }
    mask = 0;
    for index in range(len(view.tokens)) {
        token = view.tokens[index];
        held = False;
        if token.startswith("key") {
            held = quantity(player.inventory, token) > 0 or self.carried & (1 << index) != 0;
            if held {
                self.carried |= 1 << index;
            }
        } elif token.startswith("hit:") {
            held = self.carried & (1 << index) != 0;
            if not held and token[4:].isdigit() {
                for part in door_parts(world) {
                    if part.model == int(token[4:])
                        and part.kind == "button"
                        and (part.state not in ["closed", "locked"] or part.position > 0.01)
                    {
                        held = True;
                    }
                }
            } elif not held {
                held = hit_trigger_fired(world, token[4:]);
            }
            if held {
                self.carried |= 1 << index;
            }
        } elif token.startswith("open:") and int(token[5:]) in self.bridges {
            leader = objective_mover(world, int(token[5:]));
            held = leader is not None and leader.position >= 0.99;
        } elif token.startswith("open:") {
            held = not mover_blocked(world, int(token[5:]), player);
        }
        if held {
            mask |= 1 << index;
        }
    }
    return mask;
}

impl Guide.search {
    if self.job is None and self.replan {
        self.replan = False;
        self.job = self.prepare().begin(self.area, self.held, self.plan_from);
    }
    job = self.job;
    if job is None or not job.run(GUIDE_SEARCH * (GUIDE_SEARCH_ASKED if self.asked else 1)) {
        return;
    }
    self.job = None;
    self.lay(job.plan, job.origin);
    if job.plan.area != self.area {
        if job.plan.held == self.held and self.area in self.route {
            self.walk_on(self.plan_from, self.area);
        } else {
            self.replan = True;
        }
    }
}

impl Guide.lay(made: Plan, origin: Vec3) {
    self.trail = [];
    self.route = {};
    if not made.found {
        return;
    }
    points = [origin];
    aimed = False;
    last_to = made.area;
    for step in made.steps() {
        if isinstance(step, DoStep) {
            self.aim(step.point, step.kind, step.what, guide_color(step.kind, step.what));
            points.append(step.point);
            aimed = True;
            break;
        }
        if isinstance(step, MoveStep) {
            points.append(step.start);
            points.append(step.finish);
            last_to = step.to;
            self.route[step.to] = len(points) - 1;
        }
    }
    if not aimed {
        place = self.prepare().by_area.get(last_to, None);
        if place is not None {
            self.aim(place.center, "exit", "", GUIDE_EXIT_COLOR);
            points.append(place.center);
        }
    }
    self.trail = points;
}

impl Guide.walk_on(origin: Vec3, area: int) {
    at = self.route[area];
    self.trail = [origin] + self.trail[at:];
    route: dict[int, int] = {};
    for (place, point) in self.route.items() {
        if point >= at {
            route[place] = point - at + 1;
        }
    }
    self.route = route;
}

impl Guide.aim(point: Vec3, kind: str, what: str, color: int) {
    if kind != self.goal_kind or self.goal is None or point.sub(self.goal).length() > 1.0 {
        print(
            "GUIDE", self.atlas.name, "goal", kind, "at", int(point.x), int(point.y), int(point.z)
        );
    }
    self.goal = point;
    self.goal_kind = kind;
    self.goal_what = what;
    self.color = color;
}

impl Guide.next_text -> str {
    if self.goal is None or not self.trail {
        return "";
    }
    kind = self.goal_kind;
    what = self.goal_what;
    doing = "Reach the way out";
    if what.startswith("key") {
        doing = "Find the " + guide_key_words(what);
    } elif kind == "press" {
        doing = "Press the button";
    } elif kind == "shoot" {
        doing = "Shoot the button";
    } elif kind == "touch" {
        doing = "Step on the plate" if self.atlas.game == "passion" else "Walk into the trigger";
    } elif kind == "kill" {
        doing = "Kill the foe that opens the way";
    } elif kind == "pickup" {
        doing = "Pick up the item";
    }
    length = 0.0;
    for index in range(1, len(self.trail)) {
        length += self.trail[index].sub(self.trail[index - 1]).length();
    }
    return doing + " (" + str(max(1, int(length / 32.0))) + " m)";
}

impl Guide.follow(world: World, player: Player, origin: Vec3, dt: float) {
    self.prepare();
    self.look_wait -= dt;
    newly_asked = self.asked and not self.asked_seen;
    if self.look_wait <= 0.0 or newly_asked {
        self.look_wait = GUIDE_LOOK_EVERY;
        self.asked_seen = self.asked;
        area = self.place_at(origin);
        held = self.held_now(world, player);
        if area > 0 and (area != self.area or held != self.held or newly_asked) {
            along = held == self.held and not newly_asked and area in self.route;
            self.area = area;
            self.held = held;
            self.plan_from = origin;
            if along {
                self.walk_on(origin, area);
            } else {
                self.replan = True;
            }
        }
    }
    self.search();
    if not self.asked or self.replan or self.job is not None {
        return;
    }
    self.asked = False;
    self.asked_seen = False;
    if not self.trail {
        return;
    }
    field = particle_field(world);
    crumbs = guide_crumbs(self.trail, origin);
    for index in range(len(crumbs)) {
        life = 1.0;
        field.add(
            Particle(
                origin=crumbs[index],
                velocity=Vec3(z=10.0),
                born=field.clock + float(index) * 0.035,
                life=life,
                kind=PARTICLE_GLOW,
                color=self.color,
                alpha=2.5,
                fade=-2.5 / life,
            ),
        );
    }
    goal = self.goal;
    if goal is not None {
        for index in range(8) {
            life = 1.0;
            spot = Vec3(
                x=goal.x + field.crand() * 12.0, y=goal.y + field.crand() * 12.0, z=goal.z - 8.0
            );
            field.add(
                Particle(
                    origin=spot,
                    velocity=Vec3(x=field.crand() * 6.0, y=field.crand() * 6.0, z=40.0),
                    born=field.clock + float(index) * GUIDE_WAVE_TIME / 8.0,
                    life=life,
                    kind=PARTICLE_GLOW,
                    color=self.color,
                    alpha=2.5,
                    fade=-2.5 / life,
                ),
            );
        }
    }
}

impl hit_trigger_fired(world: World, where: str) -> bool {
    parts = where.split("_");
    if len(parts) != 3 {
        return False;
    }
    point = Vec3(x=float(parts[0]), y=float(parts[1]), z=float(parts[2]));
    for trigger in [world ->:HasTrigger:->][?:TouchTrigger] {
        if not trigger.volume.bounds {
            continue;
        }
        box = trigger.volume.bounds[0];
        if box.mins.add(box.maxs).scale(0.5).sub(point).length() < 8.0 {
            return trigger.activations > 0;
        }
    }
    return False;
}

impl FollowGuide.begin with World entry {
    self.world = here;
    if self.dt > 0.0 {
        visit [here ->:HasGuide:->];
    }
}

impl FollowGuide.lead with Guide entry {
    world = self.world;
    if world is not None {
        here.follow(world, self.player, self.origin, self.dt);
    }
}

impl guide_level(world: World, atlas: LevelGraph | None) {
    for old in [world ->:HasGuide:->][?:Guide] {
        world del --> old;
    }
    if atlas is None or atlas.arena {
        return;
    }
    world +>:HasGuide:+> Guide(atlas=atlas);
}

impl guide_crumbs(trail: list[Vec3], origin: Vec3) -> list[Vec3] {
    crumbs: list[Vec3] = [];
    walked = 0.0;
    next_at = 48.0;
    last = origin;
    for point in trail[1:] {
        leg = point.sub(last);
        length = leg.length();
        while length > 0.001 and next_at <= walked + length and next_at <= GUIDE_REACH {
            spot = last.add(leg.scale((next_at - walked) / length));
            crumbs.append(Vec3(x=spot.x, y=spot.y, z=spot.z - 12.0));
            next_at += GUIDE_SPACING;
        }
        walked += length;
        last = point;
        if walked > GUIDE_REACH {
            break;
        }
    }
    return crumbs;
}

impl guide_key_words(what: str) -> str {
    words = what[4:] if what.startswith("key_") else what;
    if words.endswith("_key") {
        words = words[:-4];
    }
    words = words.replace("_", " ");
    return words + " key" if words in GUIDE_KEY_COLORS else words;
}

impl guide_color(kind: str, what: str) -> int {
    if what.startswith("key") {
        for (name, color) in GUIDE_KEY_COLORS.items() {
            if name in what {
                return color;
            }
        }
        return GUIDE_KEY_COLORS["gold"];
    }
    if kind == "kill" {
        return GUIDE_KILL_COLOR;
    }
    return GUIDE_DO_COLOR;
}
