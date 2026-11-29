with entry {
    world = World();
    area = Area(name="0", bounds=AABB(mins=Vec3(), maxs=Vec3()));
    world ++> area;
    bot = Opponent(arena=True, pos=Vec3(z=26.0));
    rig = PlayerRig();
    rig +>:Wears(role="lower"):+> ModelResource(name="lower", model=AnimatedModel(), skins=[]);
    rig +>:Wears(role="upper"):+> ModelResource(name="upper", model=AnimatedModel(), skins=[]);
    bot +>:HasVisual:+> rig;
    bot +>:Empowered:+> Powerup(kind="quad", remaining=30.0);
    move_to_area(bot, area);
    gather = world spawn GatherModels();
    shells = [draw for draw in gather.draws if draw.shader == "shader:powerups/quad"];
    assert len(gather.draws) == 2 and len(shells) == 1;
    print("ok");
}
