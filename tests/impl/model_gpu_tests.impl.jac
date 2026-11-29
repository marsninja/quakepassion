impl texel_at(texels: bytes, index: int) -> list[float] {
    values = struct.unpack_from("<ffff", texels, index * 16);
    return [float(values[0]), float(values[1]), float(values[2]), float(values[3])];
}

impl corner_at(records: bytes, index: int) -> list[float] {
    values = struct.unpack_from("<ffff", records, index * MODEL_CORNER_STRIDE);
    return [float(values[0]), float(values[1]), float(values[2]), float(values[3])];
}

impl two_surfaces -> AnimatedModel {
    lit = AnimatedSurface(name="lit", indices=[0, 1, 2], uv=[0.0, 0.0, 1.0, 0.0, 0.0, 1.0]);
    for step in range(2) {
        lit.frames.append(
            AnimationFrame(
                vertices=[Vec3(x=float(step)), Vec3(y=1.0), Vec3(z=2.0)],
                normals=[Vec3(z=1.0), Vec3(x=1.0), Vec3(z=-1.0)],
            ),
        );
    }
    plain = AnimatedSurface(
        name="plain",
        indices=[0, 1, 2, 1, 3, 2],
        uv=[0.1, 0.2, 0.3, 0.4, 0.5, 0.6, 0.7, 0.8, 0.9, 1.0, 0.25, 0.75],
    );
    for step in range(2) {
        plain.frames.append(
            AnimationFrame(
                vertices=[Vec3(x=10.0 + float(step)), Vec3(x=11.0), Vec3(x=12.0), Vec3(x=13.0)]
            ),
        );
    }
    return AnimatedModel(surfaces=[lit, plain]);
}

impl quad_at(records: bytes, index: int) -> list[int] {
    values = struct.unpack_from("<BBBB", records, index * MODEL_CORNER_STRIDE + 16);
    return [int(values[0]), int(values[1]), int(values[2]), int(values[3])];
}

impl sprite_surface(deforms: list[Deform]) -> AnimatedSurface {
    surface = AnimatedSurface(
        name="sprites",
        indices=[3, 0, 2, 2, 0, 1, 7, 4, 6, 6, 4, 5],
        uv=[0.25] * 24,
        stages=[ModelStage(texture=Texture(name="sprite"), deforms=deforms)],
    );
    for step in range(2) {
        surface.frames.append(
            AnimationFrame(
                vertices=[
                    Vec3(x=float(step)),
                    Vec3(z=64.0),
                    Vec3(y=8.0, z=64.0),
                    Vec3(y=8.0),
                    Vec3(x=50.0),
                    Vec3(x=50.0, z=64.0),
                    Vec3(x=50.0, y=8.0, z=64.0),
                    Vec3(x=50.0, y=8.0),
                ],
                normals=[Vec3(x=1.0)] * 8,
            ),
        );
    }
    return surface;
}
