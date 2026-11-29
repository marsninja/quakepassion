impl collect(player: Player, game: str, fields: dict[str, str]) -> PickupTick {
    rule = pickup_rule(game, fields);
    assert rule is not None;
    world = World();
    world +>:HasPickup:+> Pickup(rule=rule);
    return world spawn PickupTick(player=player, start=Vec3(), finish=Vec3(), dt=0.01);
}
