impl step_box(collision: CollisionMap, lo: Vec3, hi: Vec3) {
    collision.add_box(lo, hi, Vec3(), STEP_MINS, STEP_MAXS);
}

impl step_floor(rim: float = 2000.0) -> CollisionMap {
    collision = CollisionMap();
    step_box(collision, Vec3(x=-2000.0, y=-2000.0, z=-64.0), Vec3(x=rim, y=2000.0, z=0.0));
    return collision;
}

impl stepper(x: float = 0.0, y: float = 0.0, z: float = STAND_Z) -> MonsterBody {
    return MonsterBody(pos=Vec3(x=x, y=y, z=z + 22.0), grounded=True, health=100);
}

impl face(body: MonsterBody, yaw: float) {
    body.yaw = math.radians(yaw);
    body.turn_to = yaw;
    body.turn_at = body.yaw;
}

impl blockers(body: MonsterBody, headings: list[float], dist: float) -> list[AABB] {
    origin = body.pos.sub(Vec3(z=body.eye_height));
    solids: list[AABB] = [];
    for heading in headings {
        yaw = math.radians(heading);
        spot = origin.add(Vec3(x=math.cos(yaw) * dist, y=math.sin(yaw) * dist));
        solids.append(
            AABB(mins=spot.sub(Vec3(x=1.0, y=1.0, z=1.0)), maxs=spot.add(Vec3(x=1.0, y=1.0, z=1.0)))
        );
    }
    return solids;
}

impl StepPool.kind_at(point: Vec3) -> int {
    return 1 if point.z < self.surface else 0;
}
