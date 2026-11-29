impl about(a: float, b: float, slack: float = 0.01) -> bool {
    return abs(a - b) < slack;
}

impl room -> Scene {
    scene = Scene(game="passion", name="studio:test");
    world = scene.world();
    scene.add_solid(
        world, box_sides(Vec3(x=-128.0, y=-128.0, z=-16.0), Vec3(x=128.0, y=128.0, z=0.0), "floor")
    );
    scene.add_solid(
        world, box_sides(Vec3(x=0.0, y=0.0, z=0.0), Vec3(x=64.0, y=64.0, z=64.0), "wall")
    );
    scene.add_item({"classname": "info_player_start", "origin": "-64 -64 24", "angle": "90"});
    return scene;
}

impl floor_of(scene: Scene, item: Item) -> float {
    low = 1000000.0;
    for solid in scene.solids_of(item) {
        box = solid.bounds();
        if box is not None {
            low = min(low, box[0].z);
        }
    }
    return low;
}
