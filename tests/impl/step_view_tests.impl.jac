impl halfspace(normal: Vec3, distance: float) -> HullCell {
    cell = HullCell(normal=normal, distance=distance);
    empty = HullCell(contents=-1);
    solid = HullCell(contents=-2);
    cell +>:HullFront:+> empty;
    cell +>:HullBack:+> solid;
    return cell;
}
