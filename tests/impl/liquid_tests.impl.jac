impl pool -> Level {
    volume = CollisionMap();
    volume.add_box(
        Vec3(x=-100.0, y=-100.0, z=-100.0), Vec3(x=100.0, y=100.0, z=0.0), Vec3(), Vec3(), Vec3()
    );
    space = LiquidSpace();
    space +>:HasLiquid:+> LiquidVolume(kind=1, volume=volume);
    return Level(active=True, bsp=Bsp(game="q3"), liquids=space);
}

impl brush_pool(kind: int) -> Level {
    volume = CollisionMap(hull_mins=Vec3(), hull_maxs=Vec3());
    volume.add_box(
        Vec3(x=-100.0, y=-100.0, z=-100.0), Vec3(x=100.0, y=100.0, z=0.0), Vec3(), Vec3(), Vec3()
    );
    volume.reindex();
    space = LiquidSpace();
    space +>:HasLiquid:+> LiquidVolume(kind=kind, volume=volume);
    return Level(active=True, bsp=Bsp(game="q3"), liquids=space);
}
