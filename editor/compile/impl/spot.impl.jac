impl mangle_aim(words: str) -> Vec3 | None {
    numbers: list[float] = [];
    for word in words.split() {
        try {
            numbers.append(float(word));
        } except ValueError {
            return None;
        }
    }
    if len(numbers) < 2 {
        return None;
    }
    yaw = math.radians(numbers[0]);
    pitch = math.radians(numbers[1]);
    return Vec3(
        x=math.cos(pitch) * math.cos(yaw), y=math.cos(pitch) * math.sin(yaw), z=math.sin(pitch)
    );
}

impl cone_half(fields: dict[str, str]) -> float {
    words = fields.get("_cone", "").split();
    if len(words) > 0 {
        try {
            return max(CONE_LEAST, min(CONE_MOST, float(words[0])));
        } except ValueError {
            return CONE_DEFAULT;
        }
    }
    return CONE_DEFAULT;
}

impl Cone.share(origin: Vec3, point: Vec3) -> int {
    away = point.sub(origin);
    far = away.length();
    if far < 0.0001 {
        return 2;
    }
    along = max(-1.0, min(1.0, away.dot(self.aim) / far));
    off = math.degrees(math.acos(along));
    if off <= self.half - CONE_RIM * 0.5 {
        return 2;
    }
    return 1 if off <= self.half + CONE_RIM * 0.5 else 0;
}

impl spot_cone(fields: dict[str, str], origin: Vec3, target_at: Vec3 | None) -> Cone | None {
    aim: Vec3 | None = None;
    if target_at is not None and target_at.sub(origin).length() > 0.01 {
        aim = target_at.sub(origin).normalized();
    } elif fields.get("mangle", "") {
        aim = mangle_aim(fields.get("mangle", ""));
    }
    if aim is None {
        return None;
    }
    return Cone(aim=aim, half=cone_half(fields));
}

impl square_to(aim: Vec3, wanted: Vec3) -> Vec3 {
    flat = wanted.sub(aim.scale(wanted.dot(aim)));
    if flat.length() < 0.001 {
        other = Vec3(x=1.0) if abs(aim.x) < 0.9 else Vec3(y=1.0);
        flat = other.sub(aim.scale(other.dot(aim)));
    }
    return flat.normalized();
}

impl cone_rim(origin: Vec3, cone: Cone, reach: float, count: int = 16) -> list[Vec3] {
    side = square_to(cone.aim, Vec3(x=1.0));
    over = cone.aim.cross(side);
    wide = reach * math.tan(math.radians(cone.half));
    rim: list[Vec3] = [];
    for index in range(max(3, count)) {
        turn = 2.0 * math.pi * float(index) / float(max(3, count));
        rim.append(
            origin.add(cone.aim.scale(reach)).add(side.scale(wide * math.cos(turn))).add(
                over.scale(wide * math.sin(turn))
            ),
        );
    }
    return rim;
}

impl cone_through(origin: Vec3, aim: Vec3, point: Vec3) -> float {
    away = point.sub(origin);
    if away.length() < 0.0001 {
        return CONE_LEAST;
    }
    along = max(-1.0, min(1.0, away.dot(aim) / away.length()));
    return max(CONE_LEAST, min(CONE_MOST, math.degrees(math.acos(along))));
}
