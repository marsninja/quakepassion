impl ScenePolygons.open {
    if self.program.id != 0 {
        return;
    }
    self.program.load(POLYGON_VS, POLYGON_FS);
    self.layout = [
        VertexAttribute(
            location=self.program.attribute("position"), components=3, kind=GL_FLOAT, offset=0
        ),
        VertexAttribute(
            location=self.program.attribute("texcoord"), components=2, kind=GL_FLOAT, offset=12
        ),
        VertexAttribute(
            location=self.program.attribute("color"),
            components=4,
            kind=GL_UNSIGNED_BYTE,
            normalized=True,
            offset=20,
        ),
    ];
    self.white = int(rlGetTextureIdDefault());
    self.count = 0;
    self.runs = [];
}

impl ScenePolygons.add(
    texture: int,
    blend: int,
    points: list[Vec3],
    st: list[float],
    red: int,
    green: int,
    blue: int,
    alpha: int,
) {
    if len(points) < 3 or len(st) < len(points) * 2 {
        return;
    }
    art = texture if texture != 0 else self.white;
    if not self.runs or self.runs[-1].texture != art or self.runs[-1].blend != blend {
        self.runs.append(PolygonRun(texture=art, blend=blend, first=self.count));
    }
    triangles = len(points) - 2;
    needed = (self.count + triangles * 3) * POLYGON_STRIDE;
    if needed > len(self.packed) {
        self.packed.extend(bytes(max(needed - len(self.packed), len(self.packed))));
    }
    for t in range(triangles) {
        for corner in [0, t + 1, t + 2] {
            p = points[corner];
            struct.pack_into(
                "<5f4B",
                self.packed,
                self.count * POLYGON_STRIDE,
                p.x,
                p.y,
                p.z,
                st[corner * 2],
                st[corner * 2 + 1],
                red,
                green,
                blue,
                alpha,
            );
            self.count += 1;
        }
    }
    self.runs[-1].count += triangles * 3;
}

impl ScenePolygons.flush {
    if self.count == 0 {
        return;
    }
    if self.count > self.capacity {
        self.mesh.close();
        self.capacity = max(1024, self.count * 2);
        self.mesh.upload(
            bytes(self.capacity * POLYGON_STRIDE), POLYGON_STRIDE, self.layout, dynamic=True
        );
    }
    self.mesh.set_vertices(bytes(self.packed[0:self.count * POLYGON_STRIDE]));
    rlDrawRenderBatchActive();
    rlDisableDepthMask();
    rlDisableBackfaceCulling();
    mvp = view_projection();
    for run in self.runs {
        if run.blend == POLYGON_BLEND_DARKEN {
            rlSetBlendFactors(i32(0), i32(769), i32(32774));
            BeginBlendMode(i32(6));
        } else {
            BeginBlendMode(i32(run.blend));
        }
        self.program.begin();
        self.program.set_matrix("mvp", mvp);
        self.program.set_texture("art", 0, run.texture);
        self.mesh.bind();
        self.mesh.draw_vertices(run.first, run.count);
        self.mesh.unbind();
        self.program.end();
    }
    rlEnableDepthMask();
    rlEnableBackfaceCulling();
    EndBlendMode();
    self.count = 0;
    self.runs = [];
}

impl ScenePolygons.close {
    self.mesh.close();
    self.program.close();
    self.capacity = 0;
    self.count = 0;
    self.runs = [];
}
