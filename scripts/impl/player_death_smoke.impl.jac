impl run_for(app: App, seconds: float) {
    for frame in range(int(seconds * 20.0 + 0.5)) {
        assert app.step();
    }
}

impl enter(app: App, game: str, name: str) {
    app.load_destination(game, name);
    assert not app.menu.opened, app.menu.message;
    assert app.walking;
    contest = match_of(app.world);
    if contest is not None {
        contest.warmup = 0.0;
    }
    for enemy in [app.world ->:HasOpponent:->][?:Opponent] {
        enemy.attack_wait = 100000.0;
    }
    run_for(app, 0.5);
}

impl plain_door(app: App) -> Door | None {
    for door in [app.world ->:HasDoor:->][?:Door] {
        if door.kind == "door"
            and door.enabled
            and door.automatic
            and not door.keys
            and not door.toggle
            and door.max_health == 0
            and door.hold_time >= 0.0
            and door.state == "closed"
        {
            return door;
        }
    }
    return None;
}
