impl traversal_box -> CollisionMap {
    volume = CollisionMap();
    volume.add_brush(
        [Vec3(x=1.0), Vec3(x=-1.0), Vec3(y=1.0), Vec3(y=-1.0), Vec3(z=1.0), Vec3(z=-1.0)],
        [8.0, 8.0, 8.0, 8.0, 8.0, 8.0],
        Vec3(),
        Vec3(),
        Vec3(),
    );
    return volume;
}

impl teleported(game: str) -> Player {
    world = World();
    pad = Traversal(volume=traversal_box(), kind="teleport", game=game);
    pad +>:ArrivesAt:+> Destination(origin=Vec3(x=100.0, z=5000.0));
    world +>:HasTraversal:+> pad;
    player = Player(pos=Vec3(x=20.0, z=22.0), grounded=True);
    world spawn TraversalTick(
        player=player, collision=CollisionMap(), start=Vec3(x=-20.0), dt=0.01
    );
    assert player.pos.x == 100.0;
    return player;
}
