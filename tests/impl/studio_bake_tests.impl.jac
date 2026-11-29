impl hall(doorway: bool) -> Scene {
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
    if doorway {
        scene.add_solid(
            world, box_sides(Vec3(x=-8.0, y=-128.0, z=0.0), Vec3(x=8.0, y=-32.0, z=192.0), "wall")
        );
        scene.add_solid(
            world, box_sides(Vec3(x=-8.0, y=32.0, z=0.0), Vec3(x=8.0, y=128.0, z=192.0), "wall")
        );
    } else {
        scene.add_solid(
            world, box_sides(Vec3(x=-8.0, y=-128.0, z=0.0), Vec3(x=8.0, y=128.0, z=192.0), "wall")
        );
    }
    scene.add_item({"classname": "info_player_start", "origin": "-192 0 24"});
    return scene;
}

impl cluster_at(made: LiveLevel, point: Vec3) -> int {
    return made.bsp.leaves[leaf_at(made.bsp, made.bsp.models[0].head, point)].cluster;
}

impl bend(standing: bool = True) -> Scene {
    scene = Scene(game="passion", name="studio:test");
    world = scene.world();
    scene.add_solid(
        world, box_sides(Vec3(x=-528.0, y=-80.0, z=-16.0), Vec3(x=144.0, y=528.0, z=0.0), "floor")
    );
    scene.add_solid(
        world, box_sides(Vec3(x=-528.0, y=-80.0, z=128.0), Vec3(x=144.0, y=528.0, z=144.0), "roof")
    );
    scene.add_solid(
        world, box_sides(Vec3(x=-512.0, y=64.0, z=0.0), Vec3(x=0.0, y=384.0, z=128.0), "wall")
    );
    scene.add_solid(
        world, box_sides(Vec3(x=-528.0, y=-80.0, z=0.0), Vec3(x=-512.0, y=528.0, z=128.0), "wall")
    );
    scene.add_solid(
        world, box_sides(Vec3(x=128.0, y=-80.0, z=0.0), Vec3(x=144.0, y=528.0, z=128.0), "wall")
    );
    scene.add_solid(
        world, box_sides(Vec3(x=-512.0, y=-80.0, z=0.0), Vec3(x=128.0, y=-64.0, z=128.0), "wall")
    );
    scene.add_solid(
        world, box_sides(Vec3(x=-512.0, y=512.0, z=0.0), Vec3(x=128.0, y=528.0, z=128.0), "wall")
    );
    scene.add_solid(
        world,
        box_sides(Vec3(x=-16.0, y=-64.0, z=0.0), Vec3(x=0.0, y=512.0, z=128.0), "common/hint"),
    );
    if standing {
        scene.add_item({"classname": "info_player_start", "origin": "-448 0 24"});
        scene.add_item({"classname": "light", "origin": "-448 448 64"});
    }
    return scene;
}
