impl tick(app: App) {
    app.physics_clock.accumulator = app.physics_clock.tick_rate;
    app.skip_time = True;
    assert app.step();
}

impl shoot(app: App, name: str) {
    for i in range(3) {
        app.render_frame();
    }
    app.renderer.screenshot(".jac/screenshots/flow/" + name);
    print("FLOW SHOT", name);
}

impl enter_exit(app: App) {
    exits = [app.world ->:HasExit:->][?:LevelExit];
    assert exits;
    box = exits[0].volume.bounds[0];
    centre = box.mins.lerp(box.maxs, 0.5);
    app.player.pos = centre.add(Vec3(z=app.level.collision.eye_height));
    app.player.velocity = Vec3();
}
