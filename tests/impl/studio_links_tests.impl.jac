impl about(a: float, b: float, slack: float = 0.01) -> bool {
    return abs(a - b) < slack;
}

impl row -> Scene {
    scene = Scene(game="passion", name="studio:test");
    world = scene.world();
    for index in range(3) {
        low = Vec3(x=64.0 * float(index), y=0.0, z=0.0);
        scene.add_solid(world, box_sides(low, low.add(Vec3(x=64.0, y=64.0, z=64.0)), "wall"));
    }
    scene.add_solid(
        world, box_sides(Vec3(x=0.0, y=128.0, z=0.0), Vec3(x=64.0, y=192.0, z=128.0), "wall")
    );
    return scene;
}

impl facing(scene: Scene, index: int, way: Vec3) -> int {
    solid = scene.solids()[index];
    for (number, side) in enumerate(solid.sides) {
        if side.plane.normal.dot(way) > 0.99 {
            return number;
        }
    }
    return -1;
}
