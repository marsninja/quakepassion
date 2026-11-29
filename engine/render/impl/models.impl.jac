impl models_legacy -> bool {
    gpu = MODEL_GPU;
    if not gpu.checked {
        gpu.legacy = os.getenv("QP_RENDER_LEGACY", "") == "1";
        gpu.checked = True;
    }
    return gpu.legacy;
}

impl model_program -> ModelGpu {
    gpu = MODEL_GPU;
    if not gpu.loaded {
        gpu.program.load(MODEL_VERTEX_SHADER, MODEL_FRAGMENT_SHADER);
        gpu.corner = gpu.program.attribute("corner");
        gpu.quad = gpu.program.attribute("quad");
        if gpu.corner < 0 or gpu.quad < 0 {
            raise RuntimeError("Model shader lost a vertex attribute");
        }
        gpu.loaded = True;
    }
    return gpu;
}

impl begin_model_pass {
    gpu = model_program();
    gpu.program.begin();
    gpu.program.set_matrix("mvp", view_projection());
    gpu.program.set_int("skin", 0);
    gpu.program.set_int("frames", 1);
    gpu.active = True;
    gpu.blend = -1;
    gpu.cull = SHADER_CULL_FRONT;
}

impl open_model_pass -> bool {
    if models_legacy() {
        return False;
    }
    begin_model_pass();
    return True;
}

impl end_model_pass {
    gpu = MODEL_GPU;
    if not gpu.active {
        return;
    }
    gpu.active = False;
    gpu.program.end();
    rlActiveTextureSlot(i32(1));
    rlDisableTexture();
    rlActiveTextureSlot(i32(0));
    rlDisableTexture();
    EndBlendMode();
}

impl model_blend(gpu: ModelGpu, source: int, destination: int, mesh: GpuMesh) {
    key = source * 1024 + destination;
    if gpu.blend != key {
        rlSetBlendFactors(i32(source), i32(destination), i32(32774));
        BeginBlendMode(i32(6));
        gpu.blend = key;
        rlEnableShader(u32(gpu.program.id));
        mesh.bind();
    }
}

impl model_cull(gpu: ModelGpu, cull: int) {
    if gpu.cull == cull {
        return;
    }
    if cull == SHADER_CULL_NONE {
        rlDisableBackfaceCulling();
    } else {
        rlEnableBackfaceCulling();
        rlSetCullFace(i32(0 if cull == SHADER_CULL_BACK else 1));
    }
    gpu.cull = cull;
}

impl model_normal_code(n: Vec3) -> float {
    total = abs(n.x) + abs(n.y) + abs(n.z);
    if total <= 0.0 {
        return -1.0;
    }
    x = n.x / total;
    y = n.y / total;
    if n.z < 0.0 {
        folded_x = (1.0 - abs(y)) * (1.0 if x >= 0.0 else -1.0);
        folded_y = (1.0 - abs(x)) * (1.0 if y >= 0.0 else -1.0);
        x = folded_x;
        y = folded_y;
    }
    steps = float(MODEL_NORMAL_STEPS);
    ix = int((x * 0.5 + 0.5) * steps + 0.5);
    iy = int((y * 0.5 + 0.5) * steps + 0.5);
    return float(ix * 4096 + iy);
}

impl model_normal_decode(code: float) -> Vec3 {
    hi = math.floor(code / 4096.0);
    x = hi * 2.0 / float(MODEL_NORMAL_STEPS) - 1.0;
    y = (code - hi * 4096.0) * 2.0 / float(MODEL_NORMAL_STEPS) - 1.0;
    z = 1.0 - abs(x) - abs(y);
    t = max(-z, 0.0);
    x += -t if x >= 0.0 else t;
    y += -t if y >= 0.0 else t;
    return Vec3(x=x, y=y, z=z).normalized();
}

impl pack_model_keyframes(model: AnimatedModel) -> ModelKeyframes {
    result = ModelKeyframes(bases=[], vertices=[]);
    total = 0;
    frames = -1;
    for surface in model.surfaces {
        count = len(surface.frames[0].vertices) if surface.frames else 0;
        result.bases.append(total);
        result.vertices.append(count);
        total += count * len(surface.frames);
        if surface.indices and surface.frames {
            frames = len(surface.frames) if frames < 0 else min(frames, len(surface.frames));
        }
    }
    result.frames = max(0, frames);
    if total == 0 {
        return result;
    }
    result.width = min(total, MODEL_FRAME_ROW);
    result.height = (total + result.width - 1) // result.width;
    out = bytearray(result.width * result.height * 16);
    quake_codes = [model_normal_code(quake_vertex_normal(i)) for i in range(162)];
    for s in range(len(model.surfaces)) {
        surface = model.surfaces[s];
        count = result.vertices[s];
        offset = result.bases[s] * 16;
        for frame in surface.frames {
            if len(frame.vertices) != count {
                raise ValueError("Animation vertex count changed");
            }
            normals = frame.normals;
            shaded = len(normals) == count;
            indexed = not shaded and len(frame.normal_indices) == count;
            for i in range(count) {
                v = frame.vertices[i];
                code = -1.0;
                if shaded {
                    code = model_normal_code(normals[i]);
                } elif indexed {
                    index = int(frame.normal_indices[i]);
                    code = quake_codes[index] if index < 162 else -1.0;
                }
                struct.pack_into("<ffff", out, offset, v.x, v.y, v.z, code);
                offset += 16;
            }
        }
    }
    result.texels = bytes(out);
    return result;
}

impl surface_sprite(surface: AnimatedSurface) -> str {
    if not surface.stages or not surface.frames {
        return "";
    }
    count = len(surface.frames[0].vertices);
    if count == 0 or count % 4 != 0 or len(surface.indices) != (count // 4) * 6 {
        return "";
    }
    for deform in surface.stages[0].deforms {
        if deform.kind in ["autosprite", "autosprite2"] {
            return deform.kind;
        }
    }
    return "";
}

impl pack_model_corners(model: AnimatedModel, keyframes: ModelKeyframes) -> ModelCorners {
    result = ModelCorners(firsts=[], counts=[]);
    total = 0;
    for s in range(len(model.surfaces)) {
        surface = model.surfaces[s];
        count = (len(surface.indices) // 3) * 3 if surface.frames else 0;
        result.firsts.append(total);
        result.counts.append(count);
        total += count;
    }
    out = bytearray(total * MODEL_CORNER_STRIDE);
    offset = 0;
    for s in range(len(model.surfaces)) {
        surface = model.surfaces[s];
        base = float(keyframes.bases[s]);
        stride = float(keyframes.vertices[s]);
        sprite = surface_sprite(surface);
        indices = surface.indices;
        shapes: list[SpriteQuad] = [];
        if sprite {
            rest = surface.frames[0].vertices;
            for q in range(len(rest) // 4) {
                order = [index - q * 4 for index in indices[q * 6:q * 6 + 6]];
                shapes.append(sprite_quad(rest[q * 4:q * 4 + 4], order));
            }
        }
        if sprite == "autosprite" {
            indices = [];
            for q in range(len(shapes)) {
                indices.extend([q * 4, q * 4 + 1, q * 4 + 3, q * 4 + 3, q * 4 + 1, q * 4 + 2]);
            }
        }
        for triangle in range(result.counts[s] // 3) {
            for corner in [0, 2, 1] {
                index = triangle * 3 + corner;
                vertex = indices[index];
                role = [0, 0, 0, 0];
                if sprite {
                    shape = shapes[vertex // 4];
                    role = [vertex % 4, shape.partners[vertex % 4], shape.codes[vertex % 4] + 1, 1];
                }
                stamped = sprite == "autosprite";
                struct.pack_into(
                    "<ffffBBBB",
                    out,
                    offset,
                    base + float(vertex),
                    stride,
                    0.0 if stamped else surface.uv[index * 2],
                    0.0 if stamped else surface.uv[index * 2 + 1],
                    role[0],
                    role[1],
                    role[2],
                    role[3],
                );
                offset += MODEL_CORNER_STRIDE;
            }
        }
    }
    result.records = bytes(out);
    return result;
}

impl UploadedStage.plan {
    stage = self.source;
    blend = stage_blend(stage, 0);
    self.blended = blend[0] == 1;
    self.gl_source = blend[1];
    self.gl_destination = blend[2];
    self.depth_write = stage.depth_write or not self.blended;
    self.lit = stage.rgb == "diffuse";
    self.entity_tint = stage.rgb in ["entity", "oneminusentity"]
        or stage.alpha in ["entity", "oneminusentity"];
    self.tc_gen = 1.0 if stage.environment else (2.0 if len(stage.vectors) == 2 else 0.0);
    if len(stage.vectors) == 2 and not stage.environment {
        s = stage.vectors[0];
        t = stage.vectors[1];
        self.vectors = struct.pack("<ffffffff", s.x, s.y, s.z, 0.0, t.x, t.y, t.z, 0.0);
    }
    self.gen = struct.pack(
        "<ffff", 1.0 if stage.alpha == "specular" else 0.0, float(stage.alpha_test), 0.0, 0.0
    );
    if stage.deforms and not any([deform.kind == "move" for deform in stage.deforms]) {
        self.deform_values = packed_deforms(stage.deforms, 0.0);
    }
    if not self.entity_tint and stage.rgb != "wave" and stage.alpha != "wave" {
        self.fixed_tint = self.tint(0.0, MODEL_ENTITY_COLOR);
    }
}

impl UploadedStage.tint(seconds: float, entity: list[float]) -> bytes {
    if self.fixed_tint {
        return self.fixed_tint;
    }
    color = stage_color(self.source, seconds);
    if self.entity_tint {
        stage = self.source;
        if stage.rgb == "entity" {
            color = [entity[0], entity[1], entity[2], color[3]];
        } elif stage.rgb == "oneminusentity" {
            color = [1.0 - entity[0], 1.0 - entity[1], 1.0 - entity[2], color[3]];
        }
        if stage.alpha == "entity" {
            color[3] = entity[3];
        } elif stage.alpha == "oneminusentity" {
            color[3] = 1.0 - entity[3];
        }
    }
    return struct.pack("<ffff", color[0], color[1], color[2], color[3]);
}

impl steady_push(deforms: list[Deform]) -> float {
    push = 0.0;
    for deform in deforms {
        if deform.kind == "wave" and deform.wave.frequency == 0.0 {
            push += deform.wave.at(0.0);
        }
    }
    return push;
}

impl upload_skin(skin: Texture) -> int {
    if skin.encoded {
        return QuakeRenderer().upload_image(skin);
    }
    if len(skin.pixels) != skin.width * skin.height * 4 {
        raise ValueError("Model skin must be RGBA");
    }
    texture = int(rlLoadTexture(skin.pixels, i32(skin.width), i32(skin.height), i32(7), i32(1)));
    if texture == 0 {
        raise RuntimeError("Model skin upload failed");
    }
    return texture;
}

impl ModelRenderer.upload(model: AnimatedModel, skins: list[Texture]) {
    self.close();
    if len(skins) != len(model.surfaces) {
        raise ValueError("Every model surface needs a skin");
    }
    try {
        for s in range(len(skins)) {
            stages = model.surfaces[s].stages;
            if not stages {
                stages = [ModelStage(texture=skins[s], rgb="diffuse")];
            }
            for stage in stages {
                skin = stage.texture;
                uploaded: list[int] = [];
                for skin in (stage.frames or [stage.texture]) {
                    texture = upload_skin(skin);
                    if stage.clamp {
                        rlTextureParameters(u32(texture), i32(10242), i32(33071));
                        rlTextureParameters(u32(texture), i32(10243), i32(33071));
                    }
                    self.textures.append(texture);
                    uploaded.append(texture);
                }
                planned = UploadedStage(
                    texture=uploaded[0],
                    frames=uploaded,
                    frequency=stage.frequency,
                    surface=s,
                    environment=stage.environment,
                    source=stage,
                    blend=stage.blend,
                    cull=SHADER_CULL_NONE if skin.two_sided else stage.cull,
                    fullbright=skin.fullbright,
                );
                planned.plan();
                self.stages.append(planned);
            }
        }
        self.model = model;
        self.radius = 0.0;
        for surface in model.surfaces {
            for frame in surface.frames {
                for vertex in frame.vertices {
                    self.radius = max(self.radius, vertex.length());
                }
            }
        }
        if not models_legacy() {
            self.upload_frames(model);
        }
    } except Exception {
        self.close();
        raise;
    }
}

impl ModelRenderer.upload_frames(model: AnimatedModel) {
    keyframes = pack_model_keyframes(model);
    self.frame_count = keyframes.frames;
    if not keyframes.texels {
        return;
    }
    corners = pack_model_corners(model, keyframes);
    self.firsts = corners.firsts;
    self.counts = corners.counts;
    self.opaque = [
        any([stage.surface == s and not stage.blended for stage in self.stages])
        for s in range(len(model.surfaces))
    ];
    gpu = model_program();
    self.keyframes = upload_float_texture(keyframes.texels, keyframes.width, keyframes.height);
    self.mesh = GpuMesh();
    self.mesh.upload(
        corners.records,
        MODEL_CORNER_STRIDE,
        [
            VertexAttribute(location=gpu.corner, components=4, kind=GL_FLOAT),
            VertexAttribute(location=gpu.quad, components=4, kind=GL_UNSIGNED_BYTE, offset=16),
        ],
    );
}

impl ModelRenderer.draw(
    origin: Vec3,
    yaw: float,
    first: int = 0,
    second: int = 0,
    blend: float = 0.0,
    eye: Vec3 = Vec3(),
    seconds: float = 0.0,
    batched: bool = False,
    illumination: Illumination = Illumination(),
    basis: Basis | None = None,
    fog: FogVolume | None = None,
    fog_image: int = 0,
    forward: Vec3 = Vec3(x=1.0),
    alpha: float = 1.0,
    overlay: ModelRenderer | None = None,
    entity_color: list[float] = MODEL_ENTITY_COLOR,
) {
    if not self.stages {
        return;
    }
    if self.keyframes == 0 {
        self.draw_immediate(
            origin,
            yaw,
            first,
            second,
            blend,
            eye,
            seconds,
            batched,
            illumination,
            basis,
            fog,
            fog_image,
            forward,
            alpha,
            overlay,
            entity_color,
        );
        return;
    }
    if first < 0 or second < 0 or first >= self.frame_count or second >= self.frame_count {
        raise ValueError("Animation frame out of range");
    }
    fading = alpha < 0.999;
    stage_list = self.stages;
    if overlay is not None {
        stage_list = overlay.stages;
        fog = None;
    }
    axes = basis;
    if axes is None {
        cosine = math.cos(yaw);
        sine = math.sin(yaw);
        axes = Basis(forward=Vec3(x=cosine, y=sine), left=Vec3(x=-sine, y=cosine), up=Vec3(z=1.0));
    }
    local_eye = axes.inverse(eye.sub(origin));
    gpu = MODEL_GPU;
    owned = not gpu.active;
    if owned {
        begin_model_pass();
    }
    params = gpu.params;
    struct.pack_into("<ffff", params, 0, axes.forward.x, axes.forward.y, axes.forward.z, origin.x);
    struct.pack_into("<ffff", params, 16, axes.left.x, axes.left.y, axes.left.z, origin.y);
    struct.pack_into("<ffff", params, 32, axes.up.x, axes.up.y, axes.up.z, origin.z);
    struct.pack_into(
        "<ffff", params, 48, float(first), float(second), max(0.0, min(1.0, blend)), 0.0
    );
    light = illumination.ambient;
    struct.pack_into(
        "<ffff", params, 64, light.x, light.y, light.z, 1.0 if illumination.glow else 0.0
    );
    light = illumination.directed;
    struct.pack_into(
        "<ffff",
        params,
        80,
        light.x,
        light.y,
        light.z,
        float(int(max(0.0, min(1.0, alpha)) * 255.0)) / 255.0,
    );
    light = illumination.direction;
    if illumination.model_space {
        struct.pack_into(
            "<ffff",
            params,
            96,
            axes.forward.x * light.x + axes.left.x * light.y + axes.up.x * light.z,
            axes.forward.y * light.x + axes.left.y * light.y + axes.up.y * light.z,
            axes.forward.z * light.x + axes.left.z * light.y + axes.up.z * light.z,
            illumination.rear,
        );
    } else {
        struct.pack_into("<ffff", params, 96, light.x, light.y, light.z, illumination.rear);
    }
    struct.pack_into("<ffff", params, 112, local_eye.x, local_eye.y, local_eye.z, seconds);
    program = gpu.program;
    program.set_vec4s("u_draw", bytes(params));
    rlActiveTextureSlot(i32(1));
    rlEnableTexture(u32(self.keyframes));
    rlActiveTextureSlot(i32(0));
    self.mesh.bind();
    fogged = fog is not None and fog_image != 0;
    for s in range(len(self.counts)) {
        count = self.counts[s];
        if count == 0 {
            continue;
        }
        for stage in stage_list {
            if overlay is None and stage.surface != s {
                continue;
            }
            source = stage.gl_source;
            destination = stage.gl_destination;
            writes = stage.depth_write;
            if fading and not stage.blended {
                source = 770;
                destination = 771;
                writes = False;
            }
            model_cull(gpu, stage.cull);
            model_blend(gpu, source, destination, self.mesh);
            if not writes {
                rlDisableDepthMask();
            }
            if stage.source.depth_equal {
                depth_equal(True);
                rlEnableShader(u32(program.id));
                self.mesh.bind();
            }
            steps = packed_tcmods(stage.source, seconds)
                if stage.source.mods
                else MODEL_PLAIN_STEPS;
            struct.pack_into(
                "<ffff",
                gpu.stage,
                0,
                stage.tc_gen,
                1.0 if illumination.enabled and stage.lit else 0.0,
                1.0 if stage.fullbright else 0.0,
                float(len(steps[0]) // 16),
            );
            program.set_vec4s("u_stage", bytes(gpu.stage));
            program.set_vec4s("u_gen", stage.gen);
            program.set_vec4s("u_color", stage.tint(seconds, entity_color));
            deforms = stage.source.deforms;
            if deforms {
                values = stage.deform_values or packed_deforms(deforms, seconds);
                program.set_int("deformCount", len(values[0]) // 16);
                program.set_vec4s("deformInfo", values[0]);
                program.set_vec4s("deformWave", values[1]);
                program.set_vec4s("deformVector", values[2]);
            } else {
                program.set_int("deformCount", 0);
            }
            if stage.vectors {
                program.set_vec4s("u_tcv", stage.vectors);
            }
            program.set_vec4s("u_tcS", steps[0]);
            program.set_vec4s("u_tcT", steps[1]);
            program.set_vec4s("u_turb", steps[2]);
            rlEnableTexture(
                u32(stage.frames[stage_frame(seconds, stage.frequency, len(stage.frames))])
            );
            self.mesh.draw_vertices(self.firsts[s], count);
            if not writes {
                rlEnableDepthMask();
            }
            if stage.source.depth_equal {
                depth_equal(False);
                rlEnableShader(u32(program.id));
                self.mesh.bind();
            }
        }
        if fogged and self.opaque[s] and fog is not None {
            model_cull(gpu, SHADER_CULL_FRONT);
            model_blend(gpu, 770, 771, self.mesh);
            rlDisableDepthMask();
            self.set_fog(gpu, fog, eye, forward);
            rlEnableTexture(u32(fog_image));
            self.mesh.draw_vertices(self.firsts[s], count);
            rlEnableDepthMask();
        }
    }
    model_cull(gpu, SHADER_CULL_FRONT);
    self.mesh.unbind();
    if owned {
        end_model_pass();
    }
}

impl ModelRenderer.set_fog(gpu: ModelGpu, fog: FogVolume, eye: Vec3, forward: Vec3) {
    scale = 1.0 / (fog.depth * 8.0);
    struct.pack_into(
        "<ffff",
        gpu.fog,
        0,
        forward.x * scale,
        forward.y * scale,
        forward.z * scale,
        -forward.dot(eye) * scale + 1.0 / 512.0,
    );
    struct.pack_into("<ffff", gpu.fog, 16, fog.inward.x, fog.inward.y, fog.inward.z, fog.offset);
    struct.pack_into(
        "<ffff",
        gpu.fog,
        32,
        fog.inward.dot(eye) + fog.offset,
        1.0 if fog.has_surface else 0.0,
        0.0,
        0.0,
    );
    struct.pack_into(
        "<ffff",
        gpu.fog,
        48,
        float(min(255, int(fog.color.x * 255.0))) / 255.0,
        float(min(255, int(fog.color.y * 255.0))) / 255.0,
        float(min(255, int(fog.color.z * 255.0))) / 255.0,
        1.0,
    );
    gpu.program.set_vec4s("u_fog", bytes(gpu.fog));
    struct.pack_into("<ffff", gpu.stage, 0, 0.0, 2.0, 0.0, 0.0);
    gpu.program.set_vec4s("u_stage", bytes(gpu.stage));
    gpu.program.set_vec4s("u_gen", MODEL_NO_GEN);
}

impl ModelRenderer.draw_immediate(
    origin: Vec3,
    yaw: float,
    first: int = 0,
    second: int = 0,
    blend: float = 0.0,
    eye: Vec3 = Vec3(),
    seconds: float = 0.0,
    batched: bool = False,
    illumination: Illumination = Illumination(),
    basis: Basis | None = None,
    fog: FogVolume | None = None,
    fog_image: int = 0,
    forward: Vec3 = Vec3(x=1.0),
    alpha: float = 1.0,
    overlay: ModelRenderer | None = None,
    entity_color: list[float] = MODEL_ENTITY_COLOR,
) {
    if not self.stages {
        return;
    }
    illumination = illumination.at(seconds);
    fading = alpha < 0.999;
    opacity = u8(int(max(0.0, min(1.0, alpha)) * 255.0));
    stage_list = self.stages;
    if overlay is not None {
        stage_list = overlay.stages;
        fog = None;
    }
    cosine = math.cos(yaw);
    sine = math.sin(yaw);
    fx = cosine;
    fy = sine;
    fz = 0.0;
    lx = -sine;
    ly = cosine;
    lz = 0.0;
    ux = 0.0;
    uy = 0.0;
    uz = 1.0;
    if basis is not None {
        fx = basis.forward.x;
        fy = basis.forward.y;
        fz = basis.forward.z;
        lx = basis.left.x;
        ly = basis.left.y;
        lz = basis.left.z;
        ux = basis.up.x;
        uy = basis.up.y;
        uz = basis.up.z;
    }
    view = eye.sub(origin);
    local_eye = Vec3(
        x=view.x * cosine + view.y * sine, y=-view.x * sine + view.y * cosine, z=view.z
    );
    if basis is not None {
        local_eye = basis.inverse(view);
    }
    for s in range(len(self.model.surfaces)) {
        surface = self.model.surfaces[s];
        vertices = pose(surface, first, second, blend);
        pushed = [stage for stage in stage_list if overlay is not None or stage.surface == s];
        inflate = steady_push(pushed[0].source.deforms) if pushed else 0.0;
        if inflate != 0.0 {
            a = frame_normals(surface.frames[first]);
            b = frame_normals(surface.frames[second]);
            if len(a) == len(vertices) and len(b) == len(vertices) {
                fraction = max(0.0, min(1.0, blend));
                vertices = [
                    vertices[i].add(a[i].lerp(b[i], fraction).scale(inflate))
                    for i in range(len(vertices))
                ];
            }
        }
        colors: list[Vec3] = [];
        if illumination.enabled {
            normals = frame_normals(surface.frames[first]);
            next_normals = frame_normals(surface.frames[second]);
            for vertex in range(len(vertices)) {
                color = illumination.ambient.add(illumination.directed.scale(0.5));
                if len(normals) == len(vertices) and len(next_normals) == len(vertices) {
                    n = normals[vertex].lerp(
                        next_normals[vertex], max(0.0, min(1.0, blend))
                    ).normalized();
                    normal = Vec3(
                        x=n.x * fx + n.y * lx + n.z * ux,
                        y=n.x * fy + n.y * ly + n.z * uy,
                        z=n.x * fz + n.y * lz + n.z * uz,
                    );
                    color = illumination.shade(n if illumination.model_space else normal);
                }
                colors.append(color);
            }
        }
        for stage in stage_list {
            if overlay is None and stage.surface != s {
                continue;
            }
            source = stage.gl_source;
            destination = stage.gl_destination;
            writes = stage.depth_write;
            if fading and not stage.blended {
                source = 770;
                destination = 771;
                writes = False;
            }
            lit = illumination.enabled and stage.lit;
            rlDrawRenderBatchActive();
            if stage.cull == SHADER_CULL_NONE {
                rlDisableBackfaceCulling();
            } elif stage.cull == SHADER_CULL_BACK {
                rlSetCullFace(i32(0));
            }
            rlSetBlendFactors(i32(source), i32(destination), i32(32774));
            BeginBlendMode(i32(6));
            if not writes {
                rlDisableDepthMask();
            }
            if stage.source.depth_equal {
                depth_equal(True);
            }
            rlSetTexture(
                u32(stage.frames[stage_frame(seconds, stage.frequency, len(stage.frames))])
            );
            rlBegin(i32(4));
            shade = struct.unpack("<ffff", stage.tint(seconds, entity_color));
            rlColor4ub(
                u8(int(shade[0] * 255.0)),
                u8(int(shade[1] * 255.0)),
                u8(int(shade[2] * 255.0)),
                u8(int(shade[3] * float(int(opacity)))),
            );
            for triangle in range(len(surface.indices) // 3) {
                for corner in [0, 2, 1] {
                    index = triangle * 3 + corner;
                    v = vertices[surface.indices[index]];
                    if lit {
                        color = colors[surface.indices[index]];
                        rlColor4ub(
                            u8(int(min(255.0, max(0.0, color.x * 255.0)))),
                            u8(int(min(255.0, max(0.0, color.y * 255.0)))),
                            u8(int(min(255.0, max(0.0, color.z * 255.0)))),
                            u8(int(shade[3] * float(int(opacity)))),
                        );
                    }
                    u = surface.uv[index * 2];
                    t = surface.uv[index * 2 + 1];
                    if stage.environment {
                        vertex = surface.indices[index];
                        a = frame_normals(surface.frames[first]);
                        b = frame_normals(surface.frames[second]);
                        if len(a) != len(vertices) or len(b) != len(vertices) {
                            raise ValueError("Environment mapping needs model normals");
                        }
                        normal = a[vertex].lerp(b[vertex], max(0.0, min(1.0, blend))).normalized();
                        viewer = local_eye.sub(v).normalized();
                        reflection = normal.scale(2.0 * normal.dot(viewer)).sub(viewer);
                        u = 0.5 + reflection.y * 0.5;
                        t = 0.5 - reflection.z * 0.5;
                    }
                    moved = apply_tcmods(stage.source, u, t, v, seconds);
                    rlTexCoord2f(f32(moved[0]), f32(moved[1]));
                    rlVertex3f(
                        f32(origin.x + v.x * fx + v.y * lx + v.z * ux),
                        f32(origin.y + v.x * fy + v.y * ly + v.z * uy),
                        f32(origin.z + v.x * fz + v.y * lz + v.z * uz),
                    );
                }
            }
            rlEnd();
            rlDrawRenderBatchActive();
            if stage.cull == SHADER_CULL_NONE {
                rlEnableBackfaceCulling();
            } elif stage.cull == SHADER_CULL_BACK {
                rlSetCullFace(i32(1));
            }
            if not writes {
                rlEnableDepthMask();
            }
            if stage.source.depth_equal {
                depth_equal(False);
            }
            if stage.blended or fading or not batched {
                EndBlendMode();
            }
        }
        if fog is not None
            and fog_image != 0
            and any([stage.surface == s and not stage.blended for stage in self.stages])
        {
            rlDrawRenderBatchActive();
            BeginBlendMode(i32(0));
            rlDisableDepthMask();
            rlSetTexture(u32(fog_image));
            rlBegin(i32(4));
            rlColor4ub(
                u8(min(255, int(fog.color.x * 255.0))),
                u8(min(255, int(fog.color.y * 255.0))),
                u8(min(255, int(fog.color.z * 255.0))),
                u8(255),
            );
            for triangle in range(len(surface.indices) // 3) {
                for corner in [0, 2, 1] {
                    v = vertices[surface.indices[triangle * 3 + corner]];
                    point = Vec3(
                        x=origin.x + v.x * fx + v.y * lx + v.z * ux,
                        y=origin.y + v.x * fy + v.y * ly + v.z * uy,
                        z=origin.z + v.x * fz + v.y * lz + v.z * uz,
                    );
                    st = fog_coords(fog, point, eye, forward);
                    rlTexCoord2f(f32(st[0]), f32(st[1]));
                    rlVertex3f(f32(point.x), f32(point.y), f32(point.z));
                }
            }
            rlEnd();
            rlDrawRenderBatchActive();
            rlEnableDepthMask();
            EndBlendMode();
        }
    }
    rlSetTexture(u32(0));
}

impl ModelRenderer.close {
    if self.textures {
        rlDrawRenderBatchActive();
    }
    for texture in self.textures {
        rlUnloadTexture(u32(texture));
    }
    self.textures = [];
    self.stages = [];
    self.model = AnimatedModel();
    self.mesh.close();
    if self.keyframes != 0 {
        rlUnloadTexture(u32(self.keyframes));
        self.keyframes = 0;
    }
    self.frame_count = 0;
    self.firsts = [];
    self.counts = [];
    self.opaque = [];
}

impl model_fog(fogs: list[FogVolume], origin: Vec3, radius: float) -> FogVolume | None {
    for fog in fogs {
        if origin.x - radius < fog.maxs.x
            and origin.x + radius > fog.mins.x
            and origin.y - radius < fog.maxs.y
            and origin.y + radius > fog.mins.y
            and origin.z - radius < fog.maxs.z
            and origin.z + radius > fog.mins.z
        {
            return fog;
        }
    }
    return None;
}

impl ModelScene.upload(world: World) {
    self.close();
    try {
        for resource in [world ->:HasModelResource:->][?:ModelResource] {
            if resource.name in self.resources {
                continue;
            }
            drawing = ModelRenderer();
            drawing.upload(resource.model, resource.skins);
            self.resources[resource.name] = drawing;
        }
    } except Exception {
        self.close();
        raise;
    }
}

impl ModelScene.draw(
    world: World,
    eye: Vec3 = Vec3(),
    seconds: float = 0.0,
    culling: bool = False,
    yaw: float = 0.0,
    pitch: float = 0.0,
    fov: float = 72.0,
    aspect: float = 1.7777777778,
    lighting: Lighting = Lighting(),
    fogs: list[FogVolume] = [],
    fog_image: int = 0,
    blend: TickBlend = TickBlend(),
) {
    scene = world spawn GatherModels(seconds=seconds, blend=blend);
    forward = forward_from(yaw, pitch);
    gpu_pass = open_model_pass();
    try {
        self.draw_models(
            scene.draws,
            eye,
            seconds,
            culling,
            yaw,
            pitch,
            fov,
            aspect,
            lighting,
            fogs,
            fog_image,
            forward,
        );
    } finally {
        if gpu_pass {
            end_model_pass();
        } else {
            EndBlendMode();
        }
    }
}

impl ModelScene.draw_models(
    draws: list[ModelDraw],
    eye: Vec3,
    seconds: float,
    culling: bool,
    yaw: float,
    pitch: float,
    fov: float,
    aspect: float,
    lighting: Lighting,
    fogs: list[FogVolume],
    fog_image: int,
    forward: Vec3,
) {
    shared_origin: Vec3 | None = None;
    shared_light = Illumination();
    for draw in draws {
        if draw.resource.name in self.resources {
            renderer = self.resources[draw.resource.name];
            if culling
                and not sphere_in_view(
                    draw.origin.sub(eye), renderer.radius, yaw, pitch, fov, aspect
                )
            {
                continue;
            }
            lit_from = draw.light_origin;
            illumination = shared_light;
            if renderer.model.baked_light {
                illumination = Illumination();
            } elif lit_from is None {
                illumination = lighting.light_model(
                    draw.origin, math.degrees(draw.yaw), draw.light_flags, draw.light
                );
            } elif lit_from is not shared_origin {
                shared_origin = lit_from;
                shared_light = lighting.light_model(
                    lit_from, math.degrees(draw.yaw), draw.light_flags, draw.light
                );
                illumination = shared_light;
            }
            overlay: ModelRenderer | None = None;
            if draw.shader {
                if draw.shader not in self.resources {
                    continue;
                }
                overlay = self.resources[draw.shader];
            }
            renderer.draw(
                draw.origin,
                draw.yaw,
                draw.first,
                draw.second,
                draw.blend,
                eye,
                seconds,
                batched=True,
                overlay=overlay,
                illumination=illumination,
                basis=draw.basis
                    if draw.basis is not None
                    else (
                        model_basis(draw.yaw, draw.pitch, draw.roll)
                            if draw.pitch != 0.0 or draw.roll != 0.0
                            else None
                    ),
                fog=model_fog(fogs, draw.origin, renderer.radius),
                fog_image=fog_image,
                forward=forward,
                entity_color=draw.entity_color or MODEL_ENTITY_COLOR,
            );
        }
    }
}

impl ModelScene.close {
    for name in self.resources.keys() {
        self.resources[name].close();
    }
    self.resources = {};
}

impl sphere_in_view(
    delta: Vec3, radius: float, yaw: float, pitch: float, fov: float, aspect: float
) -> bool {
    forward = forward_from(yaw, pitch);
    right = right_from(yaw);
    up = right.cross(forward);
    depth = delta.dot(forward);
    vertical = math.tan(fov * math.pi / 360.0);
    horizontal = vertical * aspect;
    return depth >= -radius
        and abs(delta.dot(right))
            <= depth * horizontal + radius * math.sqrt(1.0 + horizontal * horizontal)
        and abs(delta.dot(up)) <= depth * vertical + radius * math.sqrt(1.0 + vertical * vertical);
}
