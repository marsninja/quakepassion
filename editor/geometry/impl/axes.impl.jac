impl world_axes -> list[Vec3] {
    return [Vec3(x=1.0), Vec3(y=1.0), Vec3(z=1.0)];
}

impl ordered_axes(found: list[Vec3]) -> list[Vec3] {
    world = world_axes();
    left = list(found);
    ordered: list[Vec3] = [];
    for which in range(3) {
        best = 0;
        for at in range(len(left)) {
            if abs(left[at].dot(world[which])) > abs(left[best].dot(world[which])) {
                best = at;
            }
        }
        taken = left.pop(best);
        ordered.append(taken.scale(-1.0) if taken.dot(world[which]) < 0.0 else taken);
    }
    return ordered;
}

impl brush_axes(sides: list[Side]) -> list[Vec3] {
    if len(sides) < 2 {
        return world_axes();
    }
    first = sides[0].plane.normal.normalized();
    square = sides[1].plane.normal;
    for side in sides[1:] {
        if abs(side.plane.normal.dot(first)) < abs(square.dot(first)) {
            square = side.plane.normal;
        }
    }
    second = square.sub(first.scale(square.dot(first)));
    if second.length() < 0.001 {
        return world_axes();
    }
    second = second.normalized();
    return ordered_axes([first, second, first.cross(second).normalized()]);
}

impl facing_axes(degrees: float) -> list[Vec3] {
    turn = math.radians(degrees);
    ahead = Vec3(x=math.cos(turn), y=math.sin(turn));
    return ordered_axes([ahead, Vec3(x=-math.sin(turn), y=math.cos(turn)), Vec3(z=1.0)]);
}

impl kept_to_axis(shift: Vec3, axis: Vec3, step: float) -> Vec3 {
    gone = shift.dot(axis);
    notch = step if step > 0.0 else 1.0;
    return axis.scale(float(round(gone / notch)) * notch);
}
