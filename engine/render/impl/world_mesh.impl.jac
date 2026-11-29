impl pack_light_blocks(
    widths: list[int], heights: list[int], layers: list[int], size: int
) -> AtlasLayout {
    unit = max(1, size // 4096);
    layout = AtlasLayout(size=size, unit=unit, xs=[], ys=[]);
    x = unit;
    y = unit;
    row_height = 0;
    for b in range(len(widths)) {
        span = layers[b] * (widths[b] + 2);
        if x + span - 1 > size {
            x = unit;
            y = ((y + row_height + 2 + unit - 1) // unit) * unit;
            row_height = 0;
        }
        if x + span - 1 > size or y + heights[b] + 1 > size {
            return AtlasLayout(size=size, unit=unit);
        }
        layout.xs.append(x);
        layout.ys.append(y);
        x = ((x + span + unit - 1) // unit) * unit;
        row_height = max(row_height, heights[b]);
    }
    layout.fits = True;
    return layout;
}

impl fit_light_atlas(widths: list[int], heights: list[int], layers: list[int]) -> AtlasLayout {
    for size in LIGHT_ATLAS_SIZES {
        layout = pack_light_blocks(widths, heights, layers, size);
        if layout.fits {
            return layout;
        }
    }
    return AtlasLayout();
}

impl batch_key(kind: int, texture: int, sub: int) -> int {
    return (kind * 65536 + texture) * 4 + sub;
}

impl assign_chunks(
    counts: list[int], order: list[int], limit: int = MESH_VERTEX_LIMIT
) -> tuple[list[int], list[int]] {
    chunk_of = [-1] * len(counts);
    base_of = [0] * len(counts);
    chunk = 0;
    used = 0;
    for f in order {
        count = counts[f];
        if count > limit {
            raise ValueError("World surface has more vertices than one chunk holds");
        }
        if used + count > limit {
            chunk += 1;
            used = 0;
        }
        chunk_of[f] = chunk;
        base_of[f] = used;
        used += count;
    }
    return (chunk_of, base_of);
}

impl face_triangles(face: Face) -> list[int] {
    if face.indices {
        return face.indices;
    }
    corners: list[int] = [];
    for corner in range(1, len(face.vertices) - 1) {
        corners.extend([0, corner + 1, corner]);
    }
    return corners;
}

impl lod_error_for_volume(
    origin: Vec3, radius: float, eye: Vec3, forward: Vec3, allowance: float = CURVE_LOD_ERROR
) -> float {
    if allowance < 0.0 {
        return 0.0;
    }
    depth = abs(origin.sub(eye).dot(forward)) - radius;
    if depth < 1.0 {
        depth = 1.0;
    }
    return allowance / depth;
}

impl grid_lines(errors: list[float], allowed: float) -> list[int] {
    lines = [0];
    for i in range(1, len(errors) - 1) {
        if errors[i] <= allowed {
            lines.append(i);
        }
    }
    lines.append(len(errors) - 1);
    return lines;
}

impl grid_steps(width_errors: list[float], height_errors: list[float]) -> list[float] {
    seen: dict[float, bool] = {};
    for error in width_errors[1:-1] + height_errors[1:-1] {
        if error > 0.0 {
            seen[error] = True;
        }
    }
    return sorted(seen.keys());
}

impl grid_level(steps: list[float], allowed: float) -> int {
    level = 0;
    for step in steps {
        if step <= allowed {
            level += 1;
        }
    }
    return level;
}

impl grid_index_bytes(width: int, columns: list[int], rows: list[int], base: int) -> bytes {
    cells = (len(columns) - 1) * (len(rows) - 1);
    out = bytearray(cells * 12);
    at = 0;
    for y in range(len(rows) - 1) {
        for x in range(len(columns) - 1) {
            a = base + rows[y] * width + columns[x];
            right = base + rows[y] * width + columns[x + 1];
            b = base + rows[y + 1] * width + columns[x];
            below = base + rows[y + 1] * width + columns[x + 1];
            struct.pack_into("<HHHHHH", out, at, a, right, b, right, below, b);
            at += 12;
        }
    }
    return bytes(out);
}

impl triangle_points(points: list[Vec3], corners: list[int]) -> bytes {
    out = bytearray(len(corners) * 12);
    for (k, corner) in enumerate(corners) {
        v = points[corner];
        struct.pack_into("<fff", out, k * 12, v.x, v.y, v.z);
    }
    return bytes(out);
}

impl sky_box_vertices -> bytes {
    out = bytearray(36 * SKY_BOX_STRIDE);
    at = 0;
    for side in SKY_BOX_AXES {
        for corner in [0, 1, 2, 0, 2, 3] {
            s = -1.0 if corner < 2 else 1.0;
            t = -1.0 if corner == 0 or corner == 3 else 1.0;
            base = [s * SKY_BOX_REACH, t * SKY_BOX_REACH, SKY_BOX_REACH];
            point = [
                base[abs(component) - 1] * (-1.0 if component < 0 else 1.0)
                for component in side
            ];
            struct.pack_into(
                "<fffff", out, at, point[0], point[1], point[2], (s + 1.0) * 0.5, (1.0 - t) * 0.5
            );
            at += SKY_BOX_STRIDE;
        }
    }
    return bytes(out);
}

impl face_index_bytes(face: Face, base: int, stamp: list[int] = []) -> bytes {
    corners = stamp or face_triangles(face);
    out = bytearray(len(corners) * 2);
    for i in range(len(corners)) {
        struct.pack_into("<H", out, i * 2, base + corners[i]);
    }
    return bytes(out);
}

impl gather_indices(
    lists: IndexLists,
    faces: list[int],
    face_chunks: list[int],
    face_batches: list[list[int]],
    face_runs: list[bytes],
) -> dict[int, list[IndexSpan]] {
    chunk_count = len(lists.chunks);
    pending: dict[int, bytearray] = {};
    for f in faces {
        chunk = face_chunks[f];
        if chunk < 0 {
            continue;
        }
        for batch in face_batches[f] {
            key = batch * 4096 + chunk;
            if key not in pending {
                pending[key] = bytearray();
            }
            pending[key].extend(face_runs[f]);
        }
        lists.faces += 1;
    }
    added: dict[int, list[IndexSpan]] = {};
    for key in sorted(pending.keys()) {
        chunk = key % 4096;
        batch = key // 4096;
        run = pending[key];
        if chunk >= chunk_count {
            continue;
        }
        span = IndexSpan(chunk=chunk, first=len(lists.chunks[chunk]) // 2, count=len(run) // 2);
        lists.chunks[chunk].extend(run);
        if batch not in added {
            added[batch] = [];
        }
        added[batch].append(span);
        if batch not in lists.spans {
            lists.spans[batch] = [];
        }
        lists.spans[batch].append(span);
    }
    return added;
}

impl sprite_quad(points: list[Vec3], order: list[int]) -> SpriteQuad {
    nums = [0, 0];
    lengths = [999999.0, 999999.0];
    for j in range(6) {
        delta = points[QUAD_EDGES[j][0]].sub(points[QUAD_EDGES[j][1]]);
        length = delta.dot(delta);
        if length < lengths[0] {
            nums[1] = nums[0];
            lengths[1] = lengths[0];
            nums[0] = j;
            lengths[0] = length;
        } elif length < lengths[1] {
            nums[1] = j;
            lengths[1] = length;
        }
    }
    shape = SpriteQuad(partners=[0, 1, 2, 3], codes=[-1, -1, -1, -1]);
    for j in range(2) {
        first = QUAD_EDGES[nums[j]][0];
        second = QUAD_EDGES[nums[j]][1];
        listed = False;
        for k in range(min(5, len(order) - 1)) {
            if order[k] == first and order[k + 1] == second {
                listed = True;
                break;
            }
        }
        shape.partners[first] = second;
        shape.partners[second] = first;
        shape.codes[first] = j * 2 + (1 if listed else 0);
        shape.codes[second] = j * 2 + (0 if listed else 1);
    }
    return shape;
}

impl file_winding(corners: list[int]) -> list[int] {
    order: list[int] = [];
    for k in range(0, len(corners) - 2, 3) {
        order.extend([corners[k], corners[k + 2], corners[k + 1]]);
    }
    return order;
}

impl pack_world_face(
    out: bytearray,
    offset: int,
    face: Face,
    light_x: int,
    light_y: int,
    atlas_size: int,
    layer: float,
    flags: int,
    fog: int,
    overbright: bool,
    sprites: bool = False,
    alpha: int = 255,
    unit: int = 1,
) {
    count = len(face.vertices);
    inverse_atlas = 1.0 / float(atlas_size);
    lit = face.light_offset >= 0 and len(face.light_uv) >= count * 2;
    textured = len(face.uv) >= count * 2;
    colored = len(face.colors) >= count * 4;
    styles = [255, 255, 255, 255];
    for k in range(min(4, len(face.styles))) {
        styles[k] = max(0, min(254, face.styles[k]));
    }
    quad = sprites and count == 4;
    middle = Vec3();
    radius = 0.0;
    shape = SpriteQuad();
    if quad {
        flags = flags | SURFACE_QUAD;
        middle = face.vertices[0].add(face.vertices[1]).add(face.vertices[2]).add(
            face.vertices[3]
        ).scale(0.25);
        radius = face.vertices[0].sub(middle).length() * 0.707;
        shape = sprite_quad(face.vertices, file_winding(face_triangles(face)));
    }
    normal = face.normal;
    smooth = len(face.normals) >= count;
    for i in range(count) {
        v = face.vertices[i];
        if smooth {
            normal = face.normals[i];
        }
        s = face.uv[i * 2] if textured else 0.0;
        t = face.uv[i * 2 + 1] if textured else 0.0;
        ls = 0.0;
        lt = 0.0;
        if lit {
            ls = (face.light_uv[i * 2] + float(light_x) + 0.5) * inverse_atlas;
            lt = (face.light_uv[i * 2 + 1] + float(light_y) + 0.5) * inverse_atlas;
        }
        red = 255;
        green = 255;
        blue = 255;
        opacity = alpha;
        if colored {
            shade = shift_light(
                overbright, face.colors[i * 4], face.colors[i * 4 + 1], face.colors[i * 4 + 2]
            );
            red = shade[0];
            green = shade[1];
            blue = shade[2];
            opacity = face.colors[i * 4 + 3];
        }
        ax = layer;
        ay = 0.0;
        az = 0.0;
        aw = 0.0;
        mx = 0.0;
        my = 0.0;
        mz = 0.0;
        mw = 0.0;
        corner = 0;
        edge_code = 0;
        info = face.texinfo;
        if lit and info is not None and not quad {
            ay = info.s.x / 16.0;
            az = info.s.y / 16.0;
            aw = info.s.z / 16.0;
            mx = info.t.x / 16.0;
            my = info.t.y / 16.0;
            mz = info.t.z / 16.0;
            mw = float((light_x // unit) * 4096 + light_y // unit);
            corner = max(0, min(255, face.light_width - 1));
            edge_code = max(0, min(255, face.light_height - 1));
        }
        if quad {
            partner = face.vertices[shape.partners[i]];
            end = v.add(partner).scale(0.5);
            ax = middle.x;
            ay = middle.y;
            az = middle.z;
            aw = radius;
            mx = end.x;
            my = end.y;
            mz = end.z;
            mw = v.sub(partner).length() * 0.5;
            corner = i;
            edge_code = shape.codes[i] + 4;
        }
        struct.pack_into(
            "<fffffffBBBBfffBBBBBBBBffffffff",
            out,
            offset + i * WORLD_VERTEX_STRIDE,
            v.x,
            v.y,
            v.z,
            s,
            t,
            ls,
            lt,
            red,
            green,
            blue,
            opacity,
            normal.x,
            normal.y,
            normal.z,
            flags,
            corner,
            fog + 1,
            edge_code,
            styles[0],
            styles[1],
            styles[2],
            styles[3],
            ax,
            ay,
            az,
            aw,
            mx,
            my,
            mz,
            mw,
        );
    }
}

impl ChunkIndices.fill(lists: IndexLists) {
    rlDisableVertexArray();
    while len(self.ids) < len(lists.chunks) {
        self.ids.append(0);
        self.capacities.append(0);
    }
    for c in range(len(lists.chunks)) {
        data = bytes(lists.chunks[c]);
        if not data {
            continue;
        }
        if len(data) > self.capacities[c] {
            if self.ids[c] != 0 {
                rlUnloadVertexBuffer(u32(self.ids[c]));
            }
            capacity = max(len(data), self.capacities[c] * 2);
            self.ids[c] = int(rlLoadVertexBufferElement(bytes(capacity), i32(capacity), True));
            self.capacities[c] = capacity;
        }
        rlUpdateVertexBufferElements(u32(self.ids[c]), data, i32(len(data)), i32(0));
    }
}

impl ChunkIndices.bind(c: int) {
    rlEnableVertexBufferElement(u32(self.ids[c]));
}

impl ChunkIndices.close {
    rlDisableVertexArray();
    for id in self.ids {
        if id != 0 {
            rlUnloadVertexBuffer(u32(id));
        }
    }
    self.ids = [];
    self.capacities = [];
}

impl BrushGroup.hold(lead: Face, tick: int) {
    self.was.capture(lead.motion, 0.0, 0.0, tick);
    self.was_turn = lead.turn;
}

impl BrushGroup.placed(lead: Face, blend: TickBlend) -> BrushPlacement {
    share = blend.share(self.was, lead.motion);
    if share >= 1.0 {
        return BrushPlacement(motion=lead.motion, turn=lead.turn);
    }
    return BrushPlacement(
        motion=self.was.pos.lerp(lead.motion, share),
        turn=blend_basis(self.was_turn, lead.turn, share),
    );
}

impl wave_code(func: str) -> float {
    names = ["sin", "triangle", "square", "sawtooth", "inversesawtooth", "noise"];
    for i in range(len(names)) {
        if names[i] == func {
            return float(i);
        }
    }
    return 0.0;
}
