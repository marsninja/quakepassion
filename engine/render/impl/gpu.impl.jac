impl GpuMesh.upload(
    vertices: bytes,
    stride: int,
    attributes: list[VertexAttribute],
    indices: bytes = b"",
    index_capacity: int = 0,
    dynamic: bool = False,
) {
    self.stride = stride;
    self.vertex_count = len(vertices) // stride if stride > 0 else 0;
    self.vao = int(rlLoadVertexArray());
    rlEnableVertexArray(u32(self.vao));
    self.vbo = int(rlLoadVertexBuffer(vertices, i32(len(vertices)), dynamic));
    for attribute in attributes {
        rlSetVertexAttribute(
            u32(attribute.location),
            i32(attribute.components),
            i32(attribute.kind),
            attribute.normalized,
            i32(stride),
            i32(attribute.offset),
        );
        rlEnableVertexAttribute(u32(attribute.location));
    }
    if indices {
        self.ibo = int(rlLoadVertexBufferElement(indices, i32(len(indices)), False));
        self.index_capacity = len(indices) // 2;
    } elif index_capacity > 0 {
        self.ibo = int(
            rlLoadVertexBufferElement(bytes(index_capacity * 2), i32(index_capacity * 2), True)
        );
        self.index_capacity = index_capacity;
    }
    rlDisableVertexArray();
}

impl GpuMesh.upload_instances(capacity: int, stride: int, attributes: list[VertexAttribute]) {
    rlEnableVertexArray(u32(self.vao));
    self.instances = int(
        rlLoadVertexBuffer(bytes(capacity * stride), i32(capacity * stride), True)
    );
    self.instance_capacity = capacity;
    for attribute in attributes {
        rlSetVertexAttribute(
            u32(attribute.location),
            i32(attribute.components),
            i32(attribute.kind),
            attribute.normalized,
            i32(stride),
            i32(attribute.offset),
        );
        rlEnableVertexAttribute(u32(attribute.location));
        rlSetVertexAttributeDivisor(u32(attribute.location), i32(1));
    }
    rlDisableVertexArray();
}

impl GpuMesh.set_indices(indices: bytes) {
    if self.ibo == 0 or not indices {
        return;
    }
    rlUpdateVertexBufferElements(u32(self.ibo), indices, i32(len(indices)), i32(0));
}

impl GpuMesh.set_vertices(data: bytes, offset: int = 0) {
    if data {
        rlUpdateVertexBuffer(u32(self.vbo), data, i32(len(data)), i32(offset));
    }
}

impl GpuMesh.set_instances(data: bytes, offset: int = 0) {
    if self.instances != 0 and data {
        rlUpdateVertexBuffer(u32(self.instances), data, i32(len(data)), i32(offset));
    }
}

impl GpuMesh.bind {
    rlEnableVertexArray(u32(self.vao));
}

impl GpuMesh.unbind {
    rlDisableVertexArray();
}

impl GpuMesh.draw_indices(first: int, count: int) {
    if count > 0 {
        rlDrawVertexArrayElements(i32(first), i32(count), ptr());
    }
}

impl GpuMesh.draw_vertices(first: int, count: int) {
    if count > 0 {
        rlDrawVertexArray(i32(first), i32(count));
    }
}

impl GpuMesh.draw_instances(first: int, count: int, instances: int) {
    if count > 0 and instances > 0 {
        rlDrawVertexArrayInstanced(i32(first), i32(count), i32(instances));
    }
}

impl GpuMesh.close {
    if self.vao != 0 {
        rlUnloadVertexArray(u32(self.vao));
    }
    for buffer in [self.vbo, self.ibo, self.instances] {
        if buffer != 0 {
            rlUnloadVertexBuffer(u32(buffer));
        }
    }
    self.vao = 0;
    self.vbo = 0;
    self.ibo = 0;
    self.instances = 0;
}

impl shader_text(source: str) -> str {
    if int(rlGetVersion()) != RL_OPENGL_ES_30 {
        return source;
    }
    return source.replace(
        "#version 330", "#version 300 es\nprecision highp float;\nprecision highp int;", 1
    );
}

impl GpuProgram.load(vertex: str, fragment: str) {
    self.id = int(rlLoadShaderProgram(shader_text(vertex), shader_text(fragment)));
    if self.id == 0 {
        raise RuntimeError("GPU shader failed to compile or link");
    }
    self.locations = {};
    self.sent = {};
}

impl GpuProgram.uniform(name: str) -> int {
    if name not in self.locations {
        self.locations[name] = int(rlGetLocationUniform(u32(self.id), name));
    }
    return self.locations[name];
}

impl GpuProgram.attribute(name: str) -> int {
    return int(rlGetLocationAttrib(u32(self.id), name));
}

impl GpuProgram.begin {
    rlDrawRenderBatchActive();
    rlEnableShader(u32(self.id));
}

impl GpuProgram.end {
    rlDisableShader();
}

impl GpuProgram.set_matrix(name: str, value: Matrix) {
    location = self.uniform(name);
    if location >= 0 {
        rlSetUniformMatrix(i32(location), value);
    }
}

impl GpuProgram.send(name: str, packed: bytes, kind: int, count: int) {
    location = self.uniform(name);
    if location < 0 or not packed or self.sent.get(location, b"") == packed {
        return;
    }
    self.sent[location] = packed;
    rlSetUniform(i32(location), packed, i32(kind), i32(count));
}

impl GpuProgram.set_float(name: str, value: float) {
    self.send(name, struct.pack("<f", value), UNIFORM_FLOAT, 1);
}

impl GpuProgram.set_int(name: str, value: int) {
    self.send(name, struct.pack("<i", value), UNIFORM_INT, 1);
}

impl GpuProgram.set_vec2(name: str, x: float, y: float) {
    self.send(name, struct.pack("<ff", x, y), UNIFORM_VEC2, 1);
}

impl GpuProgram.set_vec3(name: str, value: Vec3) {
    self.send(name, struct.pack("<fff", value.x, value.y, value.z), UNIFORM_VEC3, 1);
}

impl GpuProgram.set_vec4s(name: str, packed: bytes) {
    self.send(name, packed, UNIFORM_VEC4, len(packed) // 16);
}

impl GpuProgram.set_floats(name: str, packed: bytes) {
    self.send(name, packed, UNIFORM_FLOAT, len(packed) // 4);
}

impl GpuProgram.set_texture(name: str, slot: int, texture: int) {
    rlActiveTextureSlot(i32(slot));
    rlEnableTexture(u32(texture));
    self.set_int(name, slot);
}

impl GpuProgram.close {
    if self.id != 0 {
        rlUnloadShaderProgram(u32(self.id));
        self.id = 0;
    }
}

impl depth_equal(on: bool) {
    rlDrawRenderBatchActive();
    qpDepthFunc(i32(GL_EQUAL if on else GL_LEQUAL));
}

impl read_depth(x: float, y: float) -> float {
    rlDrawRenderBatchActive();
    return float(qpReadDepth(f32(x), f32(y)));
}

impl view_matrix -> Matrix {
    return rlGetMatrixModelview();
}

impl projection_matrix -> Matrix {
    return rlGetMatrixProjection();
}

impl view_projection -> Matrix {
    return MatrixMultiply(rlGetMatrixModelview(), rlGetMatrixProjection());
}

impl upload_float_texture(texels: bytes, width: int, height: int) -> int {
    id = int(rlLoadTexture(texels, i32(width), i32(height), i32(PIXEL_RGBA32F), i32(1)));
    if id == 0 {
        raise RuntimeError("Float texture upload failed");
    }
    rlTextureParameters(u32(id), i32(10241), i32(9728));
    rlTextureParameters(u32(id), i32(10240), i32(9728));
    return id;
}

impl pack_floats(values: list[float]) -> bytes {
    out = bytearray(len(values) * 4);
    for i in range(len(values)) {
        struct.pack_into("<f", out, i * 4, values[i]);
    }
    return bytes(out);
}

impl pack_indices(values: list[int]) -> bytes {
    out = bytearray(len(values) * 2);
    for i in range(len(values)) {
        struct.pack_into("<H", out, i * 2, values[i]);
    }
    return bytes(out);
}
