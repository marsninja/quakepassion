impl crooked -> Scene {
    scene = Scene(game="passion", name="studio:test");
    world = scene.world();
    scene.add_solid(
        world, box_sides(Vec3(x=-128.0, y=-128.0, z=-16.0), Vec3(x=128.0, y=128.0, z=0.0), "floor")
    );
    scene.add_solid(
        world, box_sides(Vec3(x=3.0, y=5.0, z=0.0), Vec3(x=61.0, y=66.0, z=30.5), "wall")
    );
    scene.add_solid(
        world, box_sides(Vec3(x=80.0, y=80.0, z=0.0), Vec3(x=82.0, y=83.0, z=64.0), "wall")
    );
    door = scene.add_item({"classname": "func_door", "angle": "-1"});
    scene.add_solid(
        door, box_sides(Vec3(x=-100.5, y=0.0, z=0.0), Vec3(x=-84.25, y=64.0, z=96.0), "wall")
    );
    scene.add_item({"classname": "info_player_start", "origin": "-61 -67 25"});
    return scene;
}
