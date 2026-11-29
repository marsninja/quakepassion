impl near(a: Vec3, b: Vec3, slack: float = 0.001) -> bool {
    return a.sub(b).length() < slack;
}

impl piece(name: str, at: Vec3, frames: int, tags: list[list[ModelTag]] = []) -> AnimatedModel {
    surface = AnimatedSurface(name=name, indices=[0, 1, 2], uv=[0.0, 0.0, 1.0, 0.0, 0.0, 1.0]);
    for frame in range(frames) {
        lift = Vec3(z=float(frame));
        surface.frames.append(
            AnimationFrame(
                vertices=[
                    at.add(lift),
                    at.add(lift).add(Vec3(x=1.0)),
                    at.add(lift).add(Vec3(y=1.0)),
                ],
            ),
        );
    }
    return AnimatedModel(surfaces=[surface], tags=[TagFrame(tags=each) for each in tags]);
}

impl tag(name: str, at: Vec3, turned: bool = False) -> ModelTag {
    axes = [Vec3(y=1.0), Vec3(x=-1.0), Vec3(z=1.0)]
        if turned
        else [Vec3(x=1.0), Vec3(y=1.0), Vec3(z=1.0)];
    return ModelTag(name=name, origin=at, axes=axes);
}
