impl room -> Scene {
    scene = Scene(game="passion", name="studio:test");
    world = scene.world();
    scene.add_solid(
        world, box_sides(Vec3(x=-128.0, y=-128.0, z=-16.0), Vec3(x=128.0, y=128.0, z=0.0), "floor")
    );
    scene.add_item({"classname": "info_player_start", "origin": "-64 -64 24"});
    door = scene.add_item({"classname": "func_door", "angle": "-1"});
    scene.add_solid(
        door, box_sides(Vec3(x=0.0, y=0.0, z=0.0), Vec3(x=16.0, y=64.0, z=96.0), "wall")
    );
    scene.add_solid(
        door, box_sides(Vec3(x=16.0, y=0.0, z=0.0), Vec3(x=32.0, y=64.0, z=96.0), "wall")
    );
    return scene;
}
