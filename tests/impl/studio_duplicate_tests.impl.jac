impl rows -> Scene {
    scene = Scene(game="passion", name="studio:test");
    world = scene.world();
    scene.add_solid(
        world, box_sides(Vec3(x=-256.0, y=-256.0, z=-16.0), Vec3(x=256.0, y=256.0), "floor")
    );
    outer = scene.add_item({
        "classname": "func_group",
        "_group_id": "7",
        "_copies": "1",
        "_offset": "0 128 0",
    });
    inner = scene.add_item({
        "classname": "func_group",
        "_group_id": "8",
        "_group_in": "7",
        "_copies": "3",
        "_offset": "64 0 0",
    });
    scene.add_solid(inner, box_sides(Vec3(), Vec3(x=16.0, y=16.0, z=64.0), "post"));
    return scene;
}

impl brush_count(items: list[MapItem]) -> int {
    count = 0;
    for read in items {
        count += len(read.brushes);
    }
    return count;
}
