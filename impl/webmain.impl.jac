impl boot -> int {
    app = launch_app([]);
    app.start();
    web_app = app;
    return 1;
}

impl frame -> int {
    app = web_app;
    if app is None {
        return 0;
    }
    if app.frame() {
        return 1;
    }
    app.stop();
    web_app = None;
    return 0;
}
