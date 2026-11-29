test "the q3 status bar head only kicks for real damage" {
    heads = StatusHead();
    for step in range(30) {
        pose = heads.pose(HudStatus(game="q3", health=125 - step, clock=float(step) * 0.1));
        assert pose.size == 60.0;
        assert pose.shift == 0.0;
    }
}

test "a hit swells the head and kicks it toward the damage" {
    heads = StatusHead();
    heads.pose(HudStatus(game="q3", clock=1.0));
    pose = heads.pose(HudStatus(game="q3", clock=2.0, damage_age=0.0, damage_x=-1.0));
    assert abs(pose.size - 90.0) < 0.001;
    assert abs(pose.shift) < 0.001;
    assert abs(pose.yaw - 135.0) < 0.001;
    pose = heads.pose(HudStatus(game="q3", clock=2.25, damage_age=0.25, damage_x=1.0));
    assert abs(pose.size - 75.0) < 0.001;
    assert abs(pose.shift - 15.0) < 0.001;
    pose = heads.pose(HudStatus(game="q3", clock=2.5, damage_age=-1.0));
    assert pose.size == 60.0;
}
