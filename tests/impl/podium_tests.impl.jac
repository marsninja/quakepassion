impl body_model(name: str) -> PlayerRig {
    rows: list[list[float]] = [];
    for i in range(25) {
        rows.append([float(i * 40), 40.0 if i == ANIM_TORSO_GESTURE else 1.0, 0.0, 18.0]);
    }
    part = ModelResource(name=name, model=AnimatedModel(), skins=[]);
    return dress_rig(rig_clips(rows), part, part, part);
}
