impl room -> Scene {
    scene = Scene(game="passion", name="studio:room");
    world = scene.world();
    world.fields["message"] = "A room";
    scene.add_solid(
        world, box_sides(Vec3(x=-256.0, y=-256.0, z=-16.0), Vec3(x=256.0, y=256.0, z=0.0), "floor")
    );
    scene.add_solid(
        world, box_sides(Vec3(x=-256.0, y=240.0, z=0.0), Vec3(x=256.0, y=256.0, z=128.0), "wall")
    );
    scene.add_solid(
        world, box_sides(Vec3(x=240.0, y=-256.0, z=0.0), Vec3(x=256.0, y=240.0, z=128.0), "clip")
    );
    door = scene.add_item({"classname": "func_door", "angle": "-1", "model": "*9"});
    scene.add_solid(
        door, box_sides(Vec3(x=-32.0, y=100.0, z=0.0), Vec3(x=32.0, y=116.0, z=96.0), "door")
    );
    pad = scene.add_item({"classname": "trigger_once", "target": "t1"});
    scene.add_solid(
        pad, box_sides(Vec3(x=-64.0, y=-64.0, z=0.0), Vec3(x=64.0, y=64.0, z=64.0), "trigger")
    );
    scene.add_item({"classname": "info_player_start", "origin": "0 -128 24", "angle": "90"});
    scene.add_item({"classname": "func_wall", "model": "*3"});
    return scene;
}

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
    return scene;
}

impl walled_hall -> Scene {
    scene = Scene(game="passion", name="studio:test");
    world = scene.world();
    scene.add_solid(
        world, box_sides(Vec3(x=-256.0, y=-128.0, z=-16.0), Vec3(x=256.0, y=128.0, z=0.0), "floor")
    );
    scene.add_solid(
        world, box_sides(Vec3(x=-256.0, y=-128.0, z=192.0), Vec3(x=256.0, y=128.0, z=208.0), "roof")
    );
    scene.add_solid(
        world, box_sides(Vec3(x=-272.0, y=-128.0, z=0.0), Vec3(x=-256.0, y=128.0, z=192.0), "wall")
    );
    scene.add_solid(
        world, box_sides(Vec3(x=256.0, y=-128.0, z=0.0), Vec3(x=272.0, y=128.0, z=192.0), "wall")
    );
    scene.add_solid(
        world, box_sides(Vec3(x=-272.0, y=-144.0, z=0.0), Vec3(x=272.0, y=-128.0, z=192.0), "wall")
    );
    scene.add_solid(
        world, box_sides(Vec3(x=-272.0, y=128.0, z=0.0), Vec3(x=272.0, y=144.0, z=192.0), "wall")
    );
    scene.add_solid(
        world, box_sides(Vec3(x=-8.0, y=-128.0, z=0.0), Vec3(x=8.0, y=128.0, z=192.0), "wall")
    );
    scene.add_item({"classname": "info_player_start", "origin": "-192 0 24"});
    return scene;
}
