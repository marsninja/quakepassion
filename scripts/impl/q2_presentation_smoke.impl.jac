impl shoot(app: App, name: str) {
    for i in range(3) {
        app.render_frame();
    }
    app.renderer.screenshot(".jac/screenshots/q2hud/" + name);
    print("Q2HUD SHOT", name);
}

impl tick(app: App) {
    app.physics_clock.accumulator = app.physics_clock.tick_rate;
    app.skip_time = True;
    assert app.step();
}
