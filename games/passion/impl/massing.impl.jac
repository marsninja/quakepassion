impl CellBox.low -> Vec3 {
    return Vec3(x=float(self.x0) * CELL, y=float(self.y0) * CELL, z=float(self.z0) * LIFT);
}

impl CellBox.high -> Vec3 {
    return Vec3(x=float(self.x1) * CELL, y=float(self.y1) * CELL, z=float(self.z1) * LIFT);
}

impl Massing.postinit {
    if len(self.owner) != self.nx * self.ny * self.nz {
        self.owner = [0 for _ in range(self.nx * self.ny * self.nz)];
    }
}

impl Massing.inside(x: int, y: int, z: int) -> bool {
    return 0 <= x < self.nx and 0 <= y < self.ny and 0 <= z < self.nz;
}

impl Massing.at(x: int, y: int, z: int) -> int {
    if not self.inside(x, y, z) {
        return 0;
    }
    return self.owner[(z * self.ny + y) * self.nx + x];
}

impl Massing.air(x: int, y: int, z: int) -> bool {
    return self.at(x, y, z) > 0;
}

impl Massing.put(x: int, y: int, z: int, value: int) {
    if self.inside(x, y, z) {
        self.owner[(z * self.ny + y) * self.nx + x] = value;
    }
}

impl Massing.carve(x0: int, y0: int, z0: int, x1: int, y1: int, z1: int, space: int) {
    value = space + 1 if space >= 0 else 0;
    rim = 1 if space >= 0 else 0;
    for z in range(max(rim, z0), min(self.nz - rim, z1)) {
        for y in range(max(rim, y0), min(self.ny - rim, y1)) {
            base = (z * self.ny + y) * self.nx;
            for x in range(max(rim, x0), min(self.nx - rim, x1)) {
                self.owner[base + x] = value;
            }
        }
    }
}

impl Massing.fill(x0: int, y0: int, z0: int, x1: int, y1: int, z1: int) {
    self.carve(x0, y0, z0, x1, y1, z1, -1);
}

impl Massing.solid_box(x0: int, y0: int, z0: int, x1: int, y1: int, z1: int) -> bool {
    if x0 < 0 or y0 < 0 or z0 < 0 or x1 > self.nx or y1 > self.ny or z1 > self.nz {
        return False;
    }
    for z in range(z0, z1) {
        for y in range(y0, y1) {
            base = (z * self.ny + y) * self.nx;
            for x in range(x0, x1) {
                if self.owner[base + x] > 0 {
                    return False;
                }
            }
        }
    }
    return True;
}

impl Massing.facing(x: int, y: int, z: int) -> int {
    for (dx, dy, dz) in [(1, 0, 0), (-1, 0, 0), (0, 1, 0), (0, -1, 0), (0, 0, 1), (0, 0, -1)] {
        seen = self.at(x + dx, y + dy, z + dz);
        if seen > 0 {
            return seen;
        }
    }
    for dz in [-1, 0, 1] {
        for dy in [-1, 0, 1] {
            for dx in [-1, 0, 1] {
                seen = self.at(x + dx, y + dy, z + dz);
                if seen > 0 {
                    return seen;
                }
            }
        }
    }
    return 0;
}

impl Massing.shell -> list[CellBox] {
    boxes: list[CellBox] = [];
    for label in shell_steps(self, boxes) {
        continue;
    }
    return boxes;
}

impl Massing.headroom(x: int, y: int, z: int) -> int {
    count = 0;
    while self.air(x, y, z + count) {
        count += 1;
    }
    return count;
}

impl Massing.standing(x: int, y: int, z: int) -> bool {
    return self.air(x, y, z) and not self.air(x, y, z - 1);
}

impl cell_floor(x: int, y: int, z: int) -> Vec3 {
    return Vec3(x=(float(x) + 0.5) * CELL, y=(float(y) + 0.5) * CELL, z=float(z) * LIFT);
}

impl floor_reached(
    mass: Massing, x: int, y: int, z: int, links: list[list[int]] = []
) -> dict[int, bool] {
    reached: dict[int, bool] = {};
    jumps: dict[int, list[int]] = {};
    for link in links {
        jumps[(link[2] * mass.ny + link[1]) * mass.nx + link[0]] = [link[3], link[4], link[5]];
    }
    todo: list[list[int]] = [[x, y, z]];
    while todo {
        cell = todo.pop();
        cx = cell[0];
        cy = cell[1];
        cz = cell[2];
        index = (cz * mass.ny + cy) * mass.nx + cx;
        if index in reached or not mass.standing(cx, cy, cz) or mass.headroom(cx, cy, cz) < 4 {
            continue;
        }
        reached[index] = True;
        if index in jumps {
            todo.append(jumps[index]);
        }
        for (dx, dy) in [(1, 0), (-1, 0), (0, 1), (0, -1)] {
            nx = cx + dx;
            ny = cy + dy;
            if mass.standing(nx, ny, cz + 1) and mass.headroom(cx, cy, cz) >= 5 {
                todo.append([nx, ny, cz + 1]);
            }
            fall = cz;
            while fall > 0 and mass.air(nx, ny, fall) and not mass.standing(nx, ny, fall) {
                fall -= 1;
            }
            if mass.standing(nx, ny, fall) {
                todo.append([nx, ny, fall]);
            }
        }
    }
    return reached;
}

impl shell_steps(mass: Massing, boxes: list[CellBox]) -> Iterator[str] {
    count = mass.nx * mass.ny * mass.nz;
    mark = [0 for _ in range(count)];
    for pass_index in range(2) {
        for z in range(mass.nz) {
            if z % 4 == 3 {
                yield "shell";
            }
            for y in range(mass.ny) {
                for x in range(mass.nx) {
                    space = mass.owner[(z * mass.ny + y) * mass.nx + x];
                    if space == 0 {
                        continue;
                    }
                    for dz in [-1, 0, 1] {
                        for dy in [-1, 0, 1] {
                            for dx in [-1, 0, 1] {
                                face = abs(dx) + abs(dy) + abs(dz) == 1;
                                if face != (pass_index == 0) {
                                    continue;
                                }
                                cx = x + dx;
                                cy = y + dy;
                                cz = z + dz;
                                if cx < 0
                                    or cy < 0
                                    or cz < 0
                                    or cx >= mass.nx
                                    or cy >= mass.ny
                                    or cz >= mass.nz
                                {
                                    continue;
                                }
                                index = (cz * mass.ny + cy) * mass.nx + cx;
                                if mass.owner[index] == 0 and mark[index] == 0 {
                                    mark[index] = space;
                                }
                            }
                        }
                    }
                }
            }
        }
    }
    for z in range(mass.nz) {
        if z % 4 == 3 {
            yield "shell";
        }
        for y in range(mass.ny) {
            for x in range(mass.nx) {
                index = (z * mass.ny + y) * mass.nx + x;
                if mark[index] <= 0 {
                    continue;
                }
                bits = 0;
                for (bit, dx, dy, dz) in [
                    (1, 1, 0, 0),
                    (2, -1, 0, 0),
                    (4, 0, 1, 0),
                    (8, 0, -1, 0),
                    (16, 0, 0, 1),
                    (32, 0, 0, -1),
                ] {
                    if mass.air(x + dx, y + dy, z + dz) {
                        bits = bits | bit;
                    }
                }
                mark[index] = mark[index] * 64 + bits;
            }
        }
    }
    for z in range(mass.nz) {
        if z % 4 == 3 {
            yield "shell";
        }
        for y in range(mass.ny) {
            for x in range(mass.nx) {
                index = (z * mass.ny + y) * mass.nx + x;
                space = mark[index];
                if space <= 0 {
                    continue;
                }
                x1 = x + 1;
                while x1 < mass.nx and mark[(z * mass.ny + y) * mass.nx + x1] == space {
                    x1 += 1;
                }
                y1 = y + 1;
                growing = True;
                while growing and y1 < mass.ny {
                    for cx in range(x, x1) {
                        if mark[(z * mass.ny + y1) * mass.nx + cx] != space {
                            growing = False;
                        }
                    }
                    if growing {
                        y1 += 1;
                    }
                }
                z1 = z + 1;
                growing = True;
                while growing and z1 < mass.nz {
                    for cy in range(y, y1) {
                        for cx in range(x, x1) {
                            if mark[(z1 * mass.ny + cy) * mass.nx + cx] != space {
                                growing = False;
                            }
                        }
                    }
                    if growing {
                        z1 += 1;
                    }
                }
                for cz in range(z, z1) {
                    for cy in range(y, y1) {
                        for cx in range(x, x1) {
                            mark[(cz * mass.ny + cy) * mass.nx + cx] = 0;
                        }
                    }
                }
                boxes.append(CellBox(x0=x, y0=y, z0=z, x1=x1, y1=y1, z1=z1, owner=space // 64 - 1));
            }
        }
    }
}
