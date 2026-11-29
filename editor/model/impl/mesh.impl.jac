impl Mesh.triangles -> int {
    return len(self.corners) // 3;
}

impl Mesh.triangle(index: int) -> list[Vec3] {
    return [
        self.points[self.corners[index * 3]],
        self.points[self.corners[index * 3 + 1]],
        self.points[self.corners[index * 3 + 2]],
    ];
}

impl Mesh.normal(index: int) -> Vec3 {
    spots = self.triangle(index);
    across = spots[1].sub(spots[0]).cross(spots[2].sub(spots[0]));
    return across.normalized() if across.length() > 0.0000001 else Vec3();
}

impl Mesh.bounds -> list[Vec3] {
    if len(self.points) == 0 {
        return [Vec3(), Vec3()];
    }
    low = self.points[0];
    high = self.points[0];
    for point in self.points {
        low = Vec3(x=min(low.x, point.x), y=min(low.y, point.y), z=min(low.z, point.z));
        high = Vec3(x=max(high.x, point.x), y=max(high.y, point.y), z=max(high.z, point.z));
    }
    return [low, high];
}

impl Mesh.copy -> Mesh {
    return Mesh(points=list(self.points), corners=list(self.corners), uvs=list(self.uvs));
}

impl mesh_volume(mesh: Mesh) -> float {
    total = 0.0;
    for index in range(mesh.triangles()) {
        spots = mesh.triangle(index);
        total += spots[0].dot(spots[1].cross(spots[2])) / 6.0;
    }
    return total;
}

impl open_edges(mesh: Mesh) -> int {
    count = len(mesh.points);
    ways: dict[int, int] = {};
    for index in range(mesh.triangles()) {
        for k in range(3) {
            a = mesh.corners[index * 3 + k];
            b = mesh.corners[index * 3 + (k + 1) % 3];
            ways[a * count + b] = ways.get(a * count + b, 0) + 1;
        }
    }
    loose = 0;
    for key in ways.keys() {
        back = (key % count) * count + key // count;
        if ways[key] != 1 or ways.get(back, 0) != 1 {
            loose += 1;
        }
    }
    return loose;
}

impl mesh_faults(mesh: Mesh) -> list[str] {
    faults: list[str] = [];
    count = len(mesh.points);
    if len(mesh.corners) % 3 != 0 {
        faults.append("The corners do not come in threes (" + str(len(mesh.corners)) + ")");
    }
    used: list[bool] = [False for point in mesh.points];
    flat = 0;
    lost = 0;
    for index in range(mesh.triangles()) {
        a = mesh.corners[index * 3];
        b = mesh.corners[index * 3 + 1];
        c = mesh.corners[index * 3 + 2];
        if a < 0 or b < 0 or c < 0 or a >= count or b >= count or c >= count {
            lost += 1;
            continue;
        }
        used[a] = True;
        used[b] = True;
        used[c] = True;
        if a == b or b == c or a == c or mesh.normal(index).length() < 0.5 {
            flat += 1;
        }
    }
    if lost > 0 {
        faults.append(str(lost) + " triangles have a corner at no point");
    }
    if flat > 0 {
        faults.append(str(flat) + " triangles have no area");
    }
    idle = len([each for each in used if not each]);
    if idle > 0 {
        faults.append(str(idle) + " points are used by no triangle");
    }
    if len(mesh.uvs) != 0 and len(mesh.uvs) != count * 2 {
        faults.append(
            "The skin has " + str(len(mesh.uvs) // 2) + " places for " + str(count) + " points"
        );
    }
    return faults;
}

impl points_of_faces(mesh: Mesh, faces: list[int]) -> list[int] {
    marked: list[bool] = [False for point in mesh.points];
    for index in faces {
        if index >= 0 and index < mesh.triangles() {
            for k in range(3) {
                marked[mesh.corners[index * 3 + k]] = True;
            }
        }
    }
    return [index for index in range(len(marked)) if marked[index]];
}

impl faces_of_points(mesh: Mesh, picks: list[int]) -> list[int] {
    marked: list[bool] = [False for point in mesh.points];
    for index in picks {
        if index >= 0 and index < len(marked) {
            marked[index] = True;
        }
    }
    return [
        index
        for index in range(mesh.triangles())
        if marked[mesh.corners[index * 3]]
            and marked[mesh.corners[index * 3 + 1]]
            and marked[mesh.corners[index * 3 + 2]]
    ];
}

impl faces_toward(mesh: Mesh, sight: Vec3, front: bool = True) -> list[int] {
    found: list[int] = [];
    for index in range(mesh.triangles()) {
        lean = mesh.normal(index).dot(sight);
        if (front and lean < -0.0001) or (not front and lean > 0.0001) {
            found.append(index);
        }
    }
    return found;
}

impl ray_meets(start: Vec3, along: Vec3, first: Vec3, second: Vec3, third: Vec3) -> float {
    one = second.sub(first);
    two = third.sub(first);
    across = along.cross(two);
    lean = one.dot(across);
    if abs(lean) < 0.0000001 {
        return -1.0;
    }
    from_first = start.sub(first);
    u = from_first.dot(across) / lean;
    if u < 0.0 or u > 1.0 {
        return -1.0;
    }
    other = from_first.cross(one);
    v = along.dot(other) / lean;
    if v < 0.0 or u + v > 1.0 {
        return -1.0;
    }
    reach = two.dot(other) / lean;
    return reach if reach > 0.0 else -1.0;
}

impl face_under(mesh: Mesh, start: Vec3, along: Vec3, facing: bool = True) -> int {
    best = -1;
    nearest = 1000000000.0;
    for index in range(mesh.triangles()) {
        spots = mesh.triangle(index);
        reach = ray_meets(start, along, spots[0], spots[1], spots[2]);
        if reach < 0.0 or reach >= nearest {
            continue;
        }
        if facing and mesh.normal(index).dot(along) >= 0.0 {
            continue;
        }
        nearest = reach;
        best = index;
    }
    return best;
}

impl point_under(mesh: Mesh, start: Vec3, along: Vec3, slack: float = 0.02) -> int {
    best = -1;
    nearest = 1000000000.0;
    for (index, point) in enumerate(mesh.points) {
        away = point.sub(start);
        reach = away.dot(along);
        if reach <= 0.0 or reach >= nearest {
            continue;
        }
        if away.sub(along.scale(reach)).length() <= slack * reach {
            nearest = reach;
            best = index;
        }
    }
    return best;
}

impl mesh_moved(mesh: Mesh, picks: list[int], delta: Vec3) -> Mesh {
    made = mesh.copy();
    for index in picks {
        if index >= 0 and index < len(made.points) {
            made.points[index] = made.points[index].add(delta);
        }
    }
    return made;
}

impl mesh_turned(mesh: Mesh, picks: list[int], pivot: Vec3, axis: int, degrees: float) -> Mesh {
    made = mesh.copy();
    cosine = math.cos(math.radians(degrees));
    sine = math.sin(math.radians(degrees));
    for index in picks {
        if index < 0 or index >= len(made.points) {
            continue;
        }
        from_pivot = made.points[index].sub(pivot);
        if axis == 0 {
            from_pivot = Vec3(
                x=from_pivot.x,
                y=from_pivot.y * cosine - from_pivot.z * sine,
                z=from_pivot.y * sine + from_pivot.z * cosine,
            );
        } elif axis == 1 {
            from_pivot = Vec3(
                x=from_pivot.x * cosine + from_pivot.z * sine,
                y=from_pivot.y,
                z=-from_pivot.x * sine + from_pivot.z * cosine,
            );
        } else {
            from_pivot = Vec3(
                x=from_pivot.x * cosine - from_pivot.y * sine,
                y=from_pivot.x * sine + from_pivot.y * cosine,
                z=from_pivot.z,
            );
        }
        made.points[index] = pivot.add(from_pivot);
    }
    return made;
}

impl mesh_scaled(mesh: Mesh, picks: list[int], pivot: Vec3, factors: Vec3) -> Mesh {
    made = mesh.copy();
    for index in picks {
        if index >= 0 and index < len(made.points) {
            from_pivot = made.points[index].sub(pivot);
            made.points[index] = pivot.add(
                Vec3(
                    x=from_pivot.x * factors.x,
                    y=from_pivot.y * factors.y,
                    z=from_pivot.z * factors.z,
                ),
            );
        }
    }
    return made;
}

impl mesh_mirrored(mesh: Mesh, axis: int, at: float = 0.0) -> Mesh {
    made = mesh.copy();
    for (index, point) in enumerate(made.points) {
        made.points[index] = Vec3(
            x=2.0 * at - point.x if axis == 0 else point.x,
            y=2.0 * at - point.y if axis == 1 else point.y,
            z=2.0 * at - point.z if axis == 2 else point.z,
        );
    }
    return mesh_flipped(made, list(range(made.triangles())));
}

impl mesh_flipped(mesh: Mesh, faces: list[int]) -> Mesh {
    made = mesh.copy();
    for index in faces {
        if index >= 0 and index < made.triangles() {
            kept = made.corners[index * 3 + 1];
            made.corners[index * 3 + 1] = made.corners[index * 3 + 2];
            made.corners[index * 3 + 2] = kept;
        }
    }
    return made;
}

impl between(made: Mesh, first: int, second: int, share: float = 0.5) -> int {
    made.points.append(
        made.points[first].add(made.points[second].sub(made.points[first]).scale(share))
    );
    if len(made.uvs) >= len(made.points) * 2 - 2 and len(made.uvs) > 0 {
        made.uvs.append(made.uvs[first * 2] + (made.uvs[second * 2] - made.uvs[first * 2]) * share);
        made.uvs.append(
            made.uvs[first * 2 + 1] + (made.uvs[second * 2 + 1] - made.uvs[first * 2 + 1]) * share
        );
    }
    return len(made.points) - 1;
}

impl mesh_subdivided(mesh: Mesh, faces: list[int], parts: int, guide: Mesh | None = None) -> Mesh {
    made = mesh.copy();
    if parts not in [2, 3, 4] {
        return made;
    }
    measured = guide if guide is not None and len(guide.points) == len(mesh.points) else mesh;
    count = len(mesh.points);
    middles: dict[int, int] = {};
    chosen: list[bool] = [False for index in range(mesh.triangles())];
    for index in faces {
        if index >= 0 and index < len(chosen) {
            chosen[index] = True;
        }
    }
    corners: list[int] = [];
    for index in range(mesh.triangles()) {
        a = mesh.corners[index * 3];
        b = mesh.corners[index * 3 + 1];
        c = mesh.corners[index * 3 + 2];
        if not chosen[index] {
            corners.extend([a, b, c]);
            continue;
        }
        if parts == 3 {
            first = between(made, a, b);
            made.points[first] = made.points[a].add(made.points[b]).add(made.points[c]).scale(
                1.0 / 3.0
            );
            if len(made.uvs) == len(made.points) * 2 {
                made.uvs[first * 2] = (made.uvs[a * 2] + made.uvs[b * 2] + made.uvs[c * 2]) / 3.0;
                made.uvs[first * 2 + 1] = (
                    made.uvs[a * 2 + 1] + made.uvs[b * 2 + 1] + made.uvs[c * 2 + 1]
                )
                    / 3.0;
            }
            corners.extend([a, b, first, b, c, first, c, a, first]);
            continue;
        }
        trio = [a, b, c];
        if parts == 2 {
            longest = 0;
            reach = 0.0;
            for k in range(3) {
                span = measured.points[trio[k]].sub(measured.points[trio[(k + 1) % 3]]).length();
                if span > reach {
                    reach = span;
                    longest = k;
                }
            }
            trio = [trio[longest], trio[(longest + 1) % 3], trio[(longest + 2) % 3]];
        }
        cuts: list[int] = [];
        for k in range(3 if parts == 4 else 1) {
            low = min(trio[k], trio[(k + 1) % 3]);
            high = max(trio[k], trio[(k + 1) % 3]);
            key = low * count + high;
            if key not in middles {
                middles[key] = between(made, low, high);
            }
            cuts.append(middles[key]);
        }
        if parts == 2 {
            corners.extend([trio[0], cuts[0], trio[2], cuts[0], trio[1], trio[2]]);
        } else {
            corners.extend([
                trio[0],
                cuts[0],
                cuts[2],
                cuts[0],
                trio[1],
                cuts[1],
                cuts[2],
                cuts[1],
                trio[2],
                cuts[0],
                cuts[1],
                cuts[2],
            ]);
        }
    }
    made.corners = corners;
    return made;
}

impl mesh_cut(
    mesh: Mesh, faces: list[int], base: Vec3, normal: Vec3, guide: Mesh | None = None
) -> Mesh {
    made = mesh.copy();
    if normal.length() < 0.000001 {
        return made;
    }
    across = normal.normalized();
    measured = guide if guide is not None and len(guide.points) == len(mesh.points) else mesh;
    count = len(mesh.points);
    off: list[float] = [];
    for point in measured.points {
        gap = point.sub(base).dot(across);
        off.append(0.0 if abs(gap) < 0.0001 else gap);
    }
    chosen: list[bool] = [False for index in range(mesh.triangles())];
    for index in faces {
        if index >= 0 and index < len(chosen) {
            chosen[index] = True;
        }
    }
    crossings: dict[int, int] = {};
    corners: list[int] = [];
    for index in range(mesh.triangles()) {
        trio = [mesh.corners[index * 3], mesh.corners[index * 3 + 1], mesh.corners[index * 3 + 2]];
        above = len([at for at in trio if off[at] > 0.0]);
        below = len([at for at in trio if off[at] < 0.0]);
        if not chosen[index] or above == 0 or below == 0 {
            corners.extend(trio);
            continue;
        }
        lone = 0;
        for k in range(3) {
            others = [off[trio[(k + 1) % 3]], off[trio[(k + 2) % 3]]];
            if above + below == 2 {
                if off[trio[k]] == 0.0 {
                    lone = k;
                }
            } elif (off[trio[k]] > 0.0) != (others[0] > 0.0)
                and (off[trio[k]] > 0.0) != (others[1] > 0.0)
            {
                lone = k;
            }
        }
        trio = [trio[lone], trio[(lone + 1) % 3], trio[(lone + 2) % 3]];
        cuts: list[int] = [];
        sides = [(trio[1], trio[2])]
            if above + below == 2
            else [(trio[0], trio[1]), (trio[0], trio[2])];
        for (one, two) in sides {
            low = min(one, two);
            high = max(one, two);
            key = low * count + high;
            if key not in crossings {
                crossings[key] = between(made, low, high, off[low] / (off[low] - off[high]));
            }
            cuts.append(crossings[key]);
        }
        if above + below == 2 {
            corners.extend([trio[0], trio[1], cuts[0], trio[0], cuts[0], trio[2]]);
        } else {
            corners.extend([
                trio[0],
                cuts[0],
                cuts[1],
                cuts[0],
                trio[1],
                trio[2],
                cuts[0],
                trio[2],
                cuts[1],
            ]);
        }
    }
    made.corners = corners;
    return made;
}

impl mesh_extruded(mesh: Mesh, faces: list[int], distance: float, bulk: bool = False) -> Mesh {
    made = mesh.copy();
    chosen: list[bool] = [False for index in range(mesh.triangles())];
    way = Vec3();
    for index in faces {
        if index >= 0 and index < len(chosen) and not chosen[index] {
            chosen[index] = True;
            way = way.add(mesh.normal(index));
        }
    }
    if way.length() < 0.0001 {
        return made;
    }
    push = way.normalized().scale(distance);
    twin: dict[int, int] = {};
    for index in points_of_faces(mesh, [each for each in range(len(chosen)) if chosen[each]]) {
        made.points.append(mesh.points[index].add(push));
        if len(mesh.uvs) == len(mesh.points) * 2 {
            made.uvs.append(mesh.uvs[index * 2]);
            made.uvs.append(mesh.uvs[index * 2 + 1]);
        }
        twin[index] = len(made.points) - 1;
    }
    count = len(mesh.points);
    edges: dict[int, int] = {};
    for index in range(mesh.triangles()) {
        if chosen[index] {
            for k in range(3) {
                a = mesh.corners[index * 3 + k];
                b = mesh.corners[index * 3 + (k + 1) % 3];
                edges[a * count + b] = 1;
            }
        }
    }
    corners: list[int] = [];
    for index in range(mesh.triangles()) {
        a = mesh.corners[index * 3];
        b = mesh.corners[index * 3 + 1];
        c = mesh.corners[index * 3 + 2];
        if not chosen[index] {
            corners.extend([a, b, c]);
            continue;
        }
        if bulk {
            corners.extend([a, b, c]);
        }
        corners.extend([twin[a], twin[b], twin[c]]);
        for k in range(3) {
            first = mesh.corners[index * 3 + k];
            second = mesh.corners[index * 3 + (k + 1) % 3];
            if second * count + first not in edges {
                corners.extend([first, second, twin[second], first, twin[second], twin[first]]);
            }
        }
    }
    made.corners = corners;
    return made if bulk else mesh_pruned(made);
}

impl mesh_pruned(mesh: Mesh) -> Mesh {
    used = points_of_faces(mesh, list(range(mesh.triangles())));
    if len(used) == len(mesh.points) {
        return mesh;
    }
    skinned = len(mesh.uvs) == len(mesh.points) * 2;
    made = Mesh();
    stands: list[int] = [-1 for point in mesh.points];
    for index in used {
        stands[index] = len(made.points);
        made.points.append(mesh.points[index]);
        if skinned {
            made.uvs.append(mesh.uvs[index * 2]);
            made.uvs.append(mesh.uvs[index * 2 + 1]);
        }
    }
    made.corners = [stands[corner] for corner in mesh.corners];
    return made;
}

impl mesh_welded(mesh: Mesh, slack: float = 0.001) -> Mesh {
    made = Mesh();
    skinned = len(mesh.uvs) == len(mesh.points) * 2;
    stands: list[int] = [-1 for point in mesh.points];
    used = points_of_faces(mesh, list(range(mesh.triangles())));
    for index in used {
        found = -1;
        for other in range(len(made.points)) {
            if made.points[other].sub(mesh.points[index]).length() <= slack {
                found = other;
                break;
            }
        }
        if found < 0 {
            made.points.append(mesh.points[index]);
            if skinned {
                made.uvs.append(mesh.uvs[index * 2]);
                made.uvs.append(mesh.uvs[index * 2 + 1]);
            }
            found = len(made.points) - 1;
        }
        stands[index] = found;
    }
    for index in range(mesh.triangles()) {
        a = stands[mesh.corners[index * 3]];
        b = stands[mesh.corners[index * 3 + 1]];
        c = stands[mesh.corners[index * 3 + 2]];
        if a != b and b != c and a != c {
            made.corners.extend([a, b, c]);
        }
    }
    return made;
}

impl mesh_found(mesh: Mesh, faces: bool, index: int) -> str {
    def short(value: float) -> str {
        return str(int(value)) if value == float(int(value)) else str(round(value, 2));
    }
    if faces {
        if index < 0 or index >= mesh.triangles() {
            return "";
        }
        held = mesh.triangle(index);
        across = held[1].sub(held[0]).cross(held[2].sub(held[0]));
        facing = mesh.normal(index);
        return "triangle "
            + str(index)
            + " points="
            + ",".join([str(mesh.corners[index * 3 + place]) for place in range(3)])
            + " area="
            + short(across.length() * 0.5)
            + " facing="
            + short(facing.x)
            + ","
            + short(facing.y)
            + ","
            + short(facing.z);
    }
    if index < 0 or index >= len(mesh.points) {
        return "";
    }
    at = mesh.points[index];
    return "point "
        + str(index)
        + " at="
        + short(at.x)
        + ","
        + short(at.y)
        + ","
        + short(at.z)
        + " triangles="
        + ",".join([
            str(face)
            for face in range(mesh.triangles())
            if index in mesh.corners[face * 3:face * 3 + 3]
        ]);
}
