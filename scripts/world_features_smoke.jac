import math;
import os;
def shows(level: Level, index: int, feature: str) -> bool;
def vantage(level: Level, middle: Vec3, facing: Vec3) -> Vec3 | None;

with entry {
    renderer = Renderer();
    renderer.open_window();
    cases: list[list[str]] = [
        ["q1", "e1m1", "liquid,sky,animated,style"],
        ["q1", "e1m3", "liquid,sky,style"],
        ["q2", "base1", "liquid,flowing,translucent,animated,style,skybox"],
        ["q2", "q2dm1", "liquid,translucent"],
        ["q2", "space", "skybox"],
        ["q2", "boss2", "skybox"],
        ["q3", "q3dm1", "scroll,pulse,sprite,wave,chrome"],
        ["q3", "q3dm7", "scroll,pulse,sprite,wave,chrome"],
        ["q3", "q3dm12", "scroll,pulse,sprite,wave"],
        ["q3", "q3dm0", "equal"],
        ["q3", "q3dm11", "equal"],
        ["q3", "q3tourney2", "equal"],
    ];
    wanted = os.getenv("QP_FEATURE_GAMES", "");
    for scenario in cases {
        game = scenario[0];
        name = scenario[1];
        if wanted and game not in wanted.split(",") {
            continue;
        }
        world = World();
        level = load_level(world, game_directory(game), name, game);
        drawing = QuakeRenderer();
        drawing.upload(level);
        styles = [world ->:HasLightStyles:->][?:LightStyles];
        if styles {
            for tick in range(7) {
                world spawn LightStyleTick(dt=0.1);
            }
            drawing.animate_styles(level, styles[0].values);
        }
        for feature in scenario[2].split(",") {
            found = -1;
            eye = Vec3();
            middle = Vec3();
            for index in range(len(level.bsp.faces)) {
                if found >= 0 or not shows(level, index, feature) {
                    continue;
                }
                candidate = level.bsp.faces[index];
                center = Vec3();
                for v in candidate.vertices {
                    center = center.add(v);
                }
                center = center.scale(1.0 / float(len(candidate.vertices)));
                facing = candidate.normal if candidate.normal.length() > 0.5 else Vec3(z=1.0);
                spot = vantage(level, center, facing);
                if spot is not None {
                    found = index;
                    eye = spot;
                    middle = center;
                }
            }
            if found < 0 {
                print("WORLD FEATURE", game, name, feature, "none");
                continue;
            }
            face = level.bsp.faces[found];
            toward = middle.sub(eye);
            yaw = math.atan2(toward.y, toward.x);
            pitch = math.atan2(toward.z, math.sqrt(toward.x * toward.x + toward.y * toward.y));
            for frame in range(3) {
                drawing.time = 2.3 + float(frame) * 0.05;
                renderer.begin_frame(eye, yaw, pitch);
                drawing.view_forward = forward_from(yaw, pitch);
                drawing.draw(level, level.visible(world, eye, False), eye);
                renderer.end_scene();
                renderer.end_frame();
            }
            shot = "world_" + name + "_" + feature + ".png";
            renderer.screenshot(shot);
            print(
                "WORLD FEATURE",
                game,
                name,
                feature,
                "face",
                found,
                level.bsp.textures[face.texture].name,
                "->",
                shot,
            );
        }
        drawing.close();
    }
    renderer.close();
    print("WORLD FEATURES PASS");
}
