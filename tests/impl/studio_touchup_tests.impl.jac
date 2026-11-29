impl terraced -> list[float] {
    heights: list[float] = [];
    for row in range(4) {
        for col in range(5) {
            heights.append(32.0 if col >= 3 else 0.0);
        }
    }
    heights[1 * 5 + 4] = 40.0;
    return heights;
}

impl ground -> Scene {
    scene = Scene(game="passion", name="studio:test");
    scene.world();
    land = scene.make_terrain(Vec3(), 4, 3, 64.0, "grass", 16.0);
    assert land is not None and scene.set_heights(land, terraced(), "Shape");
    return scene;
}

impl land_of(scene: Scene) -> Item {
    return [item for item in scene.items() if scene.terrain_grid(item) is not None][0];
}

impl reach(scene: Scene, item: Item) -> list[float] {
    low = 1000000.0;
    high = -1000000.0;
    for solid in scene.solids_of(item) {
        box = solid.bounds();
        if box is not None {
            low = min(low, box[0].z);
            high = max(high, box[1].z);
        }
    }
    return [low, high];
}

impl spans(scene: Scene, item: Item, low: float, high: float) -> bool {
    found = reach(scene, item);
    return abs(found[0] - low) < 0.01 and abs(found[1] - high) < 0.01;
}
