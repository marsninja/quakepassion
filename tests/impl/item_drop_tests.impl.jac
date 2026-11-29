impl armor(x: float) -> Pickup {
    return Pickup(
        pos=Vec3(x=x),
        respawn=25.0,
        rule=PickupRule(
            kind="armor", amount=100, capacity=200, model="", armor_mode="add", armor_ratio=0.66
        ),
    );
}

impl tick(world: World, player: Player, seconds: float) {
    for step in range(int(seconds * 10.0 + 0.5)) {
        world spawn PickupTick(player=player, start=player.pos, finish=player.pos, dt=0.1);
    }
}

impl drop_table(world: World) {
    model = ModelResource(name="rail", model=AnimatedModel(), skins=[]);
    rail = ItemDrop(
        kind="weapon_railgun",
        rule=PickupRule(
            kind="weapon_railgun",
            amount=1,
            capacity=1,
            model="",
            ammo="slugs",
            ammo_amount=10,
            ammo_capacity=200,
        ),
    );
    rail +>:DropsAs:+> model;
    quad = ItemDrop(
        kind="quad",
        rule=PickupRule(
            kind="powerup", amount=1, capacity=1, model="", powerup="quad", duration=30.0
        ),
    );
    quad +>:DropsAs:+> ModelResource(name="quad", model=AnimatedModel(), skins=[]);
    world +>:HasItemDrop:+> rail;
    world +>:HasItemDrop:+> quad;
}

impl floor_map -> CollisionMap {
    collision = CollisionMap();
    collision.add_box(
        Vec3(x=-2000.0, y=-2000.0, z=-64.0), Vec3(x=2000.0, y=2000.0, z=0.0), Vec3(), Vec3(), Vec3()
    );
    collision.reindex();
    return collision;
}
