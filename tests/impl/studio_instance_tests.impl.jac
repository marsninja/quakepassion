impl about(a: float, b: float) -> bool {
    return abs(a - b) < 0.01;
}

impl bench -> list[MapItem] {
    return [
        MapItem(
            fields={"classname": "worldspawn"},
            brushes=[box_sides(Vec3(x=-32.0, y=-8.0, z=0.0), Vec3(x=32.0, y=8.0, z=8.0), "wood")],
        ),
        MapItem(fields={"classname": "info_notnull", "origin": "32 0 8", "angle": "0"}, brushes=[]),
        MapItem(fields={"classname": "light", "origin": "-32 0 8", "angle": "-1"}, brushes=[]),
    ];
}

impl seat_box(items: list[MapItem]) -> list[Vec3] {
    box = windings_bounds(brush_windings(items[0].brushes[0]));
    assert box is not None;
    return box;
}
