import math;
import struct;
def floor_source(tiled: bool = False, channels: int = 1) -> BspLightPoint;

test "R_LightPoint finds the lightmap sample straight below and sums its styles" {
    source = floor_source();
    spot = source.trace(Vec3(x=20.0, y=5.0, z=40.0));
    assert spot.face == 0 and spot.sample == 1;
    light = source.light(Vec3(x=20.0, y=5.0, z=40.0), {0: 1.0, 2: 0.5});
    assert light is not None and light.x == 20.0 + 50.0;
    assert source.trace(Vec3(x=32.0, y=32.0, z=8.0)).sample == 8;
    assert source.light(Vec3(x=33.0, y=5.0, z=8.0), {}) is None;
    assert source.light(Vec3(x=20.0, y=5.0, z=-4.0), {}) is None;
    assert floor_source(True).light(Vec3(x=20.0, y=5.0, z=40.0), {}) is None;
}

test "Q1 models take R_AliasSetupLighting's clamped ambient and shade light" {
    lighting = Lighting(game="q1", point=floor_source(), styles={0: 1.0, 2: 0.0});
    scale = 2.0 / 255.0;
    lit = lighting.light_model(Vec3(x=5.0, y=40.0 - 8.0, z=30.0));
    assert lit.enabled and abs(lit.ambient.x - 70.0 * scale) < 0.00001;
    assert abs(lit.directed.x - 70.0 * scale) < 0.00001;
    assert lit.direction.x == 1.0 and lit.rear == 0.0 and not lit.model_space;
    assert lit.shade(Vec3(x=-1.0)).x == lit.ambient.x;
    lighting.styles = {0: 1.0, 2: 2.0};
    held = ModelLight();
    bright = lighting.light_model(Vec3(x=5.0, y=40.0 - 8.0, z=30.0), held=held);
    assert abs(bright.ambient.x - 128.0 * scale) < 0.00001;
    assert abs(bright.directed.x - 64.0 * scale) < 0.00001;
    assert lighting.light_model(Vec3(x=5.0, y=40.0 - 8.0, z=30.0), held=held) is bright;
    assert lighting.light_model(Vec3(x=5.0, y=40.0 - 9.0, z=30.0), held=held) is not bright;
    moved = held.result;
    lighting.set_dynamic([]);
    assert lighting.light_model(Vec3(x=5.0, y=40.0 - 9.0, z=30.0), held=held) is not moved;
    lighting.styles = {0: 0.0, 2: 0.0};
    dark = lighting.light_model(Vec3(x=5.0, y=5.0, z=30.0));
    assert abs(dark.ambient.x - 5.0 * scale) < 0.00001 and dark.directed.x == 0.0;
    gun = lighting.light_model(Vec3(x=5.0, y=5.0, z=30.0), 0.0, MODEL_LIGHT_VIEW);
    assert abs(gun.ambient.x - 24.0 * scale) < 0.00001
        and abs(gun.directed.x - 24.0 * scale) < 0.00001;
    lighting.set_dynamic([
        FlashLight(
            origin=Vec3(x=5.0, y=5.0, z=130.0), color=Vec3(x=1.0, y=1.0, z=1.0), radius=150.0
        ),
    ]);
    flashed = lighting.light_model(Vec3(x=5.0, y=5.0, z=30.0));
    assert abs(flashed.ambient.x - 50.0 * scale) < 0.00001 and flashed.directed.x == 0.0;
    unlit = Lighting(game="q1", point=BspLightPoint()).light_model(Vec3());
    assert abs(unlit.ambient.x - 128.0 * scale) < 0.00001
        and abs(unlit.directed.x - 64.0 * scale) < 0.00001;
}

test "Q2 models take coloured light, render flags and shadedots by yaw" {
    lighting = Lighting(game="q2", point=floor_source(channels=3), styles={0: 1.0, 2: 0.0});
    at = Vec3(x=20.0, y=5.0, z=40.0);
    lit = lighting.light_model(at);
    assert abs(lit.ambient.x - 40.0 / 255.0) < 0.00001
        and abs(lit.ambient.y - 20.0 / 255.0) < 0.00001;
    assert lit.ambient.z == 0.0 and lit.directed.x == lit.ambient.x;
    assert lit.rear == QUAKE2_SHADE_REAR and lit.model_space;
    assert abs(lit.direction.x - math.sqrt(0.5)) < 0.00001
        and abs(lit.direction.z - math.sqrt(0.5)) < 0.00001;
    turned = lighting.light_model(at, 30.0);
    assert abs(turned.direction.y - math.sin(-math.pi / 8.0) / math.sqrt(2.0)) < 0.00001;
    back = lighting.light_model(at, -30.0);
    assert abs(back.direction.y - math.sin(-15.0 * math.pi / 8.0) / math.sqrt(2.0)) < 0.00001;
    assert abs(lit.shade(lit.direction).x - 2.0 * lit.ambient.x) < 0.00001;
    assert abs(lit.shade(lit.direction.scale(-1.0)).x - lit.ambient.x * (1.0 - 13.0 / 44.0))
        < 0.00001;
    assert lighting.light_model(at, 0.0, MODEL_LIGHT_FULLBRIGHT).ambient.x == 2.0;
    lighting.styles = {0: 0.0, 2: 0.0};
    assert lighting.light_model(at).ambient.x == 0.0;
    assert abs(lighting.light_model(at, 0.0, MODEL_LIGHT_MINLIGHT).ambient.y - 0.2) < 0.00001;
    assert abs(lighting.light_model(at, 0.0, MODEL_LIGHT_VIEW).ambient.z - 0.2) < 0.00001;
    lighting.styles = {0: 0.0, 2: 1.0};
    base = lighting.light_model(at).ambient.x / 2.0;
    glowing = lighting.light_model(at, 0.0, MODEL_LIGHT_GLOW);
    assert glowing.glow and not lighting.light_model(at).glow;
    peak = glowing.at(math.pi / 14.0).ambient.x / 2.0;
    trough = glowing.at(3.0 * math.pi / 14.0).ambient.x / 2.0;
    assert abs(peak - (base + 0.1)) < 0.00001
        and abs(trough - max(base * 0.8, base - 0.1)) < 0.00001;
    lighting.set_dynamic([
        FlashLight(origin=at.add(Vec3(z=72.0)), color=Vec3(x=1.0), radius=200.0),
    ]);
    flashed = lighting.light_model(at);
    assert abs(flashed.ambient.x / 2.0 - (base + 128.0 / 256.0)) < 0.00001;
    assert abs(flashed.ambient.y / 2.0 - base) < 0.00001;
}

test "Q3 dynamic lights add directed light and turn it toward them" {
    import from engine.world.lighting { load_light_grid }
    data: list[int] = [];
    for spot in range(8) {
        data.extend([20, 20, 20, 40, 40, 40, 0, 0]);
    }
    grid = load_light_grid(bytes(data), Vec3(), Vec3(x=64.0, y=64.0, z=128.0));
    lighting = Lighting(grid=grid);
    point = Vec3(x=32.0, y=32.0, z=64.0);
    plain = lighting.sample(point);
    lighting.set_dynamic([
        FlashLight(origin=point.add(Vec3(x=64.0)), color=Vec3(x=1.0), radius=300.0),
    ]);
    flashed = lighting.sample(point);
    assert abs((flashed.directed.x - plain.directed.x) * 255.0 - 16.0 * 90000.0 / 4096.0) < 0.01;
    assert flashed.directed.y == plain.directed.y and flashed.ambient.x == plain.ambient.x;
    assert flashed.direction.x > 0.5;
    assert lighting.sample(point, False).directed.x == plain.directed.x;
}

test "MDL and MD2 frames carry their anorms vertex normals" {
    header = b"IDPO"
        + struct.pack(
            "<i10f8if",
            6,
            1.0,
            1.0,
            1.0,
            0.0,
            0.0,
            0.0,
            1.0,
            0.0,
            0.0,
            0.0,
            1,
            2,
            1,
            3,
            1,
            1,
            0,
            0,
            1.0,
        );
    skins = struct.pack("<i", 0) + bytes([7, 230]);
    coords = struct.pack("<9i", 0, 0, 0, 0, 1, 0, 0, 1, 0);
    triangle = struct.pack("<4i", 1, 0, 1, 2);
    frame = struct.pack("<i", 0)
        + bytes(8)
        + b"idle"
        + bytes(12)
        + bytes([0, 0, 0, 5, 2, 0, 0, 161, 0, 2, 0, 6]);
    palette = bytes([(i * 3 + c) % 256 for i in range(256) for c in range(3)]);
    model = parse_mdl(header + skins + coords + triangle + frame, palette);
    normals = frame_normals(model.surfaces[0].frames[0]);
    assert len(normals) == 3
        and normals[0].x == quake_vertex_normal(5).x
        and normals[1].z == quake_vertex_normal(161).z;
    assert abs(normals[2].length() - 1.0) < 0.001;
    skin = model.surfaces[0].embedded_skins[0];
    assert skin.fullbright and skin.pixels[3] == 255 and skin.pixels[7] == 0;
    assert skin.pixels[4] == 230 * 3 % 256;
    md2 = b"IDP2"
        + struct.pack("<16i", 8, 8, 8, 52, 1, 3, 3, 1, 0, 1, 68, 132, 144, 156, 208, 208)
        + b"skin.pcx"
        + bytes(56)
        + struct.pack("<6h", 0, 0, 7, 0, 0, 7)
        + struct.pack("<6H", 0, 1, 2, 2, 0, 1)
        + struct.pack("<6f", 1.0, 1.0, 1.0, 0.0, 0.0, 0.0)
        + b"first"
        + bytes(11)
        + bytes([0, 0, 0, 9, 2, 0, 0, 20, 0, 2, 0, 200]);
    frames = parse_md2(md2).surfaces[0].frames;
    assert frames[0].normal_indices == bytes([9, 20, 200]) and not frames[0].normals;
    md2_normals = frame_normals(frames[0]);
    assert md2_normals[0].y == quake_vertex_normal(9).y
        and md2_normals[1].x == quake_vertex_normal(20).x;
    assert md2_normals[2].length() == 0.0;
}

test "Q1 brush pickups bake their own lightmaps between samples" {
    bsp = Bsp(lighting=bytes([0, 64, 128, 192, 0, 64, 128, 192]));
    face = Face(light_offset=0, light_width=2, light_height=2, light_s=0, light_t=0, styles=[0, 1]);
    assert abs(item_light_at(bsp, face, 8.0, 0.0) - 2.0 * 32.0 * 264.0 / 256.0) < 0.001;
    assert abs(item_light_at(bsp, face, 40.0, 40.0) - 2.0 * 192.0 * 264.0 / 256.0) < 0.001;
    assert item_light_at(bsp, Face(), 0.0, 0.0) == 0.0;
}

def:priv solid_bake(width: int, height: int, shade: int) -> ItemFaceBake;

test "a brush pickup's baked faces share one skin, bordered and apart" {
    bakes = [solid_bake(16, 8, 10), solid_bake(24, 16, 20), solid_bake(8, 8, 30)];
    atlas = pack_item_faces(bakes);
    border = ITEM_BAKE_BORDER;
    for i in range(len(bakes)) {
        a = bakes[i];
        assert a.x >= border and a.y >= border;
        assert a.x + a.width + border <= atlas.width and a.y + a.height + border <= atlas.height;
        for j in range(i + 1, len(bakes)) {
            b = bakes[j];
            apart = a.x + a.width + border <= b.x - border
                or b.x + b.width + border <= a.x - border
                or a.y + a.height + border <= b.y - border
                or b.y + b.height + border <= a.y - border;
            assert apart;
        }
    }
    for bake in bakes {
        shade = bake.pixels[0];
        for (x, y) in [
            (bake.x - border, bake.y - border),
            (bake.x + bake.width, bake.y + bake.height - 1),
            (bake.x, bake.y),
        ] {
            assert atlas.pixels[(y * atlas.width + x) * 4] == shade;
        }
    }
}
