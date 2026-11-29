impl signal_for(world: World, level: Level, match_fields: dict[str, str]) -> Signal {
    for index in range(len(level.bsp.entities)) {
        fields = level.bsp.entities[index].fields;
        if all([fields.get(key, "") == value for (key, value) in match_fields.items()]) {
            for signal in [world ->:HasSignal:->][?:Signal] {
                if index in signal.entities {
                    return signal;
                }
            }
        }
    }
    raise ValueError("No signal for " + str(match_fields));
}

impl run(world: World, level: Level, player: Player, seconds: float) {
    dt = 1.0 / 60.0;
    for i in range(int(seconds / dt)) {
        world spawn SignalTick(dt=dt, inventory=player.inventory);
        world spawn TrainTick(bsp=level.bsp, collision=level.collision, dt=dt);
        world spawn DoorTick(
            bsp=level.bsp,
            collision=level.collision,
            player_origin=player.pos,
            dt=dt,
            touching=False,
        );
        world spawn TraversalTick(
            player=player, collision=level.collision, start=player.pos, dt=dt, touching=False
        );
        world spawn TeleportMonsters(collision=level.collision, dt=dt, player=player);
    }
}

impl nearest_monster(fiends: list[Opponent], origin: Vec3) -> Opponent {
    best = fiends[0];
    for enemy in fiends {
        if enemy.pos.sub(origin).length() < best.pos.sub(origin).length() {
            best = enemy;
        }
    }
    return best;
}

impl exit_request(world: World) -> str {
    hit = world spawn ExitTick(start=Vec3(), finish=Vec3(), dt=0.01);
    return hit.request;
}

impl open_map(game: str, name: str, skill: int = 1) -> tuple[World, Level, Player] {
    world = World();
    level = load_level(world, game_directory(game), name, game, skill);
    return (world, level, Player(pos=Vec3(z=-100000.0), health=100));
}
