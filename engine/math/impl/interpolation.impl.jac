impl TickPose.capture(pos: Vec3, yaw: float, pitch: float, tick: int) {
    self.pos.x = pos.x;
    self.pos.y = pos.y;
    self.pos.z = pos.z;
    self.yaw = yaw;
    self.pitch = pitch;
    self.tick = tick;
}

impl TickPose.settle {
    self.tick = -1;
}

impl TickBlend.share(pose: TickPose, now: Vec3) -> float {
    if pose.tick != self.tick or self.alpha >= 1.0 {
        return 1.0;
    }
    if abs(now.x - pose.pos.x) > TELEPORT_SPAN
        or abs(now.y - pose.pos.y) > TELEPORT_SPAN
        or abs(now.z - pose.pos.z) > TELEPORT_SPAN
    {
        return 1.0;
    }
    return max(0.0, self.alpha);
}

impl TickBlend.place(pose: TickPose, now: Vec3) -> Vec3 {
    share = self.share(pose, now);
    if share >= 1.0 or (pose.pos.x == now.x and pose.pos.y == now.y and pose.pos.z == now.z) {
        return now;
    }
    return pose.pos.lerp(now, share);
}

impl TickBlend.turn(pose: TickPose, now: Vec3, yaw: float) -> float {
    return lerp_radians(pose.yaw, yaw, self.share(pose, now));
}

impl TickBlend.tilt(pose: TickPose, now: Vec3, pitch: float) -> float {
    return lerp_radians(pose.pitch, pitch, self.share(pose, now));
}

impl lerp_radians(start: float, finish: float, share: float) -> float {
    if share >= 1.0 {
        return finish;
    }
    delta = finish - start;
    while delta > math.pi {
        delta -= 2.0 * math.pi;
    }
    while delta < -math.pi {
        delta += 2.0 * math.pi;
    }
    return start + delta * share;
}
