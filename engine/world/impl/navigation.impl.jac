impl waypoint_reached(point: Vec3, origin: Vec3, loose: bool) -> bool {
    gap = point.sub(origin);
    if not loose {
        return gap.length() < 8.0;
    }
    return math.sqrt(gap.x * gap.x + gap.y * gap.y) < 12.0 and abs(gap.z) < 28.0;
}

impl CollectRoute.collect with RoutePoint entry {
    self.points.append(here.pos);
    self.launches.append(here.launch);
    visit [->:RouteParent:->];
}

impl walk_edge(
    collision: CollisionMap, start: Vec3, finish: Vec3, match_height: bool = True
) -> Vec3 | None {
    delta = finish.sub(start);
    distance = math.sqrt(delta.x * delta.x + delta.y * delta.y);
    count = max(1, int(math.ceil(distance / 12.0)));
    if count > 64 {
        return None;
    }
    pos = start;
    for i in range(count) {
        wanted = start.add(delta.scale(float(i + 1) / float(count)));
        move = Vec3(x=wanted.x - pos.x, y=wanted.y - pos.y);
        result = step_slide(collision, pos, move, 1.0, True);
        if abs(result.pos.x - wanted.x) > 0.1 or abs(result.pos.y - wanted.y) > 0.1 {
            return None;
        }
        support = collision.trace(result.pos, result.pos.sub(Vec3(z=18.0)));
        if support.start_solid or support.fraction == 1.0 or support.normal.z < 0.7 {
            return None;
        }
        pos = support.end;
    }
    if match_height and abs(pos.z - finish.z) > 18.0 {
        return None;
    }
    return pos;
}

impl WalkProbe.advance(collision: CollisionMap) {
    if self.done {
        return;
    }
    if self.count == 0 {
        delta = self.finish.sub(self.start);
        self.count = max(
            1, int(math.ceil(math.sqrt(delta.x * delta.x + delta.y * delta.y) / 12.0))
        );
        self.pos = self.start;
        if self.count > 64 {
            self.done = True;
            return;
        }
    }
    wanted = self.start.lerp(self.finish, float(self.index + 1) / float(self.count));
    move = Vec3(x=wanted.x - self.pos.x, y=wanted.y - self.pos.y);
    result = step_slide(collision, self.pos, move, 1.0, True);
    self.index += 1;
    if abs(result.pos.x - wanted.x) > 0.1 or abs(result.pos.y - wanted.y) > 0.1 {
        self.done = True;
        return;
    }
    support = collision.trace(result.pos, result.pos.sub(Vec3(z=18.0)));
    if support.start_solid or support.fraction == 1.0 or support.normal.z < 0.7 {
        self.done = True;
        return;
    }
    self.pos = support.end;
    if self.index == self.count {
        self.done = True;
        if not self.match_height or abs(self.pos.z - self.finish.z) <= 18.0 {
            self.reached = self.pos;
        }
    }
}

impl NavigationGraph.key(pos: Vec3) -> str {
    return str(pos.x) + ":" + str(pos.y) + ":" + str(pos.z);
}

impl NavigationGraph.probe_key(probe: WalkProbe, collision: CollisionMap) -> str {
    return self.key(probe.start)
        + ">"
        + self.key(probe.finish)
        + ":"
        + str(probe.match_height)
        + ":"
        + str(collision.top_drop)
        + ":"
        + collision.body_key();
}

impl NavigationGraph.remember(probe: WalkProbe, collision: CollisionMap) {
    if self.source is None {
        self.refresh(collision);
    }
    for i in self.dynamic_hulls {
        if len(collision.bounds) != len(collision.hulls) {
            return;
        }
        bounds = collision.bounds[i];
        a = probe.start;
        b = probe.finish;
        if max(a.x, b.x) + 32.0 >= bounds.mins.x
            and min(a.x, b.x) - 32.0 <= bounds.maxs.x
            and max(a.y, b.y) + 32.0 >= bounds.mins.y
            and min(a.y, b.y) - 32.0 <= bounds.maxs.y
            and max(a.z, b.z) + 1200.0 >= bounds.mins.z
            and min(a.z, b.z) - 1200.0 <= bounds.maxs.z
        {
            return;
        }
    }
    if len(self.connections) >= 16384 {
        return;
    }
    self.connections[self.probe_key(probe, collision)] = NavigationConnection(
        start=probe.start, finish=probe.finish, reached=probe.reached
    );
    if probe.reached is not None {
        source_key = self.key(probe.start);
        target_key = self.key(probe.reached);
        if source_key not in self.points {
            self.points[source_key] = NavigationPoint(pos=probe.start);
        }
        if target_key not in self.points {
            self.points[target_key] = NavigationPoint(pos=probe.reached);
        }
        self.points[source_key] +>:NavigationLink:+> self.points[target_key];
    }
}

impl NavigationGraph.refresh(collision: CollisionMap) {
    if self.source is collision
        and self.hull_count == len(collision.hulls)
        and self.revision == collision.revision.serial
    {
        return;
    }
    changed: list[int] = [];
    if self.source is not collision or self.hull_count != len(collision.hulls) {
        self.dynamic_hulls = [i for i in range(len(collision.models)) if collision.models[i] > 0];
        self.connections = {};
        self.points = {};
    } else {
        for (index, serial) in collision.revision.changes.items() {
            if serial > self.revision
                and (index >= len(collision.models) or collision.models[index] <= 0)
            {
                changed.append(index);
            }
        }
        if changed {
            self.points = {};
            retained: dict[str, NavigationConnection] = {};
            for (key, connection) in self.connections.items() {
                valid = True;
                for i in changed {
                    if len(collision.bounds) != len(collision.hulls) {
                        valid = False;
                        break;
                    }
                    bounds = collision.bounds[i];
                    a = connection.start;
                    b = connection.finish;
                    if max(a.x, b.x) + 32.0 >= bounds.mins.x
                        and min(a.x, b.x) - 32.0 <= bounds.maxs.x
                        and max(a.y, b.y) + 32.0 >= bounds.mins.y
                        and min(a.y, b.y) - 32.0 <= bounds.maxs.y
                        and max(a.z, b.z) + 1200.0 >= bounds.mins.z
                        and min(a.z, b.z) - 1200.0 <= bounds.maxs.z
                    {
                        valid = False;
                        break;
                    }
                }
                if valid {
                    retained[key] = connection;
                }
            }
            self.connections = retained;
        }
    }
    self.hull_count = len(collision.hulls);
    self.source = collision;
    self.revision = collision.revision.serial;
}

impl JumpProbe.advance(collision: CollisionMap) {
    if self.done {
        return;
    }
    if not self.initialized {
        self.initialized = True;
        self.pos = self.start;
        support = collision.trace(self.finish.add(Vec3(z=48.0)), self.finish.sub(Vec3(z=128.0)));
        if support.start_solid or support.fraction == 1.0 or support.normal.z < 0.7 {
            self.done = True;
            return;
        }
        self.finish = support.end;
        delta = self.finish.sub(self.start);
        discriminant = 270.0 * 270.0 - 1600.0 * delta.z;
        if discriminant <= 0.0 {
            self.done = True;
            return;
        }
        duration = (270.0 + math.sqrt(discriminant)) / 800.0;
        horizontal = Vec3(x=delta.x, y=delta.y).scale(1.0 / duration);
        if horizontal.length() > 320.0 {
            self.done = True;
            return;
        }
        self.launch = horizontal.add(Vec3(z=270.0));
        self.velocity = self.launch.add(Vec3());
    }
    dt = 1.0 / 120.0;
    self.velocity.z -= 800.0 * dt;
    next_pos = self.pos.add(self.velocity.scale(dt));
    hit = collision.trace(self.pos, next_pos);
    self.steps += 1;
    if hit.start_solid {
        self.done = True;
        return;
    }
    if hit.fraction < 1.0 {
        self.done = True;
        delta = hit.end.sub(self.finish);
        if self.velocity.z < 0.0
            and hit.normal.z >= 0.7
            and math.sqrt(delta.x * delta.x + delta.y * delta.y) < 16.0
            and abs(delta.z) < 18.0
        {
            self.reached = hit.end;
        }
        return;
    }
    self.pos = next_pos;
    if self.steps >= 180 {
        self.done = True;
    }
}

impl RouteSearch.complete(point: RoutePoint) {
    path = point spawn CollectRoute();
    for i in range(len(path.points) - 2, -1, -1) {
        self.result.append(path.points[i]);
        self.launches.append(path.launches[i]);
    }
    self.result.append(self.finish);
    self.launches.append(Vec3());
    self.done = True;
}

impl RouteSearch.advance {
    if self.done or self.cancelled {
        return;
    }
    if not self.initialized {
        self.initialized = True;
        origin = RoutePoint(pos=self.start, estimate=self.finish.sub(self.start).length());
        self.points.append(origin);
        self.cells[str(int(round(self.start.x / 48.0)))
            + ":"
            + str(int(round(self.start.y / 48.0)))
            + ":"
            + str(int(math.floor(self.start.z / 18.0)))] = origin;
        self.current = origin;
        self.probe = WalkProbe(start=self.start, finish=self.finish);
        self.direction = -2;
    }
    if self.jump_probe is not None {
        self.jump_probe.advance(self.collision);
        if not self.jump_probe.done {
            return;
        }
        if self.probe is not None {
            self.probe.reached = self.jump_probe.reached;
            self.probe.done = True;
            if self.jump_probe.reached is not None {
                self.pending_launch = self.jump_probe.launch;
            }
        }
        self.jump_probe = None;
    }
    if self.probe is not None {
        key = self.network.probe_key(self.probe, self.collision);
        if self.probe.done {} elif self.probe.index == 0 and key in self.network.connections {
            self.probe.reached = self.network.connections[key].reached;
            self.probe.done = True;
            self.network.hits += 1;
        } else {
            self.probe.advance(self.collision);
            if self.probe.done {
                self.network.remember(self.probe, self.collision);
            }
        }
        if not self.probe.done {
            return;
        }
        reached = self.probe.reached;
        if reached is None
            and self.allow_jumps
            and self.direction >= 0
            and self.pending_launch.z == 0.0
        {
            self.jump_probe = JumpProbe(
                start=self.probe.start,
                finish=self.probe.start.add(self.probe.finish.sub(self.probe.start).scale(2.0)),
            );
            self.pending_launch = Vec3(z=-1.0);
            return;
        }
        self.probe = None;
        if self.direction < 0 {
            if reached is not None and self.current is not None {
                self.complete(self.current);
                return;
            }
            if self.direction == -2 {
                self.current = None;
            }
        } elif reached is not None and self.current is not None {
            x = int(round(reached.x / 48.0));
            y = int(round(reached.y / 48.0));
            key = str(x) + ":" + str(y) + ":" + str(int(math.floor(reached.z / 18.0)));
            cost = self.current.cost + reached.sub(self.current.pos).length();
            point: RoutePoint | None = None;
            if key in self.cells {
                existing = self.cells[key];
                if cost < existing.cost - 0.001 {
                    for parent in [existing ->:RouteParent:->] {
                        existing del --> parent;
                    }
                    existing.cost = cost;
                    existing.closed = False;
                    point = existing;
                }
            } else {
                point = RoutePoint(pos=reached, cost=cost);
                self.cells[key] = point;
                self.points.append(point);
            }
            if point is not None {
                point.estimate = cost + self.finish.sub(reached).length();
                if self.pending_launch.z > 0.0 {
                    takeoff = RoutePoint(pos=self.current.pos, launch=self.pending_launch);
                    takeoff +>:RouteParent:+> self.current;
                    point +>:RouteParent:+> takeoff;
                } else {
                    point +>:RouteParent:+> self.current;
                }
            }
        }
        self.pending_launch = Vec3();
        self.direction += 1;
    }
    if self.direction >= 8 {
        self.current = None;
    }
    if self.current is None {
        if self.expanded >= max(0, min(self.budget, 256)) {
            self.done = True;
            return;
        }
        best: RoutePoint | None = None;
        for point in self.points {
            if not point.closed and (best is None or point.estimate < best.estimate) {
                best = point;
            }
        }
        if best is None {
            self.done = True;
            return;
        }
        best.closed = True;
        self.current = best;
        self.expanded += 1;
        self.direction = 0;
        if self.finish.sub(best.pos).length() <= 72.0 {
            self.direction = -1;
            self.probe = WalkProbe(start=best.pos, finish=self.finish);
            return;
        }
    }
    if self.current is not None {
        dxs = [-1, -1, -1, 0, 0, 1, 1, 1];
        dys = [-1, 0, 1, -1, 1, -1, 0, 1];
        target = Vec3(
            x=(round(self.current.pos.x / 48.0) + float(dxs[self.direction])) * 48.0,
            y=(round(self.current.pos.y / 48.0) + float(dys[self.direction])) * 48.0,
            z=self.current.pos.z,
        );
        self.probe = WalkProbe(start=self.current.pos, finish=target, match_height=False);
    }
}

impl RouteQueue.advance(budget: int = 12) {
    self.last_work = 0;
    self.jobs = [job for job in self.jobs if not job.done and not job.cancelled];
    for i in range(max(0, budget)) {
        if not self.jobs {
            break;
        }
        self.cursor %= len(self.jobs);
        job = self.jobs[self.cursor];
        job.advance();
        self.last_work += 1;
        if job.done or job.cancelled {
            self.jobs.pop(self.cursor);
        } else {
            self.cursor += 1;
        }
    }
}

impl ground_route(
    collision: CollisionMap, start: Vec3, finish: Vec3, budget: int = 96
) -> list[Vec3] {
    search = RouteSearch(start=start, finish=finish, collision=collision, budget=budget);
    while not search.done {
        search.advance();
    }
    return search.result;
}
