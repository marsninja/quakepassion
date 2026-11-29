impl shows(level: Level, index: int, feature: str) -> bool {
    face = level.bsp.faces[index];
    t = face.texture;
    name = level.bsp.textures[t].name.lower();
    if feature == "skybox" {
        if len(level.bsp.sky) != 6 or len(face.vertices) < 3 {
            return False;
        }
        return "sky" in name or (face.texinfo is not None and (face.texinfo.flags & 4) != 0);
    }
    if face.hidden or len(face.vertices) < 3 {
        return False;
    }
    if feature == "liquid" {
        return face.warp and face.opacity >= 1.0;
    }
    if feature == "flowing" {
        return face.warp and face.flowing;
    }
    if feature == "translucent" {
        return face.opacity < 1.0;
    }
    if feature == "sky" {
        return name.startswith("sky");
    }
    if feature == "animated" {
        return name.startswith("+");
    }
    if feature == "style" {
        return any([style > 0 and style < 12 for style in face.styles]);
    }
    stages = level.surface_stages[t] if t in level.surface_stages else [];
    deforms = level.surface_deforms[t] if t in level.surface_deforms else [];
    if feature == "scroll" {
        return any([len(stage.mods) > 0 for stage in stages]);
    }
    if feature == "pulse" {
        return any([stage.rgb == "wave" for stage in stages]);
    }
    if feature == "sprite" {
        return any([deform.kind in ["autosprite", "autosprite2"] for deform in deforms]);
    }
    if feature == "wave" {
        return any([deform.kind in ["wave", "bulge", "move"] for deform in deforms]);
    }
    if feature == "chrome" {
        return any([stage.environment for stage in stages]);
    }
    if feature == "equal" {
        return any([stage.depth_equal for stage in stages])
            and any([stage.alpha_test > 0 for stage in stages]);
    }
    return False;
}

impl vantage(level: Level, middle: Vec3, facing: Vec3) -> Vec3 | None {
    for reach in [64.0, 96.0, 160.0, 32.0, 240.0] {
        for lift in [16.0, 0.0, 48.0, -16.0] {
            eye = middle.add(facing.scale(reach)).add(Vec3(z=lift));
            if abs(facing.z) > 0.9 {
                eye = eye.add(Vec3(x=reach * 0.8));
            }
            if level.collision.trace_point(eye, eye).start_solid {
                continue;
            }
            if level.collision.trace_point(eye, middle.add(facing.scale(2.0))).fraction > 0.95 {
                return eye;
            }
        }
    }
    return None;
}
