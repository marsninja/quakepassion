impl reach_at(game: str, rule: PickupRule, top_drop: float = 0.0) -> AABB {
    return touch_reach(
        game, rule, Vec3(x=-16.0, y=-16.0, z=-24.0), Vec3(x=16.0, y=16.0, z=32.0 - top_drop)
    );
}
