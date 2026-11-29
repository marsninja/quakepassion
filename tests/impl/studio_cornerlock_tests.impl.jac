impl neighbours -> Scene {
    scene = Scene(game="passion", name="studio:test");
    world = scene.world();
    scene.add_solid(world, box_sides(Vec3(), Vec3(x=64.0, y=64.0, z=64.0), "wall"));
    scene.add_solid(world, box_sides(Vec3(x=64.0), Vec3(x=128.0, y=64.0, z=64.0), "wall"));
    scene.add_solid(world, box_sides(Vec3(x=256.0), Vec3(x=320.0, y=64.0, z=64.0), "wall"));
    return scene;
}
