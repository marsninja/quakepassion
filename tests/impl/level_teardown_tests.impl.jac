impl area(index: int) -> BspArea {
    return BspArea(name=str(index), bounds=AABB(mins=Vec3(), maxs=Vec3()), index=index);
}

impl hull_tree -> HullCell {
    cell = HullCell(normal=Vec3(z=1.0), distance=0.0);
    cell +>:HullFront:+> HullCell(contents=-1);
    cell +>:HullBack:+> HullCell(contents=-2);
    return cell;
}
