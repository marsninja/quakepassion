impl halfspace(normal: Vec3, distance: float) -> HullCell {
    cell = HullCell(normal=normal, distance=distance);
    empty = HullCell(contents=-1);
    solid = HullCell(contents=-2);
    cell +>:HullFront:+> empty;
    cell +>:HullBack:+> solid;
    return cell;
}

impl floor_map -> CollisionMap {
    return CollisionMap(hulls=[halfspace(Vec3(z=1.0), 24.0)], offsets=[Vec3()]);
}

impl ramp_map(crest: bool) -> CollisionMap {
    ramp = HullCell(normal=Vec3(x=-0.573576, z=0.819152), distance=0.0);
    ramp +>:HullFront:+> HullCell(contents=-1);
    if crest {
        ramp +>:HullBack:+> halfspace(Vec3(z=1.0), 40.0);
    } else {
        ramp +>:HullBack:+> HullCell(contents=-2);
    }
    return CollisionMap(hulls=[ramp], offsets=[Vec3()]);
}

impl slab_map(split: bool) -> CollisionMap {
    top = HullCell(normal=Vec3(z=1.0), distance=60.0);
    slab = HullCell(normal=Vec3(z=1.0), distance=50.0);
    ground = halfspace(Vec3(z=1.0), 0.0);
    top +>:HullFront:+> HullCell(contents=-1);
    top +>:HullBack:+> slab;
    if split {
        halves = HullCell(normal=Vec3(z=1.0), distance=55.0);
        halves +>:HullFront:+> HullCell(contents=-2);
        halves +>:HullBack:+> HullCell(contents=-2);
        slab +>:HullFront:+> halves;
    } else {
        slab +>:HullFront:+> HullCell(contents=-2);
    }
    slab +>:HullBack:+> ground;
    return CollisionMap(hulls=[top], offsets=[Vec3()]);
}
