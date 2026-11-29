impl side_direction(side: int, u: float, v: float) -> tuple[float, float, float] {
    s = u * 2.0 - 1.0;
    t = 1.0 - v * 2.0;
    base = [s, t, 1.0];
    axes = SKY_AXES[side];
    point: list[float] = [];
    for component in axes {
        point.append(base[abs(component) - 1] * (-1.0 if component < 0 else 1.0));
    }
    length = math.sqrt(point[0] * point[0] + point[1] * point[1] + point[2] * point[2]);
    return (point[0] / length, point[1] / length, point[2] / length);
}

impl side_of(name: str) -> int {
    lower = name.lower();
    dot = lower.rfind(".");
    stem = lower[:dot] if dot >= 0 else lower;
    suffix = stem[-2:];
    for k in range(len(SKY_SIDES)) {
        if SKY_SIDES[k] == suffix {
            return k;
        }
    }
    return -1;
}

impl sky_side(stem: str, side: int, size: int) -> Picture {
    seed = hash_label(9, stem.lower());
    mood = ramp_of(SKY_MOODS[mix32(seed) % len(SKY_MOODS)]);
    horizon = mood[0];
    zenith = mood[1];
    cloud = mood[2];
    haze = mood[3];
    cover = 0.35 + float(mix32(seed ^ 77) % 1000) / 1000.0 * 0.4;
    made = Picture(w=size, h=size);
    for y in range(size) {
        for x in range(size) {
            (dx, dy, dz) = side_direction(
                side, (float(x) + 0.5) / float(size), (float(y) + 0.5) / float(size)
            );
            up = max(-1.0, min(1.0, dz));
            sky = horizon.mixed(zenith, math.pow(max(0.0, up), 0.6));
            if up < 0.0 {
                sky = horizon.mixed(haze.scaled(0.5), min(1.0, -up * 2.0));
            }
            spread = 1.0 / max(0.15, abs(up) + 0.15);
            n = fbm3(dx * 2.0 * spread, dy * 2.0 * spread, dz * 3.0, 6, 0.55, seed);
            amount = max(0.0, min(1.0, (n - (1.0 - cover)) * 3.0)) * min(1.0, abs(up) * 4.0 + 0.2);
            colour = sky.mixed(cloud.mixed(haze, 1.0 - n), amount);
            if up > 0.1 and amount < 0.1 and zenith.r + zenith.g + zenith.b < 0.4 {
                star = lattice3(seed, int(dx * 300.0), int(dy * 300.0), int(dz * 300.0));
                if star > 0.996 {
                    colour = Rgb(r=1.0, g=1.0, b=0.95).scaled((star - 0.996) * 250.0);
                }
            }
            made.put(y * size + x, colour);
        }
    }
    return made;
}
