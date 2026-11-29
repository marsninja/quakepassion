impl NavGrid.allowed(point: Vec3) -> bool {
    if not self.region {
        return True;
    }
    for box in self.region {
        if box.mins.x <= point.x
            and point.x <= box.maxs.x
            and box.mins.y <= point.y
            and point.y <= box.maxs.y
            and box.mins.z <= point.z
            and point.z <= box.maxs.z
        {
            return True;
        }
    }
    return False;
}

impl NavGrid.column_at(x: float) -> int {
    return int(math.floor(x / self.rules.cell));
}

impl NavGrid.middle(column: int, row: int) -> Vec3 {
    return Vec3(x=(float(column) + 0.5) * self.rules.cell, y=(float(row) + 0.5) * self.rules.cell);
}

impl NavGrid.sweep(start: Vec3, finish: Vec3) -> Trace {
    self.traces += 1;
    return self.collision.trace(start, finish);
}

impl NavGrid.find(column: int, row: int, z: float) -> int {
    for index in self.columns.get((column, row), []) {
        if abs(self.spots[index].origin.z - z) < 8.0 {
            return index;
        }
    }
    return -1;
}

impl NavGrid.add(column: int, row: int, z: float) -> NavSpot {
    middle = self.middle(column, row);
    spot = NavSpot(
        index=len(self.spots),
        column=column,
        row=row,
        origin=Vec3(x=middle.x, y=middle.y, z=z),
        pose=self.pose,
    );
    spot.liquid = self.level.liquid_at(spot.origin.add(Vec3(z=4.0)));
    spot.submerged = spot.liquid > 0 and self.level.liquid_at(spot.origin.add(Vec3(z=22.0))) > 0;
    floor = self.sweep(spot.origin.add(Vec3(z=1.0)), spot.origin.sub(Vec3(z=4.0)));
    spot.grounded = floor.fraction < 1.0 or floor.start_solid;
    if self.mover_models and floor.model in self.mover_models {
        spot.mover = floor.model;
    }
    self.spots.append(spot);
    key = (column, row);
    if key not in self.columns {
        self.columns[key] = [];
    }
    self.columns[key].append(spot.index);
    return spot;
}

impl NavGrid.ground(x: float, y: float, top: float, depth: float) -> float | None {
    down = self.sweep(Vec3(x=x, y=y, z=top), Vec3(x=x, y=y, z=top - depth));
    if down.start_solid or down.fraction >= 1.0 or down.normal.z < 0.7 {
        return None;
    }
    return down.end.z;
}

impl NavGrid.moves(spot: NavSpot, across: int, along: int) -> list[tuple[float, int]] {
    rules = self.rules;
    a = spot.origin;
    beside = self.middle(spot.column + across, spot.row + along);
    level = Vec3(x=beside.x, y=beside.y, z=a.z);
    flat = self.sweep(a, level);
    if spot.liquid == 1
        and not flat.start_solid
        and flat.fraction >= 1.0
        and self.level.liquid_at(level.add(Vec3(z=4.0))) == 1
    {
        if self.sweep(level, level).start_solid {
            return [];
        }
        return [(a.z, TRAVEL_SWIM)];
    }
    if not flat.start_solid and flat.fraction >= 1.0 {
        landing = self.ground(beside.x, beside.y, a.z, rules.drop + rules.step);
        if landing is not None {
            if a.z - landing <= rules.step {
                return [(landing, TRAVEL_WALK)];
            }
            return [(landing, TRAVEL_WALKOFFLEDGE)];
        }
    }
    reach = a.z + rules.barrier;
    lifts = [rules.step, rules.barrier];
    if spot.liquid == 1 {
        reach = max(
            reach,
            self.surface_over(a)
                + 24.0
                + rules.water_jump * rules.water_jump / (2.0 * rules.gravity)
                - 4.0,
        );
        if reach > a.z + rules.barrier {
            lifts.append(reach - a.z);
        }
    }
    for lift in lifts {
        up = self.sweep(a, a.add(Vec3(z=lift)));
        if up.start_solid {
            return [];
        }
        top = up.end;
        over = self.sweep(top, Vec3(x=beside.x, y=beside.y, z=top.z));
        if over.start_solid or over.fraction < 1.0 {
            continue;
        }
        landing = self.ground(beside.x, beside.y, top.z, top.z - a.z + rules.drop);
        if landing is None {
            return [];
        }
        rise = landing - a.z;
        if rise <= rules.step and rise >= -rules.step {
            return [(landing, TRAVEL_WALK)];
        }
        if rise > rules.step {
            if landing > reach {
                return [];
            }
            return [(landing, TRAVEL_WATERJUMP if spot.liquid == 1 else TRAVEL_BARRIERJUMP)];
        }
        return [(landing, TRAVEL_WALKOFFLEDGE)];
    }
    return [];
}

impl NavGrid.surface_over(point: Vec3) -> float {
    z = point.z;
    while z < point.z + 128.0 and self.level.liquid_at(Vec3(x=point.x, y=point.y, z=z + 4.0)) == 1 {
        z += 4.0;
    }
    return z;
}

impl NavGrid.swims(spot: NavSpot) -> list[float] {
    found: list[float] = [];
    if spot.liquid != 1 {
        return found;
    }
    a = spot.origin;
    for rise in [32.0, -32.0] {
        to = a.add(Vec3(z=rise));
        move = self.sweep(a, to);
        if move.start_solid or move.fraction < 1.0 {
            continue;
        }
        if self.level.liquid_at(to.add(Vec3(z=4.0))) == 1 {
            found.append(to.z);
        } elif rise > 0.0 {
            top = a.z;
            while top + 4.0 < to.z and self.level.liquid_at(Vec3(x=a.x, y=a.y, z=top + 8.0)) == 1 {
                top += 4.0;
            }
            if top > a.z + 3.0 {
                found.append(top);
            }
        }
    }
    return found;
}

impl NavGrid.jump(spot: NavSpot, across: int, along: int, cells: int) -> float | None {
    rules = self.rules;
    a = spot.origin;
    beside = self.middle(spot.column + across * cells, spot.row + along * cells);
    gap = Vec3(x=beside.x - a.x, y=beside.y - a.y);
    span = gap.length();
    apex = rules.jump_speed * rules.jump_speed / (2.0 * rules.gravity);
    high = Vec3(x=beside.x, y=beside.y, z=a.z + apex - 4.0);
    top = high.z if not self.sweep(high, high).start_solid else a.z + 8.0;
    landing = self.ground(beside.x, beside.y, top, top - a.z + 4.0 + rules.drop * 0.5);
    if landing is None or landing > a.z + apex - 8.0 {
        return None;
    }
    rise = landing - a.z;
    b = rules.jump_speed;
    disc = b * b - 2.0 * rules.gravity * rise;
    if disc < 0.0 {
        return None;
    }
    flight = (b + math.sqrt(disc)) / rules.gravity;
    if flight * rules.speed * 0.85 < span {
        return None;
    }
    for pace in [1.0, 0.85, 0.7, 0.55] {
        run = span / (rules.speed * pace);
        if pace < 1.0 and run > flight {
            break;
        }
        if self.arc_clear(a, gap, run, landing) {
            return landing;
        }
    }
    return None;
}

impl NavGrid.jump_span(takeoff: float, landing: float) -> float {
    rules = self.rules;
    b = rules.jump_speed;
    disc = b * b - 2.0 * rules.gravity * (landing - takeoff);
    if disc < 0.0 {
        return 0.0;
    }
    return (b + math.sqrt(disc)) / rules.gravity * rules.speed * 0.85;
}

impl NavGrid.arc_clear(a: Vec3, gap: Vec3, run: float, landing: float) -> bool {
    rules = self.rules;
    b = rules.jump_speed;
    last = a;
    for k in range(1, 7) {
        t = run * float(k) / 6.0;
        point = Vec3(
            x=a.x + gap.x * float(k) / 6.0,
            y=a.y + gap.y * float(k) / 6.0,
            z=a.z + b * t - 0.5 * rules.gravity * t * t,
        );
        if point.z < landing {
            point.z = landing;
        }
        leg = self.sweep(last, point);
        if leg.start_solid or leg.fraction < 1.0 {
            return False;
        }
        last = point;
    }
    return True;
}

impl StitchSpots.stitch with NavSpot entry {
    grid = self.grid;
    have = [step.target for step in [edge here ->:NavStep:->]];
    for (across, along) in [(1, 0), (-1, 0), (0, 1), (0, -1)] {
        for (z, kind) in grid.moves(here, across, along) {
            index = grid.find(here.column + across, here.row + along, z);
            if index < 0 or index in have {
                continue;
            }
            spot = grid.spots[index];
            here +>:NavStep(kind=kind, target=spot.index):+> spot;
            have.append(index);
            self.joined += 1;
        }
    }
}

impl FloodFloors.expand with NavSpot entry {
    if here.expanded {
        return;
    }
    here.expanded = True;
    grid = self.grid;
    fresh: list[NavSpot] = [];
    bit = 1;
    for (across, along) in [(1, 0), (-1, 0), (0, 1), (0, -1)] {
        found = grid.moves(here, across, along);
        if not found {
            here.ledge = True;
        }
        for (z, kind) in found {
            if kind == TRAVEL_WALKOFFLEDGE {
                here.ledge = True;
            } elif kind == TRAVEL_WALK {
                here.walks |= bit;
            }
            column = here.column + across;
            row = here.row + along;
            index = grid.find(column, row, z);
            if index < 0 and not grid.allowed(grid.middle(column, row).add(Vec3(z=z))) {
                continue;
            }
            spot = grid.spots[index] if index >= 0 else grid.add(column, row, z);
            if index < 0 {
                fresh.append(spot);
                self.added += 1;
            }
            if grid.pose == 0 and here.pose == 1 and spot.pose == 1 {
                continue;
            }
            here +>:NavStep(kind=kind, target=spot.index):+> spot;
        }
        bit *= 2;
    }
    for z in grid.swims(here) {
        index = grid.find(here.column, here.row, z);
        if index < 0 and not grid.allowed(here.origin.add(Vec3(z=z - here.origin.z))) {
            continue;
        }
        spot = grid.spots[index] if index >= 0 else grid.add(here.column, here.row, z);
        if index < 0 {
            fresh.append(spot);
            self.added += 1;
        }
        if grid.pose == 0 and here.pose == 1 and spot.pose == 1 {
            continue;
        }
        here +>:NavStep(kind=TRAVEL_SWIM, target=spot.index):+> spot;
    }
    visit fresh;
}

impl FindJumps.leap with NavSpot entry {
    if not here.ledge or here.liquid != 0 {
        return;
    }
    grid = self.grid;
    reached = [step.target for step in [edge here ->:NavStep:->]];
    bit = 1;
    for (across, along) in [(1, 0), (-1, 0), (0, 1), (0, -1)] {
        walked = here.walks & bit != 0;
        bit *= 2;
        if walked {
            continue;
        }
        pit: float | None = None;
        farthest = grid.rules.reach;
        cells = 2;
        while cells < farthest {
            cells += 1;
            landing = grid.jump(here, across, along, cells);
            if landing is None {
                continue;
            }
            if pit is not None and landing <= pit + grid.rules.step {
                continue;
            }
            column = here.column + across * cells;
            row = here.row + along * cells;
            index = grid.find(column, row, landing);
            if index < 0 or index not in reached {
                spot = grid.spots[index] if index >= 0 else grid.add(column, row, landing);
                if index < 0 {
                    self.fresh.append(spot);
                }
                here +>:NavStep(kind=TRAVEL_JUMP, target=spot.index):+> spot;
                reached.append(spot.index);
                self.found += 1;
            }
            if landing >= here.origin.z - grid.rules.step {
                break;
            }
            if pit is None {
                farthest = max(
                    farthest,
                    min(
                        2 * grid.rules.reach,
                        int(grid.jump_span(here.origin.z, landing) / grid.rules.cell),
                    ),
                );
            }
            pit = landing;
        }
    }
}

impl NavBuild.summary -> str {
    return "spots="
        + str(self.spots)
        + " resting="
        + str(self.resting)
        + " steps="
        + str(self.steps)
        + " jumps="
        + str(self.jumps)
        + " teleports="
        + str(self.teleports)
        + " lifts="
        + str(self.lifts)
        + " areas="
        + str(len(self.aas.areas) - 1)
        + " reaches="
        + str(len(self.aas.reaches) - 1)
        + " traces="
        + str(self.traces)
        + " seeds="
        + str(self.seeds);
}

impl nav_secret_doors(world: World) -> list[tuple[Train, Vec3]] {
    found: list[tuple[Train, Vec3]] = [];
    for train in [world ->:HasTrain:->][?:Train] {
        if train.kind == "secret" {
            found.append((train, secret_open_motion(train)));
        }
    }
    return found;
}

impl nav_mover_reach(world: World, level: Level) -> list[AABB] {
    boxes: list[AABB] = [];
    for door in door_parts(world) {
        if door.kind == "button" or not door.origins {
            continue;
        }
        record = level.bsp.models[door.model];
        for shift in [nav_open_shift(door), nav_shut_shift(door)] {
            boxes.append(
                AABB(
                    mins=record.mins.add(door.origins[0]).add(shift).sub(NAV_MOVER_REACH_BELOW),
                    maxs=record.maxs.add(door.origins[0]).add(shift).add(NAV_MOVER_REACH_ABOVE),
                ),
            );
        }
    }
    return boxes;
}

impl nav_in_any(boxes: list[AABB], point: Vec3) -> bool {
    for box in boxes {
        if box.mins.x <= point.x
            and point.x <= box.maxs.x
            and box.mins.y <= point.y
            and point.y <= box.maxs.y
            and box.mins.z <= point.z
            and point.z <= box.maxs.z
        {
            return True;
        }
    }
    return False;
}

impl nav_open_shift(door: Door) -> Vec3 {
    return door.rest if door_starts_open(door) else door.rest.add(door.travel);
}

impl nav_shut_shift(door: Door) -> Vec3 {
    return door.rest.add(door.travel) if door_starts_open(door) else door.rest;
}

impl nav_posed_collision(world: World, collision: CollisionMap) -> CollisionMap {
    posed = collision.for_body(collision.eye_height);
    posed.offsets = [offset.add(Vec3()) for offset in collision.offsets];
    posed.disabled = set(collision.disabled);
    for door in door_parts(world) {
        if door.kind == "button" {
            continue;
        }
        turning = door.rotation.length() > 0.0 or door.rest_angles.length() > 0.0;
        for k in range(len(door.hulls)) {
            hull = door.hulls[k];
            if turning {
                posed.disabled.add(hull);
            } elif k < len(door.origins) {
                posed.offsets[hull] = door.origins[k].add(nav_open_shift(door));
            }
        }
    }
    for (train, opened) in nav_secret_doors(world) {
        for k in range(len(train.hulls)) {
            if k < len(train.origins) {
                posed.offsets[train.hulls[k]] = train.origins[k].add(opened);
            }
        }
    }
    return posed;
}

impl nav_shut_collision(world: World, collision: CollisionMap) -> CollisionMap {
    shut = collision.for_body(collision.eye_height);
    shut.offsets = [offset.add(Vec3()) for offset in collision.offsets];
    shut.disabled = set(collision.disabled);
    for door in door_parts(world) {
        if not door_starts_open(door) {
            continue;
        }
        for k in range(min(len(door.hulls), len(door.origins))) {
            shut.offsets[door.hulls[k]] = door.origins[k].add(nav_shut_shift(door));
        }
    }
    return shut;
}

impl nav_seed_height(grid: NavGrid, point: Vec3, depth: float = 256.0) -> float | None {
    for lift in [24.0, 8.0, 40.0, 0.0, 56.0] {
        top = point.add(Vec3(z=lift));
        if grid.sweep(top, top).start_solid {
            continue;
        }
        return grid.ground(point.x, point.y, top.z, lift + depth);
    }
    return None;
}

impl nav_seed(grid: NavGrid, point: Vec3, depth: float = 256.0) -> NavSpot | None {
    column = grid.column_at(point.x);
    row = grid.column_at(point.y);
    middle = grid.middle(column, row);
    z = nav_seed_height(grid, Vec3(x=middle.x, y=middle.y, z=point.z), depth);
    if z is None {
        return None;
    }
    index = grid.find(column, row, z);
    if index >= 0 {
        return grid.spots[index];
    }
    return grid.add(column, row, z);
}

impl nav_seed_points(world: World, level: Level) -> list[Vec3] {
    points: list[Vec3] = [];
    for entity in level.bsp.entities {
        name = entity.fields.get("classname", "");
        if name.startswith("info_player")
            or name in ["info_teleport_destination", "misc_teleporter_dest"]
        {
            parts = entity.fields.get("origin", "").split();
            if len(parts) == 3 {
                points.append(Vec3(x=float(parts[0]), y=float(parts[1]), z=float(parts[2])));
            }
        }
    }
    for traversal in [world ->:HasTraversal:->][?:Traversal] {
        for place in [traversal ->:ArrivesAt:->][?:Destination] {
            points.append(place.origin);
        }
    }
    for item in [world ->:HasPickup:->][?:Pickup] {
        points.append(item.pos);
    }
    for body in [world ->:HasOpponent:->][?:Opponent] {
        points.append(body.pos.sub(Vec3(z=body.eye_height)));
    }
    return points;
}

impl nav_nearest_spot(grid: NavGrid, point: Vec3, within: float) -> NavSpot | None {
    best: NavSpot | None = None;
    nearest = within;
    for spot in grid.spots {
        gap = spot.origin.sub(point).length();
        if gap < nearest {
            nearest = gap;
            best = spot;
        }
    }
    return best;
}

impl nav_teleports(world: World, grid: NavGrid) -> int {
    count = 0;
    for traversal in [world ->:HasTraversal:->][?:Traversal] {
        if traversal.kind != "teleport" or not traversal.volume.bounds {
            continue;
        }
        places = [traversal ->:ArrivesAt:->][?:Destination];
        if not places {
            continue;
        }
        exit_spot = nav_seed(grid, places[0].origin, grid.rules.drop);
        if exit_spot is None {
            exit_spot = nav_nearest_spot(grid, places[0].origin, 64.0);
        }
        if exit_spot is None {
            continue;
        }
        for spot in grid.spots {
            if spot.index == exit_spot.index {
                continue;
            }
            if touches_volume(traversal.volume, spot.origin) {
                spot +>:NavStep(kind=TRAVEL_TELEPORT, target=exit_spot.index):+> exit_spot;
                count += 1;
                continue;
            }
            for step in [edge spot ->:NavStep:->] {
                if step.kind != TRAVEL_WALKOFFLEDGE and step.kind != TRAVEL_JUMP {
                    continue;
                }
                landing = grid.spots[step.target].origin;
                over = Vec3(x=landing.x, y=landing.y, z=spot.origin.z);
                if sweeps_volume(traversal.volume, spot.origin, over)
                    or sweeps_volume(traversal.volume, over, landing)
                {
                    spot +>:NavStep(kind=TRAVEL_TELEPORT, target=exit_spot.index):+> exit_spot;
                    count += 1;
                    break;
                }
            }
        }
    }
    return count;
}

impl nav_ladders(grid: NavGrid) -> tuple[list[AABB], list[NavSpot]] {
    collision = grid.collision;
    ladders: list[AABB] = [];
    tops: list[NavSpot] = [];
    for index in range(min(len(collision.hulls), len(collision.bounds))) {
        if not collision.hulls[index].climbable {
            continue;
        }
        box = collision.bounds[index];
        if box.maxs.z - box.mins.z < grid.rules.step * 4.0 {
            continue;
        }
        ladders.append(box);
        middle = box.mins.add(box.maxs).scale(0.5);
        half = box.maxs.sub(box.mins).scale(0.5);
        for way in [Vec3(x=1.0), Vec3(x=-1.0), Vec3(y=1.0), Vec3(y=-1.0)] {
            beyond = Vec3(
                x=middle.x + way.x * (half.x + 20.0),
                y=middle.y + way.y * (half.y + 20.0),
                z=box.maxs.z + 16.0,
            );
            spot = nav_seed(grid, beyond);
            if spot is not None
                and spot.origin.z >= box.maxs.z - 72.0
                and spot.origin.z <= box.maxs.z + 24.0
                and spot not in tops
            {
                tops.append(spot);
            }
        }
    }
    return (ladders, tops);
}

impl nav_ladder_steps(grid: NavGrid, ladders: list[AABB]) -> int {
    count = 0;
    for box in ladders {
        lows: list[NavSpot] = [];
        highs: list[NavSpot] = [];
        for spot in grid.spots {
            o = spot.origin;
            if o.z < box.mins.z - 8.0 or o.z > box.maxs.z + 24.0 {
                continue;
            }
            if box.mins.x - 2.0 <= o.x <= box.maxs.x + 2.0
                and box.mins.y - 2.0 <= o.y <= box.maxs.y + 2.0
            {
                lows.append(spot);
            }
            if box.mins.x - 40.0 <= o.x <= box.maxs.x + 40.0
                and box.mins.y - 40.0 <= o.y <= box.maxs.y + 40.0
            {
                highs.append(spot);
            }
        }
        for low in lows {
            for high in highs {
                if high.origin.z - low.origin.z < grid.rules.step * 2.0 {
                    continue;
                }
                low +>:NavStep(kind=TRAVEL_LADDER, target=high.index):+> high;
                high +>:NavStep(kind=TRAVEL_LADDER, target=low.index):+> low;
                count += 1;
            }
        }
    }
    return count;
}

impl nav_push_landings(world: World, grid: NavGrid) -> list[tuple[Traversal, Vec3]] {
    found: list[tuple[Traversal, Vec3]] = [];
    for traversal in [world ->:HasTraversal:->][?:Traversal] {
        if traversal.kind != "push"
            or traversal.velocity.length() < 1.0
            or not traversal.volume.bounds
        {
            continue;
        }
        box = traversal.volume.bounds[0];
        middle_x = (box.mins.x + box.maxs.x) * 0.5;
        middle_y = (box.mins.y + box.maxs.y) * 0.5;
        bottom = box.mins.z + 32.0;
        top = max(bottom, box.maxs.z - 24.0);
        at = Vec3(x=middle_x, y=middle_y, z=bottom + 25.0);
        drop = grid.sweep(
            Vec3(x=middle_x, y=middle_y, z=top), Vec3(x=middle_x, y=middle_y, z=bottom - 64.0)
        );
        if not drop.start_solid and drop.fraction < 1.0 {
            at = drop.end.add(Vec3(z=1.0));
        }
        moving = traversal.velocity;
        step = 0.05;
        landed: Vec3 | None = None;
        for count in range(80) {
            nxt = at.add(moving.scale(step)).add(Vec3(z=-0.5 * grid.rules.gravity * step * step));
            moving = moving.add(Vec3(z=-grid.rules.gravity * step));
            swept = grid.sweep(at, nxt);
            if swept.start_solid {
                break;
            }
            if swept.fraction < 1.0 {
                if swept.normal.z >= 0.7 and moving.z < 0.0 {
                    landed = swept.end;
                    break;
                }
                moving = moving.sub(swept.normal.scale(moving.dot(swept.normal)));
                at = swept.end;
                continue;
            }
            at = nxt;
        }
        if landed is not None {
            found.append((traversal, landed));
        }
    }
    return found;
}

impl nav_pushes(grid: NavGrid, landings: list[tuple[Traversal, Vec3]]) -> int {
    count = 0;
    for (traversal, landing) in landings {
        spot = nav_nearest_spot(grid, landing, 64.0);
        if spot is None {
            continue;
        }
        for other in grid.spots {
            if other.index != spot.index and touches_volume(traversal.volume, other.origin) {
                other +>:NavStep(kind=TRAVEL_JUMPPAD, target=spot.index):+> spot;
                count += 1;
            }
        }
    }
    return count;
}

impl nav_lifts(world: World, grid: NavGrid, level: Level) -> tuple[int, list[NavSpot], list[str]] {
    count = 0;
    tops: list[NavSpot] = [];
    notes: list[str] = [];
    for door in door_parts(world) {
        if door.kind == "button"
            or not door.hulls
            or not door.origins
            or door.model in grid.lifted
        {
            continue;
        }
        travel = door.travel;
        if abs(travel.z) < 24.0 or abs(travel.x) + abs(travel.y) > 1.0 {
            continue;
        }
        record = level.bsp.models[door.model];
        if record.maxs.x - record.mins.x < 32.0 or record.maxs.y - record.mins.y < 32.0 {
            continue;
        }
        posed = door.origins[0].add(nav_open_shift(door));
        other = door.origins[0].add(nav_shut_shift(door));
        lo = record.mins.add(posed);
        hi = record.maxs.add(posed);
        middle = Vec3(x=(lo.x + hi.x) * 0.5, y=(lo.y + hi.y) * 0.5, z=hi.z + 24.0);
        on_top = nav_seed(grid, middle);
        if on_top is None or abs(on_top.origin.z - middle.z) > 4.0 {
            notes.append("mover " + str(door.model) + ": no room on top");
            continue;
        }
        tops.append(on_top);
        far_z = record.maxs.z + other.z + 24.0;
        rises = posed.z > other.z;
        found: NavSpot | None = None;
        under: NavSpot | None = None;
        for spot in grid.spots {
            o = spot.origin;
            inside = o.x >= lo.x and o.x <= hi.x and o.y >= lo.y and o.y <= hi.y;
            near = o.x >= lo.x - 40.0
                and o.x <= hi.x + 40.0
                and o.y >= lo.y - 40.0
                and o.y <= hi.y + 40.0;
            if near and not inside and abs(o.z - far_z) <= grid.rules.step {
                if found is None or o.sub(middle).length() < found.origin.sub(middle).length() {
                    found = spot;
                }
            } elif rises and inside and o.z < on_top.origin.z - 40.0 {
                if under is None or o.sub(middle).length() < under.origin.sub(middle).length() {
                    under = spot;
                }
            }
        }
        if found is None {
            found = under;
        }
        if found is None {
            notes.append("mover " + str(door.model) + ": nothing at the far end");
            continue;
        }
        grid.lifted.add(door.model);
        on_top +>:NavStep(kind=TRAVEL_ELEVATOR, target=found.index, model=door.model):+> found;
        found +>:NavStep(kind=TRAVEL_ELEVATOR, target=on_top.index, model=door.model):+> on_top;
        count += 1;
    }
    return (count, tops, notes);
}

impl nav_mark_movers(world: World, grid: NavGrid, level: Level) {
    for door in door_parts(world) {
        if door.kind != "door" or not door.hulls {
            continue;
        }
        record = level.bsp.models[door.model];
        shift = door.origins[0].add(nav_shut_shift(door)) if door.origins else Vec3();
        lo = record.mins.add(shift).sub(NAV_BODY_BELOW);
        hi = record.maxs.add(shift).add(NAV_BODY_ABOVE);
        for spot in grid.spots {
            o = spot.origin;
            if spot.pose == 1
                and o.x > lo.x
                and o.x < hi.x
                and o.y > lo.y
                and o.y < hi.y
                and o.z > lo.z
                and o.z < hi.z
            {
                spot.mover = door.model;
            }
        }
    }
    for (train, opened) in nav_secret_doors(world) {
        lo = train.bounds.mins.sub(NAV_BODY_BELOW);
        hi = train.bounds.maxs.add(NAV_BODY_ABOVE);
        for spot in grid.spots {
            o = spot.origin;
            if spot.pose == 1
                and o.x > lo.x
                and o.x < hi.x
                and o.y > lo.y
                and o.y < hi.y
                and o.z > lo.z
                and o.z < hi.z
            {
                spot.mover = train.model;
            }
        }
    }
    for hazard in [world ->:HasHazard:->][?:Hazard] {
        if not hazard.enabled or hazard.damage <= 0 {
            continue;
        }
        for spot in grid.spots {
            if touches_volume(hazard.volume, spot.origin) {
                spot.liquid = -1;
            }
        }
    }
}

impl nav_walk_beside(grid: NavGrid, spot: NavSpot, across: int, along: int) -> NavSpot | None {
    for step in [edge spot ->:NavStep:->] {
        if step.kind != TRAVEL_WALK and step.kind != TRAVEL_SWIM {
            continue;
        }
        other = grid.spots[step.target];
        if other.column != spot.column + across or other.row != spot.row + along {
            continue;
        }
        for back in [edge other ->:NavStep:->] {
            if back.kind == step.kind and back.target == spot.index {
                return other;
            }
        }
    }
    return None;
}

impl nav_alike(grid: NavGrid, first: NavSpot, other: NavSpot) -> bool {
    return other.area == 0
        and other.pose == first.pose
        and other.grounded == first.grounded
        and other.liquid == first.liquid
        and other.mover == first.mover
        and abs(other.origin.z - first.origin.z) <= grid.rules.area_rise;
}

impl nav_group(grid: NavGrid) -> list[list[NavSpot]] {
    groups: list[list[NavSpot]] = [];
    keys = sorted([(spot.row, spot.column, spot.origin.z, spot.index) for spot in grid.spots]);
    ordered = [grid.spots[key[3]] for key in keys];
    limit = grid.rules.area_cells;
    for first in ordered {
        if first.area != 0 {
            continue;
        }
        area = len(groups) + 1;
        first.area = area;
        row_spots: list[NavSpot] = [first];
        current = first;
        while len(row_spots) < limit {
            nxt = nav_walk_beside(grid, current, 1, 0);
            if nxt is None or not nav_alike(grid, first, nxt) {
                break;
            }
            nxt.area = area;
            row_spots.append(nxt);
            current = nxt;
        }
        members: list[NavSpot] = list(row_spots);
        last_row = row_spots;
        rows = 1;
        while rows < limit {
            above: list[NavSpot] = [];
            whole = True;
            for spot in last_row {
                up = nav_walk_beside(grid, spot, 0, 1);
                if up is None or not nav_alike(grid, first, up) {
                    whole = False;
                    break;
                }
                above.append(up);
            }
            if whole {
                for k in range(len(above) - 1) {
                    if nav_walk_beside(grid, above[k], 1, 0) is not above[k + 1] {
                        whole = False;
                        break;
                    }
                }
            }
            if not whole {
                break;
            }
            for spot in above {
                spot.area = area;
            }
            members.extend(above);
            last_row = above;
            rows += 1;
        }
        groups.append(members);
    }
    return groups;
}

impl NavTree.plane(axis: int, at: float, front: int, back: int) -> int {
    aas = self.aas;
    aas.normals.append(Vec3(x=1.0) if axis == 0 else (Vec3(y=1.0) if axis == 1 else Vec3(z=1.0)));
    aas.dists.append(at);
    aas.node_planes.append(len(aas.normals) - 1);
    aas.front.append(front);
    aas.back.append(back);
    return len(aas.node_planes) - 1;
}

impl NavTree.low(box: AABB, axis: int) -> float {
    return box.mins.x if axis == 0 else (box.mins.y if axis == 1 else box.mins.z);
}

impl NavTree.high(box: AABB, axis: int) -> float {
    return box.maxs.x if axis == 0 else (box.maxs.y if axis == 1 else box.maxs.z);
}

impl NavTree.carve(area: int) -> int {
    box = self.boxes[area];
    child = -area;
    for axis in [2, 1, 0] {
        child = self.plane(axis, self.high(box, axis), 0, child);
        child = self.plane(axis, self.low(box, axis), child, 0);
    }
    return child;
}

impl NavTree.build(areas: list[int]) -> int {
    if not areas {
        return 0;
    }
    if len(areas) == 1 {
        return self.carve(areas[0]);
    }
    best_axis = -1;
    best_at = 0.0;
    best_score = 1000000000;
    for axis in [0, 1, 2] {
        faces = sorted([self.high(self.boxes[a], axis) for a in areas]);
        stride = max(1, len(faces) // 16);
        for k in range(0, len(faces), stride) {
            at = faces[k];
            below = 0;
            above = 0;
            for a in areas {
                if self.high(self.boxes[a], axis) <= at {
                    below += 1;
                } elif self.low(self.boxes[a], axis) >= at {
                    above += 1;
                }
            }
            if below == 0 or above == 0 {
                continue;
            }
            straddle = len(areas) - below - above;
            score = max(below, above) + 3 * straddle;
            if score < best_score {
                best_score = score;
                best_axis = axis;
                best_at = at;
            }
        }
    }
    if best_axis < 0 {
        for axis in [0, 1, 2] {
            for a in areas {
                at = self.high(self.boxes[a], axis);
                below = len([b for b in areas if self.high(self.boxes[b], axis) <= at]);
                above = len([b for b in areas if self.low(self.boxes[b], axis) >= at]);
                if below > 0 and above > 0 and best_axis < 0 {
                    best_axis = axis;
                    best_at = at;
                }
            }
        }
    }
    if best_axis < 0 {
        return self.carve(areas[0]);
    }
    back_side = [a for a in areas if self.low(self.boxes[a], best_axis) < best_at];
    front_side = [a for a in areas if self.high(self.boxes[a], best_axis) > best_at];
    back_node = self.build(back_side);
    front_node = self.build(front_side);
    if back_node == 0 and front_node == 0 {
        return 0;
    }
    return self.plane(best_axis, best_at, front_node, back_node);
}

impl nav_step_time(kind: int, start: Vec3, finish: Vec3, rules: NavRules) -> int {
    flat = Vec3(x=finish.x - start.x, y=finish.y - start.y).length();
    run = int(flat * 100.0 / rules.speed);
    if kind == TRAVEL_TELEPORT {
        return 5;
    }
    if kind == TRAVEL_ELEVATOR {
        return int(abs(finish.z - start.z) / 1.5) + 100;
    }
    if kind == TRAVEL_BARRIERJUMP or kind == TRAVEL_WATERJUMP {
        return run + 50;
    }
    if kind == TRAVEL_SWIM {
        return max(1, int(start.sub(finish).length() * 100.0 / (rules.speed * 0.7)));
    }
    if kind == TRAVEL_JUMP {
        return run + 70;
    }
    if kind == TRAVEL_WALKOFFLEDGE {
        fall = max(0.0, start.z - finish.z);
        return run + int(math.sqrt(2.0 * fall / rules.gravity) * 100.0) + 1;
    }
    return max(1, run);
}

impl nav_rest_flood(world: World, grid: NavGrid, level: Level, flood: FloodFloors) -> int {
    boxes: list[AABB] = [];
    for door in door_parts(world) {
        if door.kind == "button" or not door.hulls or not door.origins {
            continue;
        }
        record = level.bsp.models[door.model];
        rest = door.origins[0].add(door.rest);
        posed = rest.add(door.travel);
        lo = Vec3(x=min(rest.x, posed.x), y=min(rest.y, posed.y), z=min(rest.z, posed.z)).add(
            record.mins
        );
        hi = Vec3(x=max(rest.x, posed.x), y=max(rest.y, posed.y), z=max(rest.z, posed.z)).add(
            record.maxs
        );
        boxes.append(AABB(mins=lo.sub(NAV_MOVER_REACH_BELOW), maxs=hi.add(NAV_MOVER_REACH_ABOVE)));
    }
    for (train, opened) in nav_secret_doors(world) {
        box = train.bounds;
        lo = Vec3(x=min(0.0, opened.x), y=min(0.0, opened.y), z=min(0.0, opened.z)).add(box.mins);
        hi = Vec3(x=max(0.0, opened.x), y=max(0.0, opened.y), z=max(0.0, opened.z)).add(box.maxs);
        boxes.append(AABB(mins=lo.sub(NAV_MOVER_REACH_BELOW), maxs=hi.add(NAV_MOVER_REACH_ABOVE)));
    }
    if not boxes {
        return 0;
    }
    before = len(grid.spots);
    posed_collision = grid.collision;
    grid.collision = nav_shut_collision(world, level.collision);
    grid.pose = 0;
    grid.region = boxes;
    near: list[NavSpot] = [];
    for spot in list(grid.spots) {
        if grid.allowed(spot.origin) {
            spot.expanded = False;
            near.append(spot);
        }
    }
    for spot in near {
        spot spawn flood;
    }
    grid.collision = posed_collision;
    grid.pose = 1;
    grid.region = [];
    return len(grid.spots) - before;
}

impl compile_navigation(world: World, level: Level, rules: NavRules | None = None) -> NavBuild {
    if rules is None {
        gravity = level.movement.gravity if level.movement.gravity > 0.0 else 800.0;
        rules = NavRules(
            speed=300.0 if level.bsp.game == "q2" else 320.0,
            gravity=gravity,
            barrier=40.0 * 800.0 / gravity,
            drop=1024.0 if level.bsp.game == "q1" else 320.0,
        );
    }
    collision = nav_posed_collision(world, level.collision);
    grid = NavGrid(rules=rules, collision=collision, level=level);
    grid.mover_models = set([door.model for door in door_parts(world) if door.kind != "button"]);
    build = NavBuild(aas=Aas());
    seeds: list[NavSpot] = [];
    for point in nav_seed_points(world, level) {
        spot = nav_seed(grid, point, rules.drop);
        if spot is not None {
            seeds.append(spot);
        }
    }
    landings = nav_push_landings(world, grid);
    for landing in landings {
        spot = nav_seed(grid, landing[1]);
        if spot is not None {
            seeds.append(spot);
        }
    }
    build.seeds = len(seeds);
    flood = FloodFloors(grid=grid);
    for seed in seeds {
        seed spawn flood;
    }
    lifted = nav_lifts(world, grid, level);
    build.lifts = lifted[0];
    build.notes = lifted[2];
    for summit in lifted[1] {
        summit spawn flood;
    }
    climbs = nav_ladders(grid);
    for summit in climbs[1] {
        summit spawn flood;
    }
    build.notes.append("ladders " + str(nav_ladder_steps(grid, climbs[0])) + " climbs");
    for jump_round in range(3) {
        leaps = FindJumps(grid=grid);
        for spot in list(grid.spots) {
            spot spawn leaps;
        }
        build.jumps += leaps.found;
        if not leaps.fresh {
            break;
        }
        for spot in leaps.fresh {
            spot spawn flood;
        }
    }
    build.resting = nav_rest_flood(world, grid, level, flood);
    late = nav_lifts(world, grid, level);
    build.lifts += late[0];
    build.notes.extend(late[2]);
    for summit in late[1] {
        summit spawn flood;
    }
    stitch = StitchSpots(grid=grid);
    reach = nav_mover_reach(world, level);
    for spot in list(grid.spots) {
        if nav_in_any(reach, spot.origin) {
            spot spawn stitch;
        }
    }
    build.notes.append("stitched " + str(stitch.joined) + " ways round movers");
    build.teleports = nav_teleports(world, grid) + nav_pushes(grid, landings);
    nav_mark_movers(world, grid, level);
    groups = nav_group(grid);
    secret_models = set([train.model for (train, opened) in nav_secret_doors(world)]);
    aas = build.aas;
    aas.areas.append(AasArea(center=Vec3(), mins=Vec3(), maxs=Vec3()));
    boxes: list[AABB] = [AABB(mins=Vec3(), maxs=Vec3())];
    half = rules.cell * 0.5;
    for members in groups {
        lo = Vec3(x=1.0e9, y=1.0e9, z=1.0e9);
        hi = Vec3(x=-1.0e9, y=-1.0e9, z=-1.0e9);
        total = Vec3();
        for spot in members {
            o = spot.origin;
            lo = Vec3(x=min(lo.x, o.x - half), y=min(lo.y, o.y - half), z=min(lo.z, o.z));
            hi = Vec3(x=max(hi.x, o.x + half), y=max(hi.y, o.y + half), z=max(hi.z, o.z));
            total = total.add(o);
        }
        first = members[0];
        contents = 0;
        flags = AREA_GROUNDED if first.grounded else 0;
        if first.liquid == -1 {
            contents |= AREACONTENTS_DONOTENTER;
        } elif first.liquid > 0 {
            flags |= AREA_LIQUID;
            contents |= AREACONTENTS_LAVA
                if first.liquid == 3
                else (AREACONTENTS_SLIME if first.liquid == 2 else AREACONTENTS_WATER);
        }
        if first.mover > 0 {
            contents |= AREACONTENTS_MOVER | (first.mover << AREACONTENTS_MODELNUMSHIFT);
        }
        if first.pose == 0 {
            build.rest_areas.append(len(aas.areas));
        }
        box = AABB(mins=lo.sub(Vec3(z=4.0)), maxs=hi.add(Vec3(z=8.0)));
        boxes.append(box);
        aas.areas.append(
            AasArea(
                center=total.scale(1.0 / float(len(members))),
                mins=box.mins,
                maxs=box.maxs,
                flags=flags,
                contents=contents,
                presence=PRESENCE_NORMAL,
            ),
        );
    }
    aas.reaches.append(AasReach(area=0, start=Vec3(), finish=Vec3(), kind=0, time=0));
    steps = 0;
    for members in groups {
        source = members[0].area;
        chosen: dict[tuple[int, int], list[tuple[NavSpot, NavSpot, int]]] = {};
        for spot in members {
            for step in [edge spot ->:NavStep:->] {
                steps += 1;
                other = grid.spots[step.target];
                if other.area == source or other.area == 0 {
                    continue;
                }
                key = (other.area, step.kind);
                if key not in chosen {
                    chosen[key] = [];
                }
                chosen[key].append((spot, other, step.model));
            }
        }
        area = aas.areas[source];
        area.first_reach = len(aas.reaches);
        for key in sorted(chosen.keys()) {
            options = chosen[key];
            middle = Vec3();
            for option in options {
                middle = middle.add(option[0].origin);
            }
            middle = middle.scale(1.0 / float(len(options)));
            best = options[0];
            for option in options {
                if option[0].origin.sub(middle).length() < best[0].origin.sub(middle).length() {
                    best = option;
                }
            }
            kind = key[1];
            start = best[0].origin;
            finish = best[1].origin;
            aas.reaches.append(
                AasReach(
                    area=key[0],
                    start=start,
                    finish=finish,
                    kind=kind,
                    time=nav_step_time(kind, start, finish, rules) * (3 if best[1].submerged else 1)
                        + (3000 if best[1].mover in secret_models else 0),
                    face_num=best[2] if kind == TRAVEL_ELEVATOR else 0,
                ),
            );
        }
        area.reach_count = len(aas.reaches) - area.first_reach;
    }
    aas.normals.append(Vec3(z=1.0));
    aas.dists.append(-1000000.0);
    aas.node_planes = [0, 0];
    aas.front = [0, 0];
    aas.back = [0, 0];
    tree = NavTree(aas=aas, boxes=boxes);
    top = tree.build(list(range(1, len(aas.areas))));
    aas.front[1] = top;
    aas.back[1] = top;
    build.grid = grid;
    build.spots = len(grid.spots);
    build.steps = steps;
    build.traces = grid.traces;
    return build;
}
