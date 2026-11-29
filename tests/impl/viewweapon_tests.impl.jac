impl gun_frames(
    rule: ViewWeaponRule,
    animation: GunAnimation,
    start: float,
    count: int,
    held: int,
    shots: list[int],
) -> list[int] {
    seen: list[int] = [];
    for step in range(count) {
        now = start + 0.1 * float(step);
        if step in shots {
            animation.shot(rule, now);
        }
        animation.advance(rule, now, step < held);
        seen.append(animation.frame);
    }
    return seen;
}
