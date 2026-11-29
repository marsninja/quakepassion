impl about(a: float, b: float, slack: float = 0.01) -> bool {
    return abs(a - b) < slack;
}

impl meet(solid: Solid, first: int, second: int) -> bool {
    outlines = solid.outlines();
    shared = [
        corner
        for corner in outlines[first]
        if len([other for other in outlines[second] if other.sub(corner).length() < 0.01]) > 0
    ];
    if len(shared) != 2 {
        return False;
    }
    for corner in shared {
        one = solid.sides[first].mapping.texel(corner);
        two = solid.sides[second].mapping.texel(corner);
        if not about(one[0], two[0]) or not about(one[1], two[1]) {
            return False;
        }
    }
    return True;
}
