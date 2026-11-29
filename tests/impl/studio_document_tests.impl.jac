impl sample -> Scene {
    return scene_of("q1", "e1m1", parse_entities(LUMP));
}

impl close_to(a: float, b: float) -> bool {
    return abs(a - b) < 0.001;
}

impl built -> Scene {
    scene = Scene(game="passion", name="room");
    world = scene.world();
    scene.add_solid(
        world, box_sides(Vec3(x=-128.0, y=-128.0, z=-16.0), Vec3(x=128.0, y=128.0, z=0.0), "floor")
    );
    scene.add_solid(
        world, box_sides(Vec3(x=-16.0, y=-16.0, z=0.0), Vec3(x=16.0, y=16.0, z=96.0), "pillar")
    );
    door = scene.add_item({"classname": "func_door", "angle": "90"});
    scene.add_solid(
        door, box_sides(Vec3(x=64.0, y=-8.0, z=0.0), Vec3(x=128.0, y=8.0, z=96.0), "door")
    );
    scene.add_item({"classname": "info_player_start", "origin": "0 -96 24"});
    return scene;
}

impl blockout -> Scene {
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

impl wired -> Scene {
    scene = Scene(game="q1", name="wired");
    scene.add_item({"classname": "worldspawn"});
    scene.add_item({"classname": "info_player_start", "origin": "0 0 24"});
    scene.add_item({"classname": "func_button", "target": "relay", "origin": "0 64 24"});
    scene.add_item({
        "classname": "trigger_relay",
        "targetname": "relay",
        "target": "door",
        "origin": "0 128 24",
    });
    scene.add_item({"classname": "func_door", "targetname": "door", "origin": "0 192 24"});
    scene.add_item({"classname": "func_door", "targetname": "door", "origin": "64 192 24"});
    scene.add_item({"classname": "light", "origin": "0 0 96"});
    return scene;
}
