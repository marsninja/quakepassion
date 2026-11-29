impl fall_world -> World {
    world = World();
    for spot in [Vec3(z=15.0), Vec3(x=100.0, z=300.0)] {
        world +>:HasPickup:+> Pickup(
            rule=PickupRule(kind="shells", amount=10, capacity=100, model=""), pos=spot
        );
    }
    let_fall(world, [world ->:HasPickup:->][?:Pickup][1]);
    return world;
}
