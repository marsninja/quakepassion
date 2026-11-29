impl is_sprite(path: str) -> bool {
    low = path.lower();
    return low.endswith(".spr") or low.endswith(".sp2");
}

impl class_sprite(game: str, classname: str) -> str {
    if game == "q1" and classname == "air_bubbles" {
        return "progs/s_bubble.spr";
    }
    return "";
}

impl EntityLook.key -> str {
    return self.game + ":" + self.path + "#" + str(self.skin);
}

impl EntityLook.sprite -> bool {
    return is_sprite(self.path);
}

impl PreviewLook.skinned -> bool {
    return self.picture != ""
        or (self.model is not None and len([name for name in self.pictures if name != ""]) > 0);
}

impl sprite_corners(at: Vec3, right: Vec3, up: Vec3, wide: float, tall: float) -> list[Vec3] {
    across = right.scale(wide * 0.5);
    above = up.scale(tall * 0.5);
    return [
        at.sub(across).add(above),
        at.add(across).add(above),
        at.add(across).sub(above),
        at.sub(across).sub(above),
    ];
}

impl stood_at(point: Vec3, at: Vec3, cosine: float, sine: float) -> Vec3 {
    return Vec3(
        x=at.x + point.x * cosine - point.y * sine,
        y=at.y + point.x * sine + point.y * cosine,
        z=at.z + point.z,
    );
}

impl frame_shown(wanted: int, count: int) -> int {
    return max(0, min(wanted, count - 1));
}
