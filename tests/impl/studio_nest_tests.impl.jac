impl group(scene: Scene, name: str, at: float) -> Item {
    made = scene.add_item({"classname": "func_group", "_group_name": name});
    scene.add_solid(
        made, box_sides(Vec3(x=at, y=0.0, z=0.0), Vec3(x=at + 32.0, y=32.0, z=32.0), "wall")
    );
    return made;
}

impl village -> tuple[Scene, dict[str, Item]] {
    scene = Scene(game="passion", name="studio:village");
    scene.world();
    made: dict[str, Item] = {};
    for (number, name) in enumerate(["house", "wall", "roof", "door", "shed"]) {
        made[name] = group(scene, name, float(number) * 64.0);
    }
    assert scene.nest([made["wall"], made["roof"]], made["house"])
        and scene.nest([made["door"]], made["wall"]);
    return (scene, made);
}
