impl pack_particle(out: bytearray, offset: int, particle: Particle) {
    o = particle.origin;
    v = particle.velocity;
    a = particle.accel;
    struct.pack_into(
        "<16f",
        out,
        offset,
        o.x,
        o.y,
        o.z,
        v.x,
        v.y,
        v.z,
        a.x,
        a.y,
        a.z,
        particle.born,
        particle.life,
        particle.ramp,
        float(particle.kind),
        float(particle.color),
        particle.alpha,
        particle.fade,
    );
}

impl ParticleRing.open(palette: bytes, depth_write: bool) {
    self.close();
    self.program.load(PARTICLE_VS, PARTICLE_FS);
    corner = self.program.attribute("corner");
    layout = [
        VertexAttribute(
            location=self.program.attribute("origin"), components=3, kind=GL_FLOAT, offset=0
        ),
        VertexAttribute(
            location=self.program.attribute("velocity"), components=3, kind=GL_FLOAT, offset=12
        ),
        VertexAttribute(
            location=self.program.attribute("accel"), components=3, kind=GL_FLOAT, offset=24
        ),
        VertexAttribute(
            location=self.program.attribute("timing"), components=4, kind=GL_FLOAT, offset=36
        ),
        VertexAttribute(
            location=self.program.attribute("look"), components=3, kind=GL_FLOAT, offset=52
        ),
    ];
    self.mesh.upload(
        pack_floats([0.0, 0.0, 1.0, 0.0, 1.0, 1.0, 0.0, 0.0, 1.0, 1.0, 0.0, 1.0]),
        8,
        [VertexAttribute(location=corner, components=2, kind=GL_FLOAT)],
    );
    self.mesh.upload_instances(PARTICLE_LIMIT, PARTICLE_STRIDE, layout);
    colors = bytearray(256 * 4);
    for i in range(256) {
        if len(palette) >= i * 3 + 3 {
            colors[i * 4] = palette[i * 3];
            colors[i * 4 + 1] = palette[i * 3 + 1];
            colors[i * 4 + 2] = palette[i * 3 + 2];
        }
        colors[i * 4 + 3] = 255;
    }
    self.palette = int(rlLoadTexture(bytes(colors), i32(256), i32(1), i32(7), i32(1)));
    rlTextureParameters(u32(self.palette), i32(10241), i32(9728));
    rlTextureParameters(u32(self.palette), i32(10240), i32(9728));
    self.cursor = 0;
    self.filled = 0;
    self.depth_write = depth_write;
}

impl ParticleRing.feed(field: ParticleField) {
    fresh = field.fresh;
    if not fresh or self.program.id == 0 {
        field.fresh = [];
        return;
    }
    field.fresh = [];
    if len(fresh) > PARTICLE_LIMIT {
        fresh = fresh[len(fresh) - PARTICLE_LIMIT:];
    }
    first = min(len(fresh), PARTICLE_LIMIT - self.cursor);
    head = bytearray(first * PARTICLE_STRIDE);
    for i in range(first) {
        pack_particle(head, i * PARTICLE_STRIDE, fresh[i]);
    }
    self.mesh.set_instances(bytes(head), self.cursor * PARTICLE_STRIDE);
    rest = len(fresh) - first;
    if rest > 0 {
        tail = bytearray(rest * PARTICLE_STRIDE);
        for i in range(rest) {
            pack_particle(tail, i * PARTICLE_STRIDE, fresh[first + i]);
        }
        self.mesh.set_instances(bytes(tail), 0);
    }
    self.cursor = (self.cursor + len(fresh)) % PARTICLE_LIMIT;
    self.filled = min(PARTICLE_LIMIT, self.filled + len(fresh));
}

impl ParticleRing.draw(now: float, yaw: float, pitch: float) {
    if self.filled == 0 or self.program.id == 0 {
        return;
    }
    side = right_from(yaw);
    up = side.cross(forward_from(yaw, pitch)).normalized();
    ramps: list[float] = [];
    for table in [QUAKE_RAMP1, QUAKE_RAMP2, QUAKE_RAMP3] {
        for value in table {
            ramps.append(float(value));
        }
    }
    rlDrawRenderBatchActive();
    BeginBlendMode(i32(0));
    if not self.depth_write {
        rlDisableDepthMask();
    }
    rlDisableBackfaceCulling();
    self.program.begin();
    self.program.set_matrix("mvp", view_projection());
    self.program.set_float("now", now);
    self.program.set_vec4s("ramps", pack_floats(ramps));
    self.program.set_vec3("side", side);
    self.program.set_vec3("up", up);
    self.program.set_texture("palette", 0, self.palette);
    self.mesh.bind();
    self.mesh.draw_instances(0, 6, self.filled);
    self.mesh.unbind();
    self.program.end();
    rlEnableBackfaceCulling();
    rlEnableDepthMask();
    EndBlendMode();
}

impl ParticleRing.close {
    self.mesh.close();
    self.program.close();
    if self.palette != 0 {
        rlUnloadTexture(u32(self.palette));
        self.palette = 0;
    }
    self.cursor = 0;
    self.filled = 0;
}
