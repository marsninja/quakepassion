impl near(a: float, b: float, slack: float = 0.5) -> bool {
    return abs(a - b) < slack;
}

impl cube -> list[Side] {
    return box_sides(Vec3(), Vec3(x=64.0, y=64.0, z=64.0), "wall");
}

impl facing(sides: list[Side], way: Vec3) -> int {
    best = 0;
    for index in range(len(sides)) {
        if sides[index].plane.normal.dot(way) > sides[best].plane.normal.dot(way) {
            best = index;
        }
    }
    return best;
}

impl extra(normal: Vec3, dist: float) -> Side {
    return Side(
        plane=Plane3(normal=normal, dist=dist),
        material="trim",
        mapping=classic_mapping(normal, 0.0, 0.0, 0.0, 1.0, 1.0),
    );
}

impl blockout -> Scene {
    scene = Scene(game="passion", name="studio:test");
    world = scene.world();
    scene.add_solid(
        world, box_sides(Vec3(x=-128.0, y=-128.0, z=-16.0), Vec3(x=128.0, y=128.0, z=0.0), "floor")
    );
    scene.add_solid(world, cube());
    return scene;
}
