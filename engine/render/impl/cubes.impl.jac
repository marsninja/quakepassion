impl unit_cube_corners -> list[float] {
    axes = [0, 0, 1, 1, 2, 2];
    signs = [1.0, -1.0, 1.0, -1.0, 1.0, -1.0];
    firsts = [1, 2, 2, 0, 0, 1];
    seconds = [2, 1, 0, 2, 1, 0];
    quad = [-0.5, -0.5, 0.5, -0.5, 0.5, 0.5, -0.5, -0.5, 0.5, 0.5, -0.5, 0.5];
    corners: list[float] = [];
    for face in range(6) {
        for point in range(6) {
            corner = [0.0, 0.0, 0.0];
            corner[axes[face]] = 0.5 * signs[face];
            corner[firsts[face]] = quad[point * 2];
            corner[seconds[face]] = quad[point * 2 + 1];
            corners.extend(corner);
        }
    }
    return corners;
}

impl CubeBatch.immediate -> bool {
    if not self.checked {
        self.legacy = os.getenv("QP_RENDER_LEGACY", "") == "1";
        self.checked = True;
    }
    return self.legacy;
}

impl CubeBatch.prepare {
    if self.ready {
        return;
    }
    self.program.load(CUBE_VERTEX_SHADER, CUBE_FRAGMENT_SHADER);
    self.mesh = GpuMesh();
    self.mesh.upload(
        pack_floats(unit_cube_corners()),
        12,
        [VertexAttribute(location=self.program.attribute("corner"), components=3, kind=GL_FLOAT)],
    );
    self.mesh.upload_instances(
        CUBE_BATCH_CAPACITY,
        CUBE_RECORD_BYTES,
        [
            VertexAttribute(location=self.program.attribute("place"), components=4, kind=GL_FLOAT),
            VertexAttribute(
                location=self.program.attribute("shade"),
                components=4,
                kind=GL_UNSIGNED_BYTE,
                normalized=True,
                offset=16,
            ),
        ],
    );
    self.records = bytearray(CUBE_BATCH_CAPACITY * CUBE_RECORD_BYTES);
    self.ready = True;
}

impl CubeBatch.add(
    x: float, y: float, z: float, size: float, red: int, green: int, blue: int, alpha: int
) {
    if not self.ready {
        self.prepare();
    }
    if self.count >= CUBE_BATCH_CAPACITY {
        self.draw();
    }
    struct.pack_into(
        "<ffffBBBB",
        self.records,
        self.count * CUBE_RECORD_BYTES,
        x,
        y,
        z,
        size,
        max(0, min(255, red)),
        max(0, min(255, green)),
        max(0, min(255, blue)),
        max(0, min(255, alpha)),
    );
    self.count += 1;
}

impl CubeBatch.draw {
    if self.count == 0 {
        return;
    }
    self.mesh.set_instances(bytes(self.records[:self.count * CUBE_RECORD_BYTES]));
    self.program.begin();
    self.program.set_matrix("mvp", view_projection());
    self.mesh.bind();
    self.mesh.draw_instances(0, 36, self.count);
    self.mesh.unbind();
    self.program.end();
    self.count = 0;
}

impl CubeBatch.close {
    self.mesh.close();
    self.program.close();
    self.ready = False;
    self.count = 0;
}
