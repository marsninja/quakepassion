impl about(a: float, b: float) -> bool {
    return abs(a - b) < 0.01;
}

impl post -> list[MapItem] {
    return [
        MapItem(
            fields={"classname": "worldspawn"},
            brushes=[box_sides(Vec3(x=-8.0, y=-8.0, z=0.0), Vec3(x=8.0, y=8.0, z=64.0), "wood")],
        ),
        MapItem(
            fields={"classname": "light", "origin": "0 0 72", "targetname": "lamp", "light": "200"},
            brushes=[],
        ),
        MapItem(
            fields={"classname": "func_button", "target": "lamp"},
            brushes=[box_sides(Vec3(x=8.0, y=-4.0, z=24.0), Vec3(x=12.0, y=4.0, z=32.0), "metal")],
        ),
    ];
}
