impl clip_shown(stopped: CollisionMap, passing: CollisionMap, hulls: list[int]) -> int {
    shown = 0;
    for hull in hulls {
        box = stopped.bounds[hull];
        found = False;
        for step in range(27) {
            spot = Vec3(
                x=box.mins.x + (box.maxs.x - box.mins.x) * float(1 + step % 3) / 4.0,
                y=box.mins.y + (box.maxs.y - box.mins.y) * float(1 + (step // 3) % 3) / 4.0,
                z=box.mins.z + (box.maxs.z - box.mins.z) * float(1 + step // 9) / 4.0,
            );
            if stopped.trace(spot, spot).start_solid and not passing.trace(spot, spot).start_solid {
                found = True;
                break;
            }
        }
        if found {
            shown += 1;
        }
    }
    return shown;
}
