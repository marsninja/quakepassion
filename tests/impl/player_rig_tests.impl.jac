impl tag(name: str, origin: Vec3) -> ModelTag {
    return ModelTag(name=name, origin=origin, axes=[Vec3(x=1.0), Vec3(y=1.0), Vec3(z=1.0)]);
}

impl part(name: str, tags: list[ModelTag], frames: int = 200) -> ModelResource {
    model = AnimatedModel();
    for i in range(frames) {
        model.tags.append(TagFrame(tags=tags));
    }
    return ModelResource(name=name, model=model, skins=[]);
}

impl sarge -> PlayerRig {
    return dress_rig(
        rig_clips(SARGE_ROWS),
        part("lower", [tag("tag_torso", Vec3(z=10.0))]),
        part("upper", [tag("tag_head", Vec3(z=20.0)), tag("tag_weapon", Vec3(x=8.0, z=5.0))]),
        part("head", [], 1),
    );
}

impl pose(
    rig: PlayerRig,
    seconds: float,
    step: float = 0.01,
    wish: Vec3 = Vec3(),
    velocity: Vec3 = Vec3(),
    grounded: bool = True,
    shots: int = -1,
    alive: bool = True,
    ready: bool = True,
    switching: str = "",
) -> list[str] {
    sounds: list[str] = [];
    for tick in range(int(seconds / step + 0.5)) {
        walker_result = rig spawn PoseRig(
            dt=step,
            wish=wish,
            velocity=velocity,
            grounded=grounded,
            shots=shots,
            alive=alive,
            ready=ready,
            switching=switching,
        );
        sounds.extend(walker_result.sounds);
    }
    return sounds;
}
