impl thick_shifts(width: int) -> list[float] {
    shifts: list[float] = [];
    half = min(max(width, 1), WIDEST_LINE) - 1;
    for step in range(1, half + 1) {
        shifts.append(float(step) * 0.5);
        shifts.append(float(step) * -0.5);
    }
    return shifts;
}

impl line_across(start: Vec3, finish: Vec3, right: Vec3, up: Vec3) -> Vec3 {
    along = finish.sub(start);
    over = along.dot(right);
    above = along.dot(up);
    long = math.sqrt(over * over + above * above);
    if long < 0.000001 {
        return right;
    }
    return right.scale(-above / long).add(up.scale(over / long));
}

impl pixel_reach(ahead: float, tall: int, span: float, fov: float) -> float {
    rows = float(max(1, tall));
    if span > 0.0 {
        return span / rows;
    }
    return 2.0 * max(1.0, ahead) * math.tan(math.radians(fov) * 0.5) / rows;
}
