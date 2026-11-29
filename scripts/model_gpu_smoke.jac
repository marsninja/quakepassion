import os;

with entry {
    home = os.getenv("HOME", "");
    games = ["q1", "q2", "q3"];
    directories = [
        home + "/quake-assets/id1",
        home + "/quake-assets/baseq2",
        home + "/quake-assets/baseq3",
    ];
    paths = [
        "progs/soldier.mdl",
        "models/monsters/soldier/tris.md2",
        "models/players/sarge/upper.md3",
    ];
    firsts = [1, 3, 110];
    renderer = Renderer();
    renderer.open_window();
    drawings: list[ModelRenderer] = [];
    shell = ModelRenderer();
    for g in range(len(games)) {
        library = AssetLibrary(game=games[g]);
        library.open(directories[g]);
        loaded = player_part(library, "upper") if games[g] == "q3" else library.model(paths[g]);
        drawing = ModelRenderer();
        drawing.upload(loaded.model, loaded.skins);
        drawings.append(drawing);
        if games[g] == "q3" {
            stages = library.pk3.model_stages("powerups/quad");
            assert stages;
            shell.upload(
                AnimatedModel(surfaces=[AnimatedSurface(name="powerups/quad", stages=stages)]),
                [stages[0].texture],
            );
        }
        library.close();
        print(
            "MODEL",
            paths[g],
            "frames",
            drawing.frame_count,
            "keyframes",
            drawing.keyframes,
            "corners",
            drawing.counts,
        );
    }
    light = Illumination(
        enabled=True,
        ambient=Vec3(x=0.35, y=0.3, z=0.3),
        directed=Vec3(x=0.6, y=0.6, z=0.5),
        direction=Vec3(x=0.5, y=-0.5, z=0.7).normalized(),
    );
    eye = Vec3(x=-170.0);
    fog_image = upload_fog_image();
    fog = FogVolume(
        mins=Vec3(x=-100.0, y=-120.0, z=-100.0),
        maxs=Vec3(x=100.0, y=-40.0, z=20.0),
        has_surface=True,
        inward=Vec3(z=-1.0),
        offset=-45.0,
        color=Vec3(x=0.3, y=0.5, z=0.2),
        depth=60.0,
    );
    yaw = 2.6;
    world = World();
    sparks = particle_field(world);
    for i in range(60) {
        kind = i % 3;
        spark_spray(
            sparks,
            Vec3(
                x=-40.0 + float(i % 7) * 3.0,
                y=-20.0 + float(i) * 0.8,
                z=-40.0 + float((i * 5) % 9) * 2.5,
            ),
            Vec3(x=1.0),
            [11146255, 13810065, 16756800][kind],
            1,
        );
    }
    for name in ["gpu", "cpu"] {
        renderer.cubes.checked = True;
        renderer.cubes.legacy = name == "cpu";
        for frame in range(3) {
            renderer.begin_frame(eye, 0.0, 0.0);
            for i in range(len(drawings)) {
                origin = Vec3(y=40.0 - float(i) * 40.0, z=25.0);
                if name == "gpu" {
                    drawings[i].draw(
                        origin,
                        yaw,
                        firsts[i],
                        firsts[i] + 1,
                        0.5,
                        eye=eye,
                        illumination=light,
                        basis=model_basis(yaw, 0.0),
                    );
                    drawings[i].draw(
                        origin.add(Vec3(z=-60.0)),
                        yaw,
                        firsts[i],
                        firsts[i] + 1,
                        0.25,
                        eye=eye,
                        seconds=1.3,
                        alpha=0.5,
                    );
                } else {
                    drawings[i].draw_immediate(
                        origin,
                        yaw,
                        firsts[i],
                        firsts[i] + 1,
                        0.5,
                        eye=eye,
                        illumination=light,
                        basis=model_basis(yaw, 0.0),
                    );
                    drawings[i].draw_immediate(
                        origin.add(Vec3(z=-60.0)),
                        yaw,
                        firsts[i],
                        firsts[i] + 1,
                        0.25,
                        eye=eye,
                        seconds=1.3,
                        alpha=0.5,
                    );
                }
            }
            q3 = drawings[2];
            spot = Vec3(y=-80.0, z=-5.0);
            if name == "gpu" {
                q3.draw(spot, yaw, 110, 111, 0.5, eye=eye, illumination=light);
                q3.draw(
                    spot,
                    yaw,
                    110,
                    111,
                    0.5,
                    eye=eye,
                    seconds=1.3,
                    illumination=light,
                    overlay=shell,
                );
                q3.draw(
                    spot.add(Vec3(z=-55.0)),
                    yaw,
                    110,
                    111,
                    0.5,
                    eye=eye,
                    illumination=light,
                    fog=fog,
                    fog_image=fog_image,
                );
            } else {
                q3.draw_immediate(spot, yaw, 110, 111, 0.5, eye=eye, illumination=light);
                q3.draw_immediate(
                    spot,
                    yaw,
                    110,
                    111,
                    0.5,
                    eye=eye,
                    seconds=1.3,
                    illumination=light,
                    overlay=shell,
                );
                q3.draw_immediate(
                    spot.add(Vec3(z=-55.0)),
                    yaw,
                    110,
                    111,
                    0.5,
                    eye=eye,
                    illumination=light,
                    fog=fog,
                    fog_image=fog_image,
                );
            }
            renderer.draw_projectiles(world);
            renderer.end_scene();
            if frame == 2 {
                renderer.screenshot("model_gpu_smoke_" + name + ".png");
            }
            renderer.end_frame();
        }
    }
    for drawing in drawings {
        drawing.close();
    }
    shell.close();
    renderer.close();
    print("MODEL GPU SMOKE DONE");
}
