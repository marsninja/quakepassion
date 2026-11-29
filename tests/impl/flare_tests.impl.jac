impl PlainLens.place(point: Vec3) -> FlarePlace {
    delta = point.sub(self.eye);
    if delta.x <= 1.0 or abs(delta.y) >= delta.x or abs(delta.z) >= delta.x * 0.5625 {
        return FlarePlace();
    }
    return FlarePlace(
        on_screen=True, x=-delta.y / delta.x, y=delta.z / (delta.x * 0.5625), depth=delta.x
    );
}

impl PlainLens.scene_depth(spot: FlarePlace) -> float {
    return self.scene;
}

impl lamp_world -> World {
    world = World();
    seed_flares(
        world,
        [
            FlareSurface(
                face=7,
                origin=Vec3(x=200.0),
                color=Vec3(x=1.0, y=0.5, z=0.25),
                normal=Vec3(x=-1.0),
                fog=3,
            ),
        ],
    );
    return world;
}

impl watch(
    world: World,
    frame: int,
    now: float,
    shown: dict[int, bool],
    eye: Vec3 = Vec3(),
    scene: float = 100000.0,
    portal: bool = False,
) -> WatchFlares {
    return world spawn WatchFlares(
        lens=PlainLens(eye=eye, scene=scene),
        eye=eye,
        shown=shown,
        frame=frame,
        now=now,
        fade_rate=7.0,
        portal=portal,
    );
}

impl perspective_lens(back: float) -> ViewLens {
    near = 4.0;
    far = 4096.0;
    projection = Matrix(
        m0=f32(1.0),
        m4=f32(0.0),
        m8=f32(0.0),
        m12=f32(0.0),
        m1=f32(0.0),
        m5=f32(1.0),
        m9=f32(0.0),
        m13=f32(0.0),
        m2=f32(0.0),
        m6=f32(0.0),
        m10=f32(-(far + near) / (far - near)),
        m14=f32(-2.0 * far * near / (far - near)),
        m3=f32(0.0),
        m7=f32(0.0),
        m11=f32(-1.0),
        m15=f32(0.0),
    );
    modelview = Matrix(
        m0=f32(1.0),
        m4=f32(0.0),
        m8=f32(0.0),
        m12=f32(0.0),
        m1=f32(0.0),
        m5=f32(1.0),
        m9=f32(0.0),
        m13=f32(0.0),
        m2=f32(0.0),
        m6=f32(0.0),
        m10=f32(1.0),
        m14=f32(-back),
        m3=f32(0.0),
        m7=f32(0.0),
        m11=f32(0.0),
        m15=f32(1.0),
    );
    combined = Matrix(
        m0=f32(1.0),
        m4=f32(0.0),
        m8=f32(0.0),
        m12=f32(0.0),
        m1=f32(0.0),
        m5=f32(1.0),
        m9=f32(0.0),
        m13=f32(0.0),
        m2=f32(0.0),
        m6=f32(0.0),
        m10=projection.m10,
        m14=f32(float(projection.m14) - back * float(projection.m10)),
        m3=f32(0.0),
        m7=f32(0.0),
        m11=f32(-1.0),
        m15=f32(back),
    );
    return ViewLens(combined=combined, modelview=modelview, projection=projection);
}
