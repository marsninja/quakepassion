impl lit_yard -> Scene {
    scene = Scene(game="passion", name="studio:lit");
    world = scene.world();
    scene.add_solid(
        world, box_sides(Vec3(x=-128.0, y=-128.0, z=-16.0), Vec3(x=128.0, y=128.0, z=0.0), "floor")
    );
    scene.add_solid(
        world, box_sides(Vec3(x=32.0, y=-64.0, z=0.0), Vec3(x=48.0, y=64.0, z=128.0), "wall")
    );
    scene.add_item({"classname": "info_player_start", "origin": "-64 0 24"});
    scene.add_item({"classname": "light", "origin": "0 0 64", "light": "300"});
    return scene;
}

impl floor_top(made: LiveLevel) -> int {
    for (index, face) in enumerate(made.bsp.faces) {
        if face.normal.z > 0.5 and face.plane_dist == 0.0 {
            return index;
        }
    }
    return -1;
}

impl sample_light(made: LiveLevel, index: int, x: int, y: int) -> int {
    face = made.bsp.faces[index];
    at = face.light_offset + (y * face.light_width + x) * 3;
    return int(made.bsp.lighting[at])
        + int(made.bsp.lighting[at + 1])
        + int(made.bsp.lighting[at + 2]);
}
