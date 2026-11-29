impl pf_floor -> CollisionMap {
    cell = HullCell(normal=Vec3(z=1.0), distance=24.0);
    cell +>:HullFront:+> HullCell(contents=-1);
    cell +>:HullBack:+> HullCell(contents=-2);
    return CollisionMap(hulls=[cell], offsets=[Vec3()]);
}

impl pf_armed(game: str) -> tuple[Player, CombatState] {
    player = Player();
    state = CombatState();
    equip_player(player, state, game);
    return (player, state);
}
