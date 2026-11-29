import math;
import from pathlib { Path }
def curve_triangles(level: Level, drawing: QuakeRenderer) -> int;

with entry {
    renderer = Renderer();
    renderer.open_window();
    for name in ["q3dm1", "q3dm7", "q3dm17"] {
        world = World();
        level = load_level(world, game_directory("q3"), name, "q3");
        drawing = QuakeRenderer();
        drawing.upload(level);
        eye = Vec3();
        yaw = 0.0;
        for entity in level.bsp.entities {
            if entity.fields.get("classname", "") == "info_player_deathmatch" {
                parts = entity.fields.get("origin", "0 0 0").split();
                eye = Vec3(x=float(parts[0]), y=float(parts[1]), z=float(parts[2]) + 26.0);
                yaw = math.radians(float(entity.fields.get("angle", "0") or "0"));
                break;
            }
        }
        counts: list[int] = [];
        shots: list[str] = [];
        for (label, allowance) in [
            ("default", CURVE_LOD_ERROR),
            ("full", 1000000000.0),
            ("coarse", -1.0),
        ] {
            drawing.lod_curve_error = allowance;
            for frame in range(3) {
                renderer.begin_frame(eye, yaw, 0.0);
                drawing.view_forward = forward_from(yaw, 0.0);
                drawing.draw(level, level.visible(world, eye, True), eye);
                renderer.end_scene();
                renderer.end_frame();
            }
            shot = "patch_lod_" + name + "_" + label + ".png";
            renderer.screenshot(shot);
            shots.append(shot);
            patches = 0;
            for view in drawing.views {
                if view.used == drawing.view_clock {
                    patches = len(view.curves);
                }
            }
            counts.append(curve_triangles(level, drawing));
            print(
                "PATCH LOD",
                name,
                label,
                "patches in view",
                patches,
                "triangles",
                counts[-1],
                "->",
                shot,
            );
        }
        assert counts[2] <= counts[0] and counts[0] <= counts[1] and counts[2] < counts[1];
        thinned = different_pixels(read_png(Path(shots[1])), read_png(Path(shots[2])));
        kept = different_pixels(read_png(Path(shots[1])), read_png(Path(shots[0])));
        print("PATCH LOD", name, "pixels full to coarse", thinned, "full to default", kept);
        assert thinned > 0;
        drawing.close();
    }
    renderer.close();
    print("PATCH LOD SMOKE PASS");
}
