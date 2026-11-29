impl shadow_floor -> CollisionMap {
    collision = CollisionMap();
    collision.add_box(
        Vec3(x=-2000.0, y=-2000.0, z=-64.0),
        Vec3(x=2000.0, y=2000.0, z=0.0),
        Vec3(),
        collision.hull_mins,
        collision.hull_maxs,
    );
    collision.reindex();
    return collision;
}

impl standing_bot(world: World, x: float, height: float) -> Opponent {
    bot = Opponent(arena=True, health=100, pos=Vec3(x=x, z=height + 26.0), eye_height=26.0);
    bot.visual.visible = True;
    world +>:HasOpponent:+> bot;
    return bot;
}
