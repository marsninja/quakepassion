impl scene_occluder(scene: Scene) -> BrushOccluder {
    occluder = BrushOccluder();
    for item in scene.items() {
        if item.classname() not in ["worldspawn", "func_group", "func_wall", "func_static"] {
            continue;
        }
        for solid in scene.solids_of(item) {
            if not material_hidden(solid.sides[0].material) {
                occluder.add(solid.sides);
            }
        }
    }
    return occluder;
}

impl cut_plan(bsp: Bsp, low: Vec3, high: Vec3, cell: float) -> int {
    wide = high.x - low.x;
    deep = high.y - low.y;
    if wide <= cell + 0.5 and deep <= cell + 0.5 {
        leaf = len(bsp.leaves);
        bsp.leaves.append(Leaf(contents=0, vis_offset=0, mins=low, maxs=high, cluster=leaf));
        return -(leaf + 1);
    }
    along_x = wide >= deep;
    span = wide if along_x else deep;
    start = low.x if along_x else low.y;
    at = start + max(1.0, float(round(span * 0.5 / cell))) * cell;
    if at >= start + span - 0.5 {
        at = start + span * 0.5;
    }
    plane = len(bsp.planes);
    bsp.planes.append(Plane(normal=Vec3(x=1.0) if along_x else Vec3(y=1.0), distance=at));
    index = len(bsp.branches);
    bsp.branches.append(Branch(plane=plane, front=0, back=0));
    back = cut_plan(
        bsp, low, Vec3(x=at if along_x else high.x, y=high.y if along_x else at, z=high.z), cell
    );
    front = cut_plan(
        bsp, Vec3(x=at if along_x else low.x, y=low.y if along_x else at, z=low.z), high, cell
    );
    bsp.branches[index].front = front;
    bsp.branches[index].back = back;
    return index;
}

impl leaf_at(bsp: Bsp, head: int, point: Vec3) -> int {
    at = head;
    for depth in range(64) {
        if at < 0 {
            return -at - 1;
        }
        branch = bsp.branches[at];
        plane = bsp.planes[branch.plane];
        at = branch.front if plane.normal.dot(point) >= plane.distance else branch.back;
    }
    return 0;
}

impl in_solid(occluder: BrushOccluder, point: Vec3) -> bool {
    for index in range(len(occluder.brushes)) {
        a = occluder.lows[index];
        b = occluder.highs[index];
        if point.x < a.x
            or point.x > b.x
            or point.y < a.y
            or point.y > b.y
            or point.z < a.z
            or point.z > b.z
        {
            continue;
        }
        if brush_holds(occluder.brushes[index], point) {
            return True;
        }
    }
    return False;
}

impl cells_touch(first: Leaf, second: Leaf) -> bool {
    return first.mins.x <= second.maxs.x + 0.5
        and second.mins.x <= first.maxs.x + 0.5
        and first.mins.y <= second.maxs.y + 0.5
        and second.mins.y <= first.maxs.y + 0.5;
}

impl CellJob.finished -> bool {
    return self.phase == "done";
}

impl CellJob.share -> float {
    now = 1.0;
    if self.phase == "flood" {
        now = 0.1 * float(self.turn) / float(max(1, len(self.waiting)));
    } elif self.phase == "pairs" {
        now = 0.1 + 0.9 * float(self.row) / float(max(1, self.count));
    }
    self.said = max(self.said, now);
    return self.said;
}

impl CellJob.step(limit: int) -> bool {
    bsp = self.made.bsp;
    outcome = self.outcome;
    occluder = self.occluder;
    stop = outcome.rays + max(1, limit);
    if self.phase == "flood" {
        while self.turn < len(self.waiting)
            and outcome.rays < self.budget // 2
            and outcome.rays < stop
        {
            (cell_from, point_from) = self.waiting[self.turn];
            self.turn += 1;
            origin = self.lattice[cell_from][point_from];
            for cell_index in self.beside[cell_from] {
                for (index, spot) in enumerate(self.lattice[cell_index]) {
                    if self.reached[cell_index][index] {
                        continue;
                    }
                    outcome.rays += 1;
                    if occluder.visibility(origin, spot) > 0.0 {
                        self.reached[cell_index][index] = True;
                        self.waiting.append((cell_index, index));
                    }
                }
            }
        }
        if self.turn < len(self.waiting) and outcome.rays < self.budget // 2 {
            return False;
        }
        flooded = self.seeded and self.turn >= len(self.waiting);
        self.eyes = [];
        for index in range(self.count) {
            self.eyes.append([
                self.lattice[index][place]
                for place in range(len(self.lattice[index]))
                if not flooded or self.reached[index][place]
            ]);
        }
        self.sees = [[False for other in range(self.count)] for index in range(self.count)];
        self.phase = "pairs";
        self.row = 0;
    }
    if self.phase == "pairs" {
        while self.row < self.count and outcome.rays < stop {
            first = self.row;
            self.row += 1;
            self.sees[first][first] = True;
            for second in range(first + 1, self.count) {
                outcome.pairs += 1;
                seen = cells_touch(bsp.leaves[first], bsp.leaves[second]) or outcome.capped;
                if not seen {
                    for (near, far) in [(first, second), (second, first)] {
                        if seen {
                            break;
                        }
                        targets = self.eyes[far] + self.marks[far];
                        stride = max(1, len(targets) // 48);
                        for eye in self.eyes[near] {
                            if seen {
                                break;
                            }
                            for pick in range(0, len(targets), stride) {
                                outcome.rays += 1;
                                if occluder.visibility(eye, targets[pick]) > 0.0 {
                                    seen = True;
                                    break;
                                }
                            }
                        }
                        if outcome.rays > self.budget {
                            outcome.capped = True;
                            seen = True;
                        }
                    }
                }
                self.sees[first][second] = seen;
                self.sees[second][first] = seen;
                if not seen {
                    outcome.hidden += 1;
                }
            }
        }
        if self.row < self.count {
            return False;
        }
        self.phase = "write";
    }
    if self.phase == "write" {
        count = self.count;
        width = (count + 7) // 8;
        rows = bytearray(8 + count * width);
        for first in range(count) {
            for second in range(count) {
                if self.sees[first][second] {
                    rows[8 + first * width + second // 8] |= 1 << (second % 8);
                }
            }
        }
        bsp.clusters = count;
        bsp.cluster_bytes = width;
        bsp.visibility = bytes(rows);
        self.phase = "done";
    }
    return True;
}

impl cell_job(
    scene: Scene, made: LiveLevel, cell: float = 256.0, budget: int = 1500000
) -> CellJob {
    if cell == BAKE_BY_PLANES {
        return plane_job(scene, made, budget * 2);
    }
    job = CellJob(made=made, budget=budget);
    outcome = job.outcome;
    bsp = made.bsp;
    if len(bsp.models) == 0 or len(bsp.leaves) == 0 or cell < 16.0 {
        return job;
    }
    room = bsp.leaves[0];
    low = room.mins;
    high = room.maxs;
    size = cell;
    while ((high.x - low.x) / size + 1.0) * ((high.y - low.y) / size + 1.0) > 400.0 {
        size *= 2.0;
    }
    faces = list(room.faces);
    bsp.leaves = [];
    bsp.branches = [];
    head = cut_plan(bsp, low, high, size);
    count = len(bsp.leaves);
    outcome.cells = count;
    job.count = count;
    if count < 2 {
        bsp.leaves[0].faces = faces;
        bsp.models[0].head = -1;
        return job;
    }
    bsp.models[0].head = head;
    bsp.models[0].vis_leaf_count = count - 1;
    marks: list[list[Vec3]] = [[] for index in range(count)];
    for index in faces {
        face = bsp.faces[index];
        if len(face.vertices) == 0 {
            continue;
        }
        middle = Vec3();
        for corner in face.vertices {
            middle = middle.add(corner);
        }
        middle = middle.scale(1.0 / float(len(face.vertices)));
        home = leaf_at(bsp, head, middle);
        bsp.leaves[home].faces.append(index);
        marks[home].append(middle.add(face.normal.scale(2.0)));
        for corner in face.vertices {
            marks[home].append(
                corner.add(middle.sub(corner).scale(0.1)).add(face.normal.scale(2.0))
            );
        }
    }
    job.marks = marks;
    occluder = scene_occluder(scene);
    job.occluder = occluder;
    lattice: list[list[Vec3]] = [];
    levels: list[float] = [];
    height = low.z + 40.0;
    rise = max(64.0, (high.z - low.z - 80.0) / 9.0);
    while height < high.z - 32.0 and len(levels) < 10 {
        levels.append(height);
        height += rise;
    }
    if len(levels) == 0 {
        levels.append((low.z + high.z) * 0.5);
    }
    for leaf in bsp.leaves {
        through: list[Vec3] = [];
        for (share_x, share_y) in [(0.5, 0.5), (0.2, 0.2), (0.8, 0.2), (0.2, 0.8), (0.8, 0.8)] {
            for level in levels {
                spot = Vec3(
                    x=leaf.mins.x + (leaf.maxs.x - leaf.mins.x) * share_x,
                    y=leaf.mins.y + (leaf.maxs.y - leaf.mins.y) * share_y,
                    z=level,
                );
                if not in_solid(occluder, spot) {
                    through.append(spot);
                }
            }
        }
        lattice.append(through);
    }
    job.lattice = lattice;
    beside: list[list[int]] = [];
    for first in range(count) {
        beside.append([
            second
            for second in range(count)
            if cells_touch(bsp.leaves[first], bsp.leaves[second])
        ]);
    }
    job.beside = beside;
    reached: list[list[bool]] = [[False for spot in lattice[index]] for index in range(count)];
    waiting: list[tuple[int, int]] = [];
    for item in scene.items() {
        stands = item.origin();
        if stands is None {
            continue;
        }
        home = leaf_at(bsp, head, stands);
        for cell_index in beside[home] {
            for (index, spot) in enumerate(lattice[cell_index]) {
                if not reached[cell_index][index] {
                    outcome.rays += 1;
                    if occluder.visibility(stands.add(Vec3(z=8.0)), spot) > 0.0 {
                        reached[cell_index][index] = True;
                        waiting.append((cell_index, index));
                    }
                }
            }
        }
    }
    job.reached = reached;
    job.waiting = waiting;
    job.seeded = len(waiting) > 0;
    job.phase = "flood";
    return job;
}

impl bake_cells(
    scene: Scene, made: LiveLevel, cell: float = 256.0, budget: int = 1500000
) -> VisReport {
    job = cell_job(scene, made, cell, budget);
    while not job.step(budget * 4) {
        continue;
    }
    return job.outcome;
}

impl cell_sees(bsp: Bsp, first: int, second: int) -> bool {
    if bsp.clusters <= 0
        or first < 0
        or second < 0
        or first >= bsp.clusters
        or second >= bsp.clusters
    {
        return True;
    }
    return int(bsp.visibility[8 + first * bsp.cluster_bytes + second // 8]) & (1 << (second % 8))
        != 0;
}

impl ReachLeaves.spread with BakeLeaf entry {
    if here.reached or here.solid {
        return;
    }
    here.reached = True;
    visit [here ->:Opening:->];
}

impl AreaFlood.spread with BakeLeaf entry {
    if here.area != 0 or here.cluster < 0 or here.portal != 0 {
        return;
    }
    here.area = self.area;
    visit [here ->:Opening:->];
}

impl SightFlood.look with BakeLeaf entry {
    onward: list[BakeLeaf] = [];
    for way in [edge here ->:Opening:->] {
        if self.seen[way.to] or self.leaves[way.to].cluster < 0 {
            continue;
        }
        clear = here.index == self.source or self.rays > self.limit;
        for mark in self.marks[way.portal * 2 + way.side] {
            if clear {
                break;
            }
            for eye in self.eyes {
                self.rays += 1;
                if self.occluder.visibility(eye, mark) > 0.0 {
                    clear = True;
                    break;
                }
            }
        }
        if clear {
            self.seen[way.to] = True;
            onward.append(self.leaves[way.to]);
        }
    }
    visit onward;
}

impl plane_kind(sides: list[Side]) -> int {
    names = [side.material.lower().split("/")[-1].split(":")[-1] for side in sides];
    if "hint" in names {
        return 1;
    }
    first = sides[0].material.lower() if sides else "";
    if first.startswith("*") or "water" in first or "slime" in first or "lava" in first {
        return -1;
    }
    passing = [
        "clip",
        "playerclip",
        "monsterclip",
        "trigger",
        "origin",
        "skip",
        "areaportal",
        "hint",
        "fog",
        "mist",
    ];
    for name in names {
        if name not in passing {
            return 0;
        }
    }
    return -1;
}

impl trimmed(sides: list[Side]) -> tuple[list[Side], list[list[Vec3]]] {
    shape = brush_windings(sides);
    kept: list[Side] = [];
    outlines: list[list[Vec3]] = [];
    for index in range(len(sides)) {
        if shape[index] {
            kept.append(sides[index]);
            outlines.append(shape[index]);
        }
    }
    return (kept, outlines);
}

impl reaches(shape: list[list[Vec3]], plane: Plane3) -> tuple[bool, bool] {
    behind = False;
    ahead = False;
    for outline in shape {
        for point in outline {
            reach = plane.side(point);
            if reach < -CUT_SLACK {
                behind = True;
            } elif reach > CUT_SLACK {
                ahead = True;
            }
        }
    }
    return (behind, ahead);
}

impl portal_points(points: list[Vec3], shares: list[float]) -> list[Vec3] {
    middle = Vec3();
    for point in points {
        middle = middle.add(point);
    }
    middle = middle.scale(1.0 / float(max(1, len(points))));
    found: list[Vec3] = [middle];
    for share in shares {
        for point in points {
            found.append(point.add(middle.sub(point).scale(share)));
        }
    }
    return found;
}

impl PlaneJob.share -> float {
    now = 1.0;
    if self.phase == "split" {
        now = 0.2 * float(self.cut) / float(self.cut + len(self.regions) * 4 + 40);
    } elif self.phase == "sight" {
        now = 0.2 + 0.8 * float(self.row) / float(max(1, self.count));
    }
    self.said = max(self.said, now);
    return self.said;
}

impl PlaneJob.step(limit: int) -> bool {
    outcome = self.outcome;
    if self.phase == "split" {
        work = 0;
        while self.regions and work < max(1, limit) {
            work += self.split_next();
        }
        if self.regions {
            return False;
        }
        self.join();
        self.phase = "sight";
        self.row = 0;
    }
    if self.phase == "sight" {
        stop = outcome.rays + max(1, limit);
        while self.row < self.count and outcome.rays < stop {
            self.look_from(self.row);
            self.row += 1;
        }
        if self.row < self.count {
            return False;
        }
        self.phase = "write";
    }
    if self.phase == "write" {
        self.write();
        self.phase = "done";
    }
    return True;
}

impl PlaneJob.attach(region: Region, number: int) {
    if region.above < 0 {
        self.head = number;
    } elif region.front {
        self.made.bsp.branches[region.above].front = number;
    } else {
        self.made.bsp.branches[region.above].back = number;
    }
}

impl PlaneJob.choose(region: Region) -> Plane3 | None {
    known: set[str] = set();
    straight: list[Plane3] = [];
    slanted: list[Plane3] = [];
    for piece in region.pieces {
        for side in piece.sides {
            plane = side.plane;
            normal = plane.normal;
            key = str(round(normal.x, 3))
                + " "
                + str(round(normal.y, 3))
                + " "
                + str(round(normal.z, 3))
                + " "
                + str(round(plane.dist, 2));
            if key in known {
                continue;
            }
            known.add(key);
            known.add(
                str(round(-normal.x, 3))
                    + " "
                    + str(round(-normal.y, 3))
                    + " "
                    + str(round(-normal.z, 3))
                    + " "
                    + str(round(-plane.dist, 2)),
            );
            (behind, ahead) = reaches(region.shape, plane);
            if not behind or not ahead {
                continue;
            }
            if abs(normal.x) > 0.999 or abs(normal.y) > 0.999 or abs(normal.z) > 0.999 {
                straight.append(plane);
            } else {
                slanted.append(plane);
            }
        }
    }
    tried = straight or slanted;
    if not tried {
        return None;
    }
    stride = max(1, len(tried) // 24);
    best: Plane3 | None = None;
    best_score = 0;
    for pick in range(0, len(tried), stride) {
        plane = tried[pick];
        splits = 0;
        fronts = 0;
        backs = 0;
        for piece in region.pieces {
            (behind, ahead) = reaches(piece.shape, plane);
            if behind and ahead {
                splits += 1;
            } elif ahead {
                fronts += 1;
            } elif behind {
                backs += 1;
            }
        }
        score = splits * 4 + abs(fronts - backs);
        if best is None or score < best_score {
            best = plane;
            best_score = score;
        }
    }
    return best;
}

impl PlaneJob.split_next -> int {
    region = self.regions.pop();
    self.cut += 1;
    plane = self.choose(region);
    if plane is None {
        self.make_leaf(region);
        return 1 + len(region.pieces);
    }
    bsp = self.made.bsp;
    index = len(bsp.branches);
    bsp.planes.append(Plane(normal=plane.normal, distance=plane.dist));
    bsp.branches.append(Branch(plane=len(bsp.planes) - 1, front=0, back=0));
    self.attach(region, index);
    (back_sides, front_sides) = clip_sides(region.sides, plane);
    (back_kept, back_shape) = trimmed(back_sides);
    (front_kept, front_shape) = trimmed(front_sides);
    back = Region(sides=back_kept, shape=back_shape, above=index, front=False);
    front = Region(sides=front_kept, shape=front_shape, above=index, front=True);
    for piece in region.pieces {
        (behind, ahead) = reaches(piece.shape, plane);
        if behind and ahead {
            (piece_back, piece_front) = clip_sides(piece.sides, plane);
            (kept, shape) = trimmed(piece_back);
            if len(kept) >= 4 {
                back.pieces.append(
                    Piece(sides=kept, shape=shape, kind=piece.kind, portal=piece.portal)
                );
            }
            (kept, shape) = trimmed(piece_front);
            if len(kept) >= 4 {
                front.pieces.append(
                    Piece(sides=kept, shape=shape, kind=piece.kind, portal=piece.portal)
                );
            }
        } elif ahead {
            front.pieces.append(piece);
        } elif behind {
            back.pieces.append(piece);
        }
    }
    self.regions.append(back);
    self.regions.append(front);
    return 1 + len(region.pieces);
}

impl PlaneJob.make_leaf(region: Region) {
    bsp = self.made.bsp;
    number = len(bsp.leaves);
    solid = False;
    portal = 0;
    for piece in region.pieces {
        if piece.kind == 0 {
            solid = True;
        } elif piece.kind == 2 and portal == 0 {
            portal = piece.portal;
        }
    }
    box = windings_bounds(region.shape);
    low = box[0] if box is not None else self.low;
    high = box[1] if box is not None else self.high;
    bsp.leaves.append(
        Leaf(contents=1 if solid else 0, vis_offset=0, mins=low, maxs=high, cluster=-1)
    );
    self.shapes.append(region.shape);
    self.bounds.append(region.sides);
    outer = low.x <= self.low.x + 1.0
        or low.y <= self.low.y + 1.0
        or low.z <= self.low.z + 1.0
        or high.x >= self.high.x - 1.0
        or high.y >= self.high.y - 1.0
        or high.z >= self.high.z - 1.0;
    self.cells.append(
        BakeLeaf(index=number, solid=solid, portal=portal if not solid else 0, outer=outer)
    );
    self.attach(region, -(number + 1));
}

impl PlaneJob.face_leaves(points: list[Vec3], facing: Vec3) -> list[int] {
    bsp = self.made.bsp;
    found: list[int] = [];
    waiting: list[tuple[int, list[Vec3]]] = [(self.head, points)];
    while waiting {
        (at, part) = waiting.pop();
        if at < 0 {
            found.append(-at - 1);
            continue;
        }
        branch = bsp.branches[at];
        cutting = Plane3(
            normal=bsp.planes[branch.plane].normal, dist=bsp.planes[branch.plane].distance
        );
        (behind, ahead) = reaches([part], cutting);
        if not behind and not ahead {
            waiting.append((
                branch.front if facing.dot(cutting.normal) > 0.0 else branch.back,
                part,
            ));
        } elif not behind {
            waiting.append((branch.front, part));
        } elif not ahead {
            waiting.append((branch.back, part));
        } else {
            ahead_part = clip_winding(part, cutting.flipped());
            behind_part = clip_winding(part, cutting);
            if ahead_part {
                waiting.append((branch.front, ahead_part));
            }
            if behind_part {
                waiting.append((branch.back, behind_part));
            }
        }
    }
    return found;
}

impl PlaneJob.join {
    bsp = self.made.bsp;
    outcome = self.outcome;
    count = len(self.cells);
    for first in range(count) {
        if self.cells[first].solid {
            continue;
        }
        a = bsp.leaves[first];
        for second in range(first + 1, count) {
            b = bsp.leaves[second];
            if self.cells[second].solid
                or a.mins.x > b.maxs.x + 0.5
                or b.mins.x > a.maxs.x + 0.5
                or a.mins.y > b.maxs.y + 0.5
                or b.mins.y > a.maxs.y + 0.5
                or a.mins.z > b.maxs.z + 0.5
                or b.mins.z > a.maxs.z + 0.5
            {
                continue;
            }
            for (place, outline) in enumerate(self.shapes[first]) {
                plane = self.bounds[first][place].plane;
                facing = False;
                for side in self.bounds[second] {
                    if side.plane.normal.dot(plane.normal) < -0.999
                        and abs(side.plane.dist + plane.dist) < CUT_SLACK
                    {
                        facing = True;
                    }
                }
                if not facing {
                    continue;
                }
                points = outline;
                for side in self.bounds[second] {
                    if points {
                        points = clip_winding(points, side.plane);
                    }
                }
                points = tidy_winding(points);
                if points and winding_area(points) > 1.0 {
                    number = len(self.portals);
                    self.portals.append(points);
                    self.normals.append(plane.normal);
                    self.ends.extend([first, second]);
                    self.cells[first] +>:Opening:portal=number, to=second, side=0:+> self.cells[second];
                    self.cells[second] +>:Opening:portal=number, to=first, side=1:+> self.cells[first];
                }
                break;
            }
        }
    }
    outcome.leaves = count;
    outcome.portals = len(self.portals);
    seeded = False;
    scene = self.scene;
    for item in (scene.items() if scene is not None else []) {
        stands = item.origin();
        if stands is None or count == 0 {
            continue;
        }
        home = leaf_at(bsp, self.head, stands);
        if not self.cells[home].solid {
            seeded = True;
            self.cells[home] spawn ReachLeaves();
        }
    }
    for cell in self.cells {
        if cell.reached and cell.outer {
            outcome.leaked = True;
        }
    }
    if outcome.leaked {
        self.made.warnings.append(
            "The bake leaks: the space outside the level is reached from inside it, so none of it "
            "is filled",
        );
    }
    for cell in self.cells {
        cell.filled = seeded and not outcome.leaked and not cell.solid and not cell.reached;
        if not cell.solid and not cell.filled {
            cell.cluster = len(self.clusters);
            self.clusters.append(cell.index);
        }
    }
    self.count = len(self.clusters);
    outcome.cells = self.count;
    numbers = [cell.portal for cell in self.cells if cell.cluster >= 0 and cell.portal > 0];
    if numbers {
        area = 0;
        for cell in self.cells {
            if cell.cluster >= 0 and cell.portal == 0 and cell.area == 0 {
                area += 1;
                cell spawn AreaFlood(area=area);
            }
        }
        sides_of: dict[int, list[int]] = {};
        for cell in self.cells {
            if cell.cluster < 0 or cell.portal == 0 {
                continue;
            }
            met = sides_of.get(cell.portal, []);
            for way in [edge cell ->:Opening:->] {
                beyond = self.cells[way.to];
                if beyond.area > 0 and beyond.portal == 0 and beyond.area not in met {
                    met.append(beyond.area);
                }
            }
            sides_of[cell.portal] = met;
        }
        links: list[list[AreaLink]] = [[] for index in range(area + 1)];
        bsp.areas = links;
        for number in sorted(sides_of.keys()) {
            met = sides_of[number];
            if len(met) != 2 {
                self.made.warnings.append(
                    "Area portal "
                        + str(number)
                        + " stands between "
                        + str(len(met))
                        + " areas, not two",
                );
            }
            if len(met) >= 2 {
                links[met[0]].append(AreaLink(portal=number, area=met[1]));
                links[met[1]].append(AreaLink(portal=number, area=met[0]));
            }
        }
        for cell in self.cells {
            if cell.cluster >= 0 and cell.portal > 0 {
                met = sides_of.get(cell.portal, []);
                cell.area = met[0] if met else 1;
            }
        }
        outcome.areas = area;
        number = 0;
        for entity in bsp.entities {
            if entity.fields.get("classname", "") == "func_areaportal" {
                number += 1;
                entity.fields["style"] = str(number);
            }
        }
    }
    for cell in self.cells {
        record = bsp.leaves[cell.index];
        record.contents = 1 if cell.solid or cell.filled else 0;
        record.cluster = cell.cluster;
        record.area = cell.area;
    }
    for index in self.faces {
        face = bsp.faces[index];
        if len(face.vertices) < 3 {
            continue;
        }
        placed = False;
        for spot in self.face_leaves(list(face.vertices), face.normal) {
            if self.cells[spot].cluster >= 0 and index not in bsp.leaves[spot].faces {
                bsp.leaves[spot].faces.append(index);
                placed = True;
            }
        }
        if not placed {
            outcome.buried += 1;
        }
    }
    self.marks = [];
    for (number, points) in enumerate(self.portals) {
        normal = self.normals[number];
        spots = portal_points(points, [0.2]);
        self.marks.append([spot.add(normal) for spot in spots]);
        self.marks.append([spot.sub(normal) for spot in spots]);
    }
    width = (self.count + 7) // 8;
    self.rows = bytearray(8 + self.count * width);
}

impl PlaneJob.look_from(cluster: int) {
    outcome = self.outcome;
    home = self.cells[self.clusters[cluster]];
    eyes: list[Vec3] = [];
    for way in [edge home ->:Opening:->] {
        inward = self.normals[way.portal].scale(-1.0 if way.side == 0 else 1.0);
        for spot in portal_points(self.portals[way.portal], [0.2, 0.6]) {
            eyes.append(spot.add(inward));
        }
    }
    if len(eyes) > 32 {
        stride = len(eyes) / 32.0;
        eyes = [eyes[int(float(pick) * stride)] for pick in range(32)];
    }
    seen = [False for cell in self.cells];
    seen[home.index] = True;
    left = self.budget - outcome.rays;
    flood = SightFlood(
        occluder=self.occluder,
        eyes=eyes,
        marks=self.marks,
        leaves=self.cells,
        seen=seen,
        source=home.index,
        limit=left if left > 0 else -1,
    );
    home spawn flood;
    outcome.rays += flood.rays;
    if outcome.rays > self.budget {
        outcome.capped = True;
    }
    width = (self.count + 7) // 8;
    for cell in self.cells {
        if seen[cell.index] and cell.cluster >= 0 {
            other = cell.cluster;
            self.rows[8 + cluster * width + other // 8] |= 1 << (other % 8);
            self.rows[8 + other * width + cluster // 8] |= 1 << (cluster % 8);
        }
    }
    outcome.pairs += self.count - 1;
}

impl PlaneJob.write {
    bsp = self.made.bsp;
    outcome = self.outcome;
    count = self.count;
    width = (count + 7) // 8;
    for first in range(count) {
        for second in range(first + 1, count) {
            if int(self.rows[8 + first * width + second // 8]) & (1 << (second % 8)) == 0 {
                outcome.hidden += 1;
            }
        }
    }
    bsp.clusters = count;
    bsp.cluster_bytes = width;
    bsp.visibility = bytes(self.rows);
    bsp.models[0].head = self.head;
    bsp.models[0].vis_leaf_count = len(bsp.leaves) - 1;
    self.made.shapes = self.shapes;
    self.made.portals = self.portals;
    self.made.portal_ends = self.ends;
}

impl plane_job(scene: Scene, made: LiveLevel, budget: int = 3000000) -> PlaneJob {
    job = PlaneJob(made=made, budget=budget, scene=scene);
    bsp = made.bsp;
    if len(bsp.models) == 0 or len(bsp.leaves) == 0 {
        return job;
    }
    room = bsp.leaves[0];
    job.low = room.mins;
    job.high = room.maxs;
    job.faces = list(room.faces);
    bsp.leaves = [];
    bsp.branches = [];
    occluder = BrushOccluder();
    pieces: list[Piece] = [];
    number = 0;
    for item in scene.items() {
        name = item.classname();
        if name == "func_areaportal" {
            number += 1;
            for solid in scene.solids_of(item) {
                (kept, shape) = trimmed(solid.sides);
                if len(kept) >= 4 {
                    pieces.append(Piece(sides=kept, shape=shape, kind=2, portal=number));
                }
            }
            continue;
        }
        if name not in ["worldspawn", "func_group"] {
            continue;
        }
        for solid in scene.solids_of(item) {
            kind = plane_kind(solid.sides);
            if kind < 0 {
                continue;
            }
            (kept, shape) = trimmed(solid.sides);
            if len(kept) < 4 {
                continue;
            }
            if kind == 0 {
                occluder.add(solid.sides);
            }
            pieces.append(Piece(sides=kept, shape=shape, kind=kind));
        }
    }
    job.occluder = occluder;
    (around, outline) = trimmed(box_sides(job.low, job.high));
    job.regions = [Region(sides=around, shape=outline, pieces=pieces)];
    job.phase = "split";
    return job;
}

impl bake_planes(scene: Scene, made: LiveLevel, budget: int = 3000000) -> VisReport {
    job = plane_job(scene, made, budget);
    while not job.step(budget * 4) {
        continue;
    }
    return job.outcome;
}

impl portal_number(value: float) -> str {
    whole = round(value);
    if abs(value - float(whole)) < 0.001 {
        return str(int(whole));
    }
    return str(round(value, 3));
}

impl portal_file_text(made: LiveLevel) -> str {
    bsp = made.bsp;
    rows: list[str] = [];
    for (number, points) in enumerate(made.portals) {
        if number * 2 + 1 >= len(made.portal_ends) {
            break;
        }
        first = bsp.leaves[made.portal_ends[number * 2]].cluster;
        second = bsp.leaves[made.portal_ends[number * 2 + 1]].cluster;
        if first < 0 or second < 0 or first == second {
            continue;
        }
        corners = " ".join([
            "("
                + portal_number(point.x)
                + " "
                + portal_number(point.y)
                + " "
                + portal_number(point.z)
                + ")"
            for point in points
        ]);
        rows.append(str(len(points)) + " " + str(first) + " " + str(second) + " " + corners);
    }
    if not made.portals {
        return "";
    }
    return "PRT1\n" + str(bsp.clusters) + "\n" + str(len(rows)) + "\n" + "\n".join(rows) + "\n";
}

impl portal_file_windings(text: str) -> list[list[Vec3]] | None {
    lines = text.replace("\r", "").split("\n");
    if not lines or not lines[0].strip().startswith("PRT") {
        return None;
    }
    found: list[list[Vec3]] = [];
    for line in lines[1:] {
        if "(" not in line {
            continue;
        }
        points: list[Vec3] = [];
        for part in line.split("(")[1:] {
            numbers = part.split(")")[0].split();
            if len(numbers) != 3 {
                return None;
            }
            try {
                points.append(Vec3(x=float(numbers[0]), y=float(numbers[1]), z=float(numbers[2])));
            } except ValueError {
                return None;
            }
        }
        if len(points) >= 3 {
            found.append(points);
        }
    }
    return found;
}
