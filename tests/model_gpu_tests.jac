import struct;

def texel_at(texels: bytes, index: int) -> list[float];

def corner_at(records: bytes, index: int) -> list[float];
def two_surfaces -> AnimatedModel;

test "keyframes lay surfaces' frames out one after another" {
    keyframes = pack_model_keyframes(two_surfaces());
    assert keyframes.bases == [0, 6];
    assert keyframes.vertices == [3, 4];
    assert keyframes.frames == 2;
    assert keyframes.width == 14 and keyframes.height == 1;
    assert texel_at(keyframes.texels, 3)[0] == 1.0;
    assert texel_at(keyframes.texels, 6 + 4)[0] == 11.0;
    assert texel_at(keyframes.texels, 6)[3] == -1.0;
    assert texel_at(keyframes.texels, 0)[3] >= 0.0;
}

test "keyframes wrap into rows of the texture width" {
    surface = AnimatedSurface(indices=[0, 1, 2], uv=[0.0] * 6);
    for step in range(3) {
        surface.frames.append(
            AnimationFrame(vertices=[Vec3(x=float(step * 2000 + i)) for i in range(2000)])
        );
    }
    keyframes = pack_model_keyframes(AnimatedModel(surfaces=[surface]));
    assert keyframes.width == MODEL_FRAME_ROW;
    assert keyframes.height == 2;
    assert len(keyframes.texels) == MODEL_FRAME_ROW * 2 * 16;
    assert texel_at(keyframes.texels, 5999)[0] == 5999.0;
}

test "corners keep the reversed winding and point at frame 0" {
    model = two_surfaces();
    keyframes = pack_model_keyframes(model);
    corners = pack_model_corners(model, keyframes);
    assert corners.firsts == [0, 3];
    assert corners.counts == [3, 6];
    assert [corner_at(corners.records, i)[0] for i in range(3)] == [0.0, 2.0, 1.0];
    second = corner_at(corners.records, 4);
    assert second[0] == 6.0 + 2.0 and second[1] == 4.0;
    assert abs(second[2] - 0.5) < 0.00001 and abs(second[3] - 0.6) < 0.00001;
    assert [corner_at(corners.records, 6 + i)[0] for i in range(3)] == [7.0, 8.0, 9.0];
}

test "shader-only surfaces take no GPU keyframes" {
    keyframes = pack_model_keyframes(AnimatedModel(surfaces=[AnimatedSurface(name="shell")]));
    assert keyframes.texels == b"" and keyframes.frames == 0;
}

test "normals survive the octahedral packing" {
    for n in [
        Vec3(z=1.0),
        Vec3(z=-1.0),
        Vec3(x=1.0),
        Vec3(x=-0.6, y=0.0, z=-0.8),
        Vec3(x=0.48, y=-0.6, z=0.64),
    ] {
        code = model_normal_code(n);
        assert code >= 0.0 and code < 16777216.0 and float(int(code)) == code;
        back = model_normal_decode(code);
        assert back.sub(n).length() < 0.002;
    }
}

test "instanced cube corners wind counter-clockwise seen from outside" {
    corners = unit_cube_corners();
    assert len(corners) == 36 * 3;
    for triangle in range(12) {
        p = [
            Vec3(
                x=corners[(triangle * 3 + k) * 3],
                y=corners[(triangle * 3 + k) * 3 + 1],
                z=corners[(triangle * 3 + k) * 3 + 2],
            )
            for k in range(3)
        ];
        normal = p[1].sub(p[0]).cross(p[2].sub(p[0]));
        middle = p[0].add(p[1]).add(p[2]).scale(1.0 / 3.0);
        assert normal.dot(middle) > 0.0;
        for point in p {
            assert abs(point.x) == 0.5 and abs(point.y) == 0.5 and abs(point.z) == 0.5;
        }
    }
}

def quad_at(records: bytes, index: int) -> list[int];
def sprite_surface(deforms: list[Deform]) -> AnimatedSurface;

test "autosprite surfaces are stamped quad by quad and carry their corner numbers" {
    surface = sprite_surface([Deform(kind="autosprite")]);
    assert surface_sprite(surface) == "autosprite";
    model = AnimatedModel(surfaces=[surface]);
    corners = pack_model_corners(model, pack_model_keyframes(model));
    assert corners.counts == [12] and len(corners.records) == 12 * MODEL_CORNER_STRIDE;
    assert [corner_at(corners.records, i)[0] for i in range(6)] == [0.0, 3.0, 1.0, 3.0, 2.0, 1.0];
    assert [corner_at(corners.records, 6 + i)[0] for i in range(6)] == [
        4.0, 7.0, 5.0, 7.0, 6.0, 5.0,
    ];
    assert [quad_at(corners.records, i)[0] for i in range(6)] == [0, 3, 1, 3, 2, 1];
    assert all([
        quad_at(corners.records, i)[3] == 1 and corner_at(corners.records, i)[1] == 8.0
        for i in range(12)
    ]);
}

test "autosprite2 surfaces keep their triangles and carry each vertex's short edge" {
    surface = sprite_surface([Deform(kind="autosprite2"), Deform(kind="wave", spread=0.01)]);
    assert surface_sprite(surface) == "autosprite2";
    model = AnimatedModel(surfaces=[surface]);
    corners = pack_model_corners(model, pack_model_keyframes(model));
    assert [corner_at(corners.records, i)[0] for i in range(3)] == [3.0, 2.0, 0.0];
    assert quad_at(corners.records, 0)[:2] == [3, 0] and quad_at(corners.records, 1)[:2] == [2, 1];
    codes = sorted([quad_at(corners.records, i)[2] for i in [0, 1, 2, 4]]);
    assert codes == [1, 2, 3, 4];
    assert corner_at(corners.records, 0)[2] == 0.25;
}

test "surfaces that are not quads, or have no sprite deform, are left alone" {
    plain = sprite_surface([Deform(kind="wave", spread=0.01)]);
    assert surface_sprite(plain) == "";
    model = AnimatedModel(surfaces=[plain]);
    corners = pack_model_corners(model, pack_model_keyframes(model));
    assert all([quad_at(corners.records, i) == [0, 0, 0, 0] for i in range(12)]);
    odd = sprite_surface([Deform(kind="autosprite")]);
    odd.indices = odd.indices[:9];
    assert surface_sprite(odd) == "";
    assert surface_sprite(two_surfaces().surfaces[0]) == "";
}

test "a shell's standing wave is its steady push along the normals" {
    quad = [Deform(kind="wave", spread=0.01, wave=ShaderWave(func="sin", base=3.0))];
    assert steady_push(quad) == 3.0;
    flag = [
        Deform(
            kind="wave",
            spread=0.01,
            wave=ShaderWave(func="sin", base=4.0, amplitude=3.0, frequency=0.3),
        ),
        Deform(kind="normal"),
    ];
    assert steady_push(flag) == 0.0 and steady_push([]) == 0.0;
}
