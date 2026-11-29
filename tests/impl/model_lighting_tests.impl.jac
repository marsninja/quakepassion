impl floor_source(tiled: bool = False, channels: int = 1) -> BspLightPoint {
    face = Face(
        texinfo=TexInfo(s=Vec3(x=1.0), t=Vec3(y=1.0), soff=0.0, toff=0.0, texture=0, flags=0),
        tiled=tiled,
        light_offset=0,
        light_width=3,
        light_height=3,
        styles=[0, 2],
    );
    layer = [10, 20, 30, 40, 50, 60, 70, 80, 90];
    second = [100, 100, 100, 100, 100, 100, 100, 100, 100];
    data: list[int] = [];
    for value in layer + second {
        data.extend([value] * channels if channels == 3 else [value]);
    }
    if channels == 3 {
        for i in range(9) {
            data[i * 3 + 1] = layer[i] // 2;
            data[i * 3 + 2] = 0;
        }
    }
    split = Split(normal=Vec3(z=1.0), distance=0.0, first_face=0, face_count=1);
    box = AABB(mins=Vec3(), maxs=Vec3());
    split +>:Front:+> BspArea(name="air", bounds=box, index=0);
    split +>:Back:+> BspArea(name="solid", bounds=box, index=1);
    return BspLightPoint(faces=[face], lightmaps=bytes(data), channels=channels, head=split);
}

impl solid_bake(width: int, height: int, shade: int) -> ItemFaceBake {
    pixels = bytearray(width * height * 4);
    for i in range(width * height) {
        pixels[i * 4] = shade;
        pixels[i * 4 + 3] = 255;
    }
    return ItemFaceBake(
        face=Face(),
        width=width,
        height=height,
        pixels=pixels,
        first_s=0,
        first_t=0,
        texture_width=width,
        texture_height=height,
    );
}
