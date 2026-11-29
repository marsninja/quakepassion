impl select_map(app: App, name: str) {
    target = -1;
    for i in range(len(app.menu.maps)) {
        if app.menu.maps[i] == name {
            target = i;
        }
    }
    assert target >= 0;
    while app.menu.selected < target {
        key(app, 264);
    }
    while app.menu.selected > target {
        key(app, 265);
    }
    click(app, 400, 219 + (target - app.menu.offset) * 30);
}

impl setting(app: App, row: int, right: bool = True) {
    click(app, (915 if right else 840) + app.menu.ox, 163 + row * 28 + app.menu.oy);
}
