import math;

def shoot(
    renderer: Renderer,
    drawing: QuakeRenderer,
    level: Level,
    world: World,
    eye: Vec3,
    yaw: float,
    pitch: float,
    name: str,
);
def overlook(level: Level, middle: Vec3, top: float) -> Vec3 | None;

with entry {
    assert fog_density(0.0, 0.5) == 0.0 and fog_density(0.2, 31.5 / 32.0) == 1.0;
    renderer = Renderer();
    renderer.open_window();
    for name in ["q3dm9", "q3tourney2", "q3dm12"] {
        world = World();
        level = load_level(world, game_directory("q3"), name, "q3");
        drawing = QuakeRenderer();
        drawing.upload(level);
        fogs = level.bsp.fogs;
        fogged = len([face for face in level.bsp.faces if face.fog >= 0]);
        only = len([face for face in level.bsp.faces if face.fog_only]);
        print("FOG", name, "volumes", len(fogs), "fogged faces", fogged, "fog surfaces", only);
        assert fogs and fogged > 0;
        for i in range(len(fogs)) {
            fog = fogs[i];
            print(
                "FOG",
                name,
                i,
                fog.shader,
                "color",
                fog.color.x,
                fog.color.y,
                fog.color.z,
                "depth",
                fog.depth,
                "surface",
                fog.has_surface,
            );
            assert fog.color.length() > 0.0;
        }
        biggest = fogs[0];
        for fog in fogs {
            if fog.maxs.sub(fog.mins).length() > biggest.maxs.sub(biggest.mins).length() {
                biggest = fog;
            }
        }
        middle = biggest.mins.lerp(biggest.maxs, 0.5);
        eye = overlook(level, middle, biggest.maxs.z);
        if eye is not None {
            shoot(renderer, drawing, level, world, eye, 0.3, -0.9, "fog_" + name + "_above.png");
        }
        inside = Vec3(x=middle.x, y=middle.y, z=biggest.maxs.z - 8.0);
        if not level.collision.trace_point(inside, inside).start_solid {
            shoot(renderer, drawing, level, world, inside, 0.3, 0.0, "fog_" + name + "_inside.png");
        }
        drawing.close();
        print("FOG PASS", name);
    }
    renderer.close();
}
