def signal_for(world: World, level: Level, match_fields: dict[str, str]) -> Signal;
def run(world: World, level: Level, player: Player, seconds: float);

def nearest_monster(fiends: list[Opponent], origin: Vec3) -> Opponent;

def exit_request(world: World) -> str;

def open_map(game: str, name: str, skill: int = 1) -> tuple[World, Level, Player];

with entry {
    (world, level, player) = open_map("q1", "e1m7");
    exits = [world ->:HasExit:->][?:LevelExit];
    assert len(exits) == 1 and exits[0].destination == "start";
    box = exits[0].volume.bounds[0];
    centre = box.mins.lerp(box.maxs, 0.5);
    relay = signal_for(world, level, {"targetname": "t18"});
    touched = world spawn ExitTick(
        start=centre, finish=centre, dt=0.01, inventory=player.inventory
    );
    assert touched.request == "start" and touched.intermission;
    print("FLOW e1m7 exit", touched.request, "relay t18 fired", relay.enabled);
    (world, level, player) = open_map("q2", "jail1");
    signal_for(world, level, {"target": "t60", "classname": "trigger_multiple"}) spawn Fire(
        emit=False
    );
    request = exit_request(world);
    assert request == "jail2$jail1";
    print("FLOW jail1 exit", request);
    (world, level, player) = open_map("q2", "base2");
    signal_for(world, level, {"targetname": "t4", "classname": "trigger_relay"}) spawn Fire(
        emit=False
    );
    assert not exit_request(world);
    run(world, level, player, 1.2);
    request = exit_request(world);
    assert request == "eou1_.cin+*bunk1$start";
    print("FLOW base2 exit", request);
    (world, level, player) = open_map("q2", "boss1");
    gate = signal_for(world, level, {"target": "t158", "classname": "trigger_once"});
    gate spawn Fire(emit=False);
    gate spawn Fire(emit=False);
    world spawn TargetTick(
        player=player, collision=level.collision, state=CombatState(game="q2"), dt=0.01
    );
    sparks = len(particle_field(world).fresh);
    assert sparks > 0;
    run(world, level, player, 1.2);
    request = exit_request(world);
    assert request == "boss2$start";
    print("FLOW boss1 exit", request, "teleport sparks", sparks);
    for scenario in [("lab", "e1", "t340"), ("mine2", "p3", "t14")] {
        (world, level, player) = open_map("q2", scenario[0]);
        lift: Train | None = None;
        for train in [world ->:HasTrain:->][?:Train] {
            if level.bsp.entities[train.activation.entities[0]].fields.get("targetname", "")
                == scenario[2]
            {
                lift = train;
            }
        }
        assert lift is not None;
        start = lift.current.name;
        button = signal_for(world, level, {"classname": "func_button", "pathtarget": scenario[1]});
        button.pending += 1;
        run(world, level, player, 8.0);
        assert lift.current.name == scenario[1] and not lift.running;
        print(
            "FLOW", scenario[0], "elevator", start, "->", lift.current.name, "motion", lift.motion.z
        );
    }
    (world, level, player) = open_map("q1", "e1m3", 2);
    populate_opponents(world, level, game_directory("q1"));
    player.pos = Vec3(x=1300.0, y=600.0, z=600.0);
    fiends = [world ->:HasOpponent:->][?:Opponent];
    guards = [
        nearest_monster(fiends, Vec3(x=1288.0, y=920.0, z=584.0)),
        nearest_monster(fiends, Vec3(x=1408.0, y=920.0, z=584.0)),
    ];
    closet = [
        nearest_monster(fiends, Vec3(x=1392.0, y=1272.0, z=584.0)),
        nearest_monster(fiends, Vec3(x=1496.0, y=1272.0, z=584.0)),
    ];
    shambler = nearest_monster(fiends, Vec3(x=1288.0, y=1288.0, z=584.0));
    state = CombatState(game="q1");
    for guard in guards {
        damage_opponent(guard, 10000, player.inventory, state);
    }
    run(world, level, player, 0.5);
    assert closet[0] is not closet[1];
    for fiend in closet {
        assert fiend.pos.y < 1000.0;
        print("FLOW e1m3 fiend arrived at", int(fiend.pos.x), int(fiend.pos.y), int(fiend.pos.z));
    }
    assert shambler.pos.y > 1200.0;
    for fiend in closet {
        damage_opponent(fiend, 10000, player.inventory, state);
    }
    run(world, level, player, 0.5);
    assert shambler.pos.y < 1000.0;
    print(
        "FLOW e1m3 shambler arrived at",
        int(shambler.pos.x),
        int(shambler.pos.y),
        int(shambler.pos.z),
    );
    print("CAMPAIGN FLOW SMOKE PASS");
}
