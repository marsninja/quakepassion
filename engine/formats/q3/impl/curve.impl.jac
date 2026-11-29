impl lerp_vertex(a: Vertex, b: Vertex) -> Vertex {
    return Vertex(
        pos=a.pos.add(b.pos).scale(0.5),
        s=0.5 * (a.s + b.s),
        t=0.5 * (a.t + b.t),
        ls=0.5 * (a.ls + b.ls),
        lt=0.5 * (a.lt + b.lt),
        colors=[
            float((int(a.colors[k]) + int(b.colors[k])) >> 1)
            for k in range(min(len(a.colors), len(b.colors)))
        ],
    );
}

impl CurveGrid.border(side: int) -> list[Vertex] {
    if side == 0 {
        return self.rows[0];
    }
    if side == 1 {
        return self.rows[self.height - 1];
    }
    column = 0 if side == 2 else self.width - 1;
    return [row[column] for row in self.rows];
}

impl CurveGrid.insert_column(column: int, row: int, point: Vec3, error: float = 0.0) {
    for j in range(self.height) {
        fresh = lerp_vertex(self.rows[j][column - 1], self.rows[j][column]);
        if j == row {
            fresh.pos = point;
        }
        self.rows[j].insert(column, fresh);
    }
    self.width_errors.insert(column, error);
    self.width += 1;
    self.reshaped = True;
}

impl CurveGrid.insert_row(row: int, column: int, point: Vec3, error: float = 0.0) {
    fresh = [lerp_vertex(self.rows[row - 1][i], self.rows[row][i]) for i in range(self.width)];
    fresh[column].pos = point;
    self.rows.insert(row, fresh);
    self.height_errors.insert(row, error);
    self.height += 1;
    self.reshaped = True;
}

impl grid_wraps(grid: CurveGrid, rows: bool) -> bool {
    for i in range(grid.width if rows else grid.height) {
        first = grid.rows[0][i].pos if rows else grid.rows[i][0].pos;
        last = grid.rows[grid.height - 1][i].pos if rows else grid.rows[i][grid.width - 1].pos;
        delta = first.sub(last);
        if delta.dot(delta) > 1.0 {
            return False;
        }
    }
    return True;
}

impl make_mesh_normals(grid: CurveGrid) {
    width = grid.width;
    height = grid.height;
    wrap_width = grid_wraps(grid, False);
    wrap_height = grid_wraps(grid, True);
    for i in range(width) {
        for j in range(height) {
            base = grid.rows[j][i].pos;
            around: list[Vec3] = [];
            good: list[bool] = [];
            for step in CURVE_NEIGHBORS {
                found = Vec3();
                usable = False;
                for dist in range(1, 4) {
                    x = i + step[0] * dist;
                    y = j + step[1] * dist;
                    if wrap_width {
                        if x < 0 {
                            x = width - 1 + x;
                        } elif x >= width {
                            x = 1 + x - width;
                        }
                    }
                    if wrap_height {
                        if y < 0 {
                            y = height - 1 + y;
                        } elif y >= height {
                            y = 1 + y - height;
                        }
                    }
                    if x < 0 or x >= width or y < 0 or y >= height {
                        break;
                    }
                    toward = grid.rows[y][x].pos.sub(base);
                    if toward.length() == 0.0 {
                        continue;
                    }
                    found = toward.normalized();
                    usable = True;
                    break;
                }
                around.append(found);
                good.append(usable);
            }
            total = Vec3();
            for k in range(8) {
                after = (k + 1) & 7;
                if not good[k] or not good[after] {
                    continue;
                }
                normal = around[after].cross(around[k]);
                if normal.length() == 0.0 {
                    continue;
                }
                total = total.add(normal.normalized());
            }
            grid.rows[j][i].normal = total.normalized() if total.length() > 0.0 else Vec3();
        }
    }
}

impl transposed(rows: list[list[Vertex]]) -> list[list[Vertex]] {
    return [[rows[j][i] for j in range(len(rows))] for i in range(len(rows[0]))];
}

impl curve_error(a: Vec3, b: Vec3, c: Vec3) -> float {
    off = a.add(b.scale(2.0)).add(c).scale(0.25).sub(a);
    chord = c.sub(a);
    line = chord.normalized() if chord.length() > 0.0 else Vec3();
    return off.sub(line.scale(off.dot(line))).length();
}

impl subdivide_patch(
    width: int, height: int, points: list[Vertex], subdivisions: float = CURVE_SUBDIVISIONS
) -> CurveGrid {
    rows = [[points[j * width + i] for i in range(width)] for j in range(height)];
    errors: list[list[float]] = [];
    for direction in range(2) {
        table = [0.0] * CURVE_GRID_LIMIT;
        j = 0;
        while j + 2 < width {
            longest = 0.0;
            for i in range(height) {
                longest = max(
                    longest, curve_error(rows[i][j].pos, rows[i][j + 1].pos, rows[i][j + 2].pos)
                );
            }
            if longest < 0.1 {
                table[j + 1] = CURVE_COLINEAR;
                j += 2;
                continue;
            }
            if width + 2 > CURVE_GRID_LIMIT or longest <= subdivisions {
                table[j + 1] = 1.0 / longest;
                j += 2;
                continue;
            }
            table[j + 2] = 1.0 / longest;
            width += 2;
            for i in range(height) {
                before = lerp_vertex(rows[i][j], rows[i][j + 1]);
                after = lerp_vertex(rows[i][j + 1], rows[i][j + 2]);
                rows[i][j + 1] = lerp_vertex(before, after);
                rows[i].insert(j + 1, before);
                rows[i].insert(j + 3, after);
            }
        }
        errors.append(table);
        rows = transposed(rows);
        swap = width;
        width = height;
        height = swap;
    }
    for i in range(width) {
        for j in range(1, height, 2) {
            rows[j][i] = lerp_vertex(
                lerp_vertex(rows[j][i], rows[j + 1][i]), lerp_vertex(rows[j][i], rows[j - 1][i])
            );
        }
    }
    for j in range(height) {
        for i in range(1, width, 2) {
            rows[j][i] = lerp_vertex(
                lerp_vertex(rows[j][i], rows[j][i + 1]), lerp_vertex(rows[j][i], rows[j][i - 1])
            );
        }
    }
    i = 1;
    while i < width - 1 {
        if errors[0][i] == CURVE_COLINEAR {
            for row in rows {
                row.pop(i);
            }
            errors[0].pop(i);
            width -= 1;
        }
        i += 1;
    }
    i = 1;
    while i < height - 1 {
        if errors[1][i] == CURVE_COLINEAR {
            rows.pop(i);
            errors[1].pop(i);
            height -= 1;
        }
        i += 1;
    }
    grid = CurveGrid(
        width=width,
        height=height,
        rows=rows,
        width_errors=errors[0][:width],
        height_errors=errors[1][:height],
    );
    make_mesh_normals(grid);
    return grid;
}

impl points_meet(a: Vec3, b: Vec3, slack: float) -> bool {
    return abs(a.x - b.x) <= slack and abs(a.y - b.y) <= slack and abs(a.z - b.z) <= slack;
}

impl merged_points(rim: list[Vertex]) -> bool {
    for i in range(1, len(rim) - 1) {
        for j in range(i + 1, len(rim) - 1) {
            if points_meet(rim[i].pos, rim[j].pos, 0.1) {
                return True;
            }
        }
    }
    return False;
}

impl stitch_patches(first: CurveGrid, second: CurveGrid) -> bool {
    for backwards in [False, True] {
        for side in range(4) {
            rim = first.border(side);
            if merged_points(rim) {
                continue;
            }
            rim_errors = first.width_errors if side < 2 else first.height_errors;
            count = len(rim);
            step = -2 if backwards else 2;
            k = count - 1 if backwards else 0;
            while (backwards and k > 1) or (not backwards and k < count - 2) {
                near = rim[k].pos;
                far = rim[k + step].pos;
                middle = rim[k + step // 2].pos;
                error = rim_errors[k + step // 2];
                for other in range(4) {
                    across = other < 2;
                    if (second.width if across else second.height) >= CURVE_GRID_LIMIT {
                        continue;
                    }
                    facing = second.border(other);
                    for l in range(len(facing) - 1) {
                        if not points_meet(near, facing[l].pos, 0.1)
                            or not points_meet(far, facing[l + 1].pos, 0.1)
                        {
                            continue;
                        }
                        if points_meet(facing[l].pos, facing[l + 1].pos, 0.01) {
                            continue;
                        }
                        if across {
                            second.insert_column(
                                l + 1, second.height - 1 if other == 1 else 0, middle, error
                            );
                        } else {
                            second.insert_row(
                                l + 1, second.width - 1 if other == 3 else 0, middle, error
                            );
                        }
                        second.stitched = False;
                        return True;
                    }
                }
                k += step;
            }
        }
    }
    return False;
}

impl stitch_all_patches(grids: list[CurveGrid]) -> int {
    groups: dict[str, list[CurveGrid]] = {};
    for grid in grids {
        key = str(grid.lod_radius)
            + ":"
            + str(grid.lod_origin.x)
            + ":"
            + str(grid.lod_origin.y)
            + ":"
            + str(grid.lod_origin.z);
        if key not in groups {
            groups[key] = [];
        }
        groups[key].append(grid);
    }
    stitches = 0;
    for members in groups.values() {
        busy = True;
        while busy {
            busy = False;
            for grid in members {
                if grid.stitched {
                    continue;
                }
                grid.stitched = True;
                busy = True;
                for other in members {
                    while stitch_patches(grid, other) {
                        stitches += 1;
                    }
                }
            }
        }
    }
    for grid in grids {
        if grid.reshaped {
            make_mesh_normals(grid);
            grid.reshaped = False;
        }
    }
    return stitches;
}

impl same_lod_group(first: CurveGrid, second: CurveGrid) -> bool {
    return first.lod_radius == second.lod_radius
        and first.lod_origin.x == second.lod_origin.x
        and first.lod_origin.y == second.lod_origin.y
        and first.lod_origin.z == second.lod_origin.z;
}

impl fix_shared_lod_errors(grids: list[CurveGrid], start: int, first: CurveGrid) {
    for j in range(start, len(grids)) {
        second = grids[j];
        if second.lod_fixed == 2 or not same_lod_group(first, second) {
            continue;
        }
        touched = False;
        for side in range(4) {
            rim = first.border(side);
            if merged_points(rim) {
                continue;
            }
            rim_errors = first.width_errors if side < 2 else first.height_errors;
            for k in range(1, len(rim) - 1) {
                for other in range(4) {
                    facing = second.border(other);
                    if merged_points(facing) {
                        continue;
                    }
                    facing_errors = second.width_errors if other < 2 else second.height_errors;
                    for l in range(1, len(facing) - 1) {
                        if points_meet(rim[k].pos, facing[l].pos, 0.1) {
                            facing_errors[l] = rim_errors[k];
                            touched = True;
                        }
                    }
                }
            }
        }
        if touched {
            second.lod_fixed = 2;
            fix_shared_lod_errors(grids, start, second);
        }
    }
}

impl fix_all_shared_lod_errors(grids: list[CurveGrid]) {
    for i in range(len(grids)) {
        if grids[i].lod_fixed != 0 {
            continue;
        }
        grids[i].lod_fixed = 2;
        fix_shared_lod_errors(grids, i + 1, grids[i]);
    }
}
