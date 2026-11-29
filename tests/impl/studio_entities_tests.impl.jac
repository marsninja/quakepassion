impl yard -> Scene {
    scene = Scene(game="q1", name="studio:test");
    world = scene.world();
    scene.add_solid(
        world, box_sides(Vec3(x=-128.0, y=-128.0, z=-16.0), Vec3(x=128.0, y=128.0, z=0.0), "floor")
    );
    scene.add_item({"classname": "info_player_start", "origin": "0 0 24"});
    scene.add_item({"classname": "func_button", "origin": "64 0 32", "target": "door1"});
    scene.add_item({"classname": "func_door", "origin": "96 0 32", "targetname": "door1"});
    scene.add_item({"classname": "monster_ogre", "origin": "0 64 24", "spawnflags": "256"});
    scene.add_item({"classname": "monster_knight", "origin": "0 96 24", "spawnflags": "1792"});
    scene.add_item({"classname": "item_health", "origin": "32 64 24", "spawnflags": "2049"});
    scene.add_item({"classname": "item_armor_body", "origin": "32 96 24", "notfree": "1"});
    return scene;
}

impl classes(found: list[Item]) -> list[str] {
    return [item.classname() for item in found];
}
