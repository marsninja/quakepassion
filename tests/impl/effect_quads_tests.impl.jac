impl quad(queue: EffectQuads, texture: int, blend: int, x: float) {
    queue.add(
        texture,
        blend,
        Vec3(x=x, y=2.0, z=3.0),
        Vec3(),
        Vec3(z=1.0),
        -1.0,
        -2.0,
        3.0,
        4.0,
        0.0,
        1.0,
        1.0,
        0.0,
        255,
        128,
        0,
        64,
        0.5,
    );
}
