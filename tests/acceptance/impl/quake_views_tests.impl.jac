impl check_views(game: str) {
    maps = os.getenv("QP_VIEW_MAPS", "").split() or VIEW_MAPS[game];
    binary = game_binary();
    output = Path(".jac/screenshots").resolve() / game;
    for name in maps {
        assert name and all(c.isalnum() or c in "_-" for c in name), "Use a map basename";
        destination = output / name;
        destination.mkdir(parents=True, exist_ok=True);
        env: dict[str, str] = dict(os.environ);
        env.update({"QP_SMOKE": "1", "QP_MAP": name, "QP_GAME": game});
        env.pop("QP_GRAYBOX", None);
        suffixes = ["pvs", "all", "turn", "moved_pvs", "moved_all"];
        for suffix in suffixes {
            (destination / f"qp_quake_{suffix}.png").unlink(missing_ok=True);
        }
        proc = subprocess.run(
            [str(binary)],
            cwd=str(destination),
            env=env,
            capture_output=True,
            text=True,
            timeout=180,
        );
        (destination / "run.log").write_text(proc.stdout + proc.stderr);
        assert proc.returncode == 0, f"{name} failed; see {destination / 'run.log'}";
        images: dict[str, PngImage] = {};
        for suffix in suffixes {
            source = destination / f"qp_quake_{suffix}.png";
            images[suffix] = check_image(source);
            os.replace(str(source), str(destination / f"{suffix}.png"));
        }
        for prefix in ["", "moved_"] {
            changed = different_pixels(images[prefix + "pvs"], images[prefix + "all"]);
            allowed = scaled_pixels(images[prefix + "pvs"], 16);
            assert changed
                <= allowed, f"{name}: {changed} PVS pixel differences at {prefix or 'spawn'} (at "
                f"most {allowed})";
            total = images[prefix + "pvs"].width * images[prefix + "pvs"].height;
            print(f"  {name} {prefix or 'spawn'}: {changed} / {total} pixels differ", flush=True);
        }
        assert different_pixels(images["pvs"], images["turn"])
            > 0, f"{name}: camera turn had no effect";
        assert different_pixels(images["pvs"], images["moved_pvs"])
            > 0, f"{name}: flight had no effect";
        print(
            name + ": textured frames, camera movement, and PVS on/off comparison passed",
            flush=True,
        );
        for line in proc.stdout.splitlines() {
            if line.startswith(("PVS ", "ALL ", "MOVED ")) {
                print("  " + line, flush=True);
            }
        }
    }
}
