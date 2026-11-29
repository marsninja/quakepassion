impl shoot(app: App, game: str, following: str, name: str, black: bool = False) {
    for attempt in range(2) {
        app.loading_black = black;
        app.draw_loading(game, following);
    }
    app.renderer.screenshot(".jac/screenshots/loading/" + name);
    print("LOADING SHOT", name);
}
