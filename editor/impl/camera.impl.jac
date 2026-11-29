impl EditCamera.forward -> Vec3 {
    return forward_from(self.yaw, self.pitch);
}

impl EditCamera.right -> Vec3 {
    return right_from(self.yaw);
}

impl EditCamera.up -> Vec3 {
    return self.right().cross(self.forward());
}

impl EditCamera.depth_axis -> Vec3 {
    ahead = self.forward();
    for axis in [Vec3(x=1.0), Vec3(y=1.0), Vec3(z=1.0)] {
        if abs(ahead.dot(axis)) > 0.9999 {
            return axis;
        }
    }
    return ahead;
}

impl EditCamera.oblique -> bool {
    ahead = self.forward();
    return self.span > 0.0 and max(abs(ahead.x), max(abs(ahead.y), abs(ahead.z))) <= 0.9999;
}

impl EditCamera.out_of_depth(low: Vec3, high: Vec3) -> bool {
    if not self.bounded or self.span <= 0.0 {
        return False;
    }
    axis = self.depth_axis();
    least = min(low.x * axis.x, high.x * axis.x)
        + min(low.y * axis.y, high.y * axis.y)
        + min(low.z * axis.z, high.z * axis.z);
    most = max(low.x * axis.x, high.x * axis.x)
        + max(low.y * axis.y, high.y * axis.y)
        + max(low.z * axis.z, high.z * axis.z);
    return most < self.depth_low or least > self.depth_high;
}

impl EditCamera.turn(yaw: float, pitch: float) {
    self.yaw += yaw;
    self.pitch = max(-CAMERA_PITCH_LIMIT, min(CAMERA_PITCH_LIMIT, self.pitch + pitch));
}

impl EditCamera.orbit(pivot: Vec3, yaw: float, pitch: float) {
    reach = self.eye.sub(pivot).length();
    self.turn(yaw, pitch);
    self.eye = pivot.sub(self.forward().scale(reach));
}

impl EditCamera.look_from(stand: Vec3, target: Vec3) {
    way = target.sub(stand);
    if way.length() < 0.001 {
        return;
    }
    way = way.normalized();
    self.eye = stand;
    self.yaw = math.atan2(way.y, way.x);
    self.pitch = max(
        -CAMERA_PITCH_LIMIT, min(CAMERA_PITCH_LIMIT, math.asin(max(-1.0, min(1.0, way.z))))
    );
}

impl EditCamera.fly(ahead: float, side: float, rise: float) {
    self.eye = self.eye.add(self.forward().scale(ahead)).add(self.right().scale(side)).add(
        Vec3(z=rise)
    );
}

impl EditCamera.slope -> float {
    return math.tan(math.radians(self.fov) * 0.5);
}

impl EditCamera.ray(view: Rect, x: int, y: int) -> Vec3 {
    half = float(max(1, view.h)) * 0.5;
    across = (float(x - view.x) - float(view.w) * 0.5) / half * self.slope();
    upward = (float(view.y) + half - float(y)) / half * self.slope();
    return self.forward().add(self.right().scale(across)).add(self.up().scale(upward)).normalized();
}

impl EditCamera.sight(view: Rect, x: int, y: int) -> list[Vec3] {
    if self.span <= 0.0 {
        return [self.eye, self.ray(view, x, y)];
    }
    unit = self.span / float(max(1, view.h));
    start = self.eye.add(self.right().scale((float(x - view.x) - float(view.w) * 0.5) * unit)).add(
        self.up().scale((float(view.y) + float(view.h) * 0.5 - float(y)) * unit)
    );
    return [start.sub(self.forward().scale(16384.0)), self.forward()];
}

impl EditCamera.pan(view: Rect, dx: int, dy: int) {
    unit = self.span / float(max(1, view.h)) if self.span > 0.0 else 1.0;
    self.eye = self.eye.sub(self.right().scale(float(dx) * unit)).add(
        self.up().scale(float(dy) * unit)
    );
}

impl EditCamera.zoom(factor: float) {
    self.span = max(16.0, min(65536.0, self.span * factor));
}

impl EditCamera.project(view: Rect, point: Vec3) -> list[int] | None {
    if self.span > 0.0 {
        away = point.sub(self.eye);
        unit = self.span / float(max(1, view.h));
        return [
            view.x + view.w // 2 + int(round(away.dot(self.right()) / unit)),
            view.y + view.h // 2 - int(round(away.dot(self.up()) / unit)),
        ];
    }
    offset = point.sub(self.eye);
    depth = offset.dot(self.forward());
    if depth < 1.0 {
        return None;
    }
    half = float(max(1, view.h)) * 0.5;
    scale = half / self.slope() / depth;
    return [
        view.x + view.w // 2 + int(offset.dot(self.right()) * scale),
        view.y + view.h // 2 - int(offset.dot(self.up()) * scale),
    ];
}

impl EditCamera.frame(center: Vec3, radius: float) {
    if self.span > 0.0 {
        self.eye = center;
        self.span = max(96.0, radius * 2.6);
        return;
    }
    reach = max(48.0, radius) / math.sin(math.radians(self.fov) * 0.5) * 1.2;
    self.eye = center.sub(self.forward().scale(reach));
}

impl ray_enters_box(start: Vec3, direction: Vec3, low: Vec3, high: Vec3) -> float {
    near = 0.0;
    far = 1000000.0;
    starts = [start.x, start.y, start.z];
    turns = [direction.x, direction.y, direction.z];
    lows = [low.x, low.y, low.z];
    highs = [high.x, high.y, high.z];
    for axis in range(3) {
        if abs(turns[axis]) < 0.0000001 {
            if starts[axis] < lows[axis] or starts[axis] > highs[axis] {
                return -1.0;
            }
            continue;
        }
        first = (lows[axis] - starts[axis]) / turns[axis];
        second = (highs[axis] - starts[axis]) / turns[axis];
        if first > second {
            swap = first;
            first = second;
            second = swap;
        }
        near = max(near, first);
        far = min(far, second);
        if near > far {
            return -1.0;
        }
    }
    return near;
}

impl axis_camera(kind: str, span: float = 1024.0) -> EditCamera {
    if kind == "top" {
        return EditCamera(yaw=math.pi * 0.5, pitch=-math.pi * 0.5, span=span);
    }
    if kind == "side" {
        return EditCamera(yaw=math.pi, pitch=0.0, span=span);
    }
    return EditCamera(yaw=math.pi * 0.5, pitch=0.0, span=span);
}

impl depth_cut(lens: EditCamera) -> list[float] {
    if not lens.bounded or lens.span <= 0.0 or lens.depth_high <= lens.depth_low {
        return [0.0, 0.0];
    }
    ahead = lens.forward();
    axis = lens.depth_axis();
    along = ahead.dot(axis);
    if abs(along) < 0.0001 {
        return [0.0, 0.0];
    }
    base = lens.eye.dot(axis);
    first = (lens.depth_low - base) / along;
    second = (lens.depth_high - base) / along;
    return [min(first, second), max(first, second)];
}

impl depth_of(lens: EditCamera, point: Vec3) -> float {
    return point.dot(lens.depth_axis());
}
