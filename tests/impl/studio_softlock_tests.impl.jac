impl yard(game: str = "q1") -> Scene {
    scene = Scene(game=game, name="studio:test");
    world = scene.world();
    scene.add_solid(
        world, box_sides(Vec3(x=-128.0, y=-128.0, z=-16.0), Vec3(x=128.0, y=128.0, z=0.0), "floor")
    );
    scene.add_item({"classname": "info_player_start", "origin": "0 0 24"});
    return scene;
}

impl said(scene: Scene) -> list[str] {
    scene.relink();
    return [finding.words for finding in scene.softlocks()];
}
