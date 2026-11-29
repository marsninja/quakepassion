impl death_rule(game: str) -> DeathRule {
    if game == "q1" {
        return DeathRule(
            lying=BodyForm(eye_height=-8.0),
            tossed=True,
            kick=300.0,
            sequences=[1.0, 0.8, 1.4, 0.8, 0.8, 0.8],
            weapon_sequences={"axe": 0.8},
            release_first=True,
            looks=True,
            gibs=gib_rule("q1", "player"),
            head=BodyForm(eye_height=-16.0),
            head_thrown=True,
            head_bounce=0.5,
        );
    }
    if game == "q2" {
        return DeathRule(
            lying=BodyForm(top_drop=28.0, eye_height=-2.0),
            delay=1.0,
            latches=True,
            any_key=True,
            gibs=gib_rule("q2", "player"),
            shootable=True,
            head=BodyForm(top_drop=40.0, eye_height=-16.0, lift=56.0),
            head_thrown=True,
            head_keeps_speed=True,
            head_drags=False,
        );
    }
    if game == "q3" {
        return DeathRule(
            lying=BodyForm(top_drop=40.0, eye_height=-16.0),
            delay=1.7,
            forced=20.0,
            gibs=gib_rule("q3", "player"),
            shootable=True,
            whole_in_void=True,
            head=BodyForm(top_drop=40.0, eye_height=-16.0),
        );
    }
    return DeathRule(tossed=True, kick=300.0, delay=1.0, release_first=True, looks=True);
}

impl prepare_death(player: Player, game: str, world: World | None = None, directory: str = "") {
    fallen = Mortality(rule=death_rule(game));
    player +>:HasMortality:+> fallen;
    gibs = fallen.rule.gibs;
    if gibs is None or world is None {
        return;
    }
    resources: dict[str, ModelResource] = {};
    for resource in [world ->:HasModelResource:->][?:ModelResource] {
        if resource.name.startswith("gib:") {
            resources[resource.name] = resource;
        }
    }
    catalog = AssetCatalog(game=game, directory=directory);
    try {
        if not link_gibs(world, player, gibs, catalog.source(game), game, resources) {
            fallen.rule.gibs = None;
        }
    } except Exception {
        fallen.rule.gibs = None;
    } finally {
        catalog.close();
    }
}
