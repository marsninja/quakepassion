impl frame(app: App) {
    app.physics_clock.accumulator = app.physics_clock.tick_rate;
    app.skip_time = True;
    assert app.step();
}
