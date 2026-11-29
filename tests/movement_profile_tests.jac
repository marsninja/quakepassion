import math;

glob MP_TICK: float = 1.0 / 120.0;
def mp_mins -> Vec3;

def mp_maxs -> Vec3;
def mp_floor(reach: float = 4000.0) -> CollisionMap;
def mp_standing(x: float = 0.0, velocity: Vec3 = Vec3()) -> Player;

test "each game rubs its own ground friction off a slide" {
    for row in [("q1", 290.0), ("q2", 285.0), ("q3", 285.0)] {
        player = mp_standing(velocity=Vec3(x=300.0));
        player spawn MovePlayer(collision=mp_floor(), profile=movement_profile(row[0]));
        assert player.grounded and abs(player.velocity.x - row[1]) < 0.01;
    }
}

test "Q1 doubles its friction over a drop-off ahead" {
    collision = mp_floor(20.0);
    player = mp_standing(10.0, Vec3(x=300.0));
    player spawn MovePlayer(collision=collision, profile=movement_profile("q1"));
    assert abs(player.velocity.x - 280.0) < 0.01;
    player = mp_standing(10.0, Vec3(x=-300.0));
    player spawn MovePlayer(collision=collision, profile=movement_profile("q1"));
    assert abs(player.velocity.x + 290.0) < 0.01;
}

test "Q1 air control steers at full strength toward a 30 unit wish" {
    for row in [("q1", 320.0 * 10.0 / 120.0), ("q2", 320.0 / 120.0), ("q3", 320.0 / 120.0)] {
        player = Player(pos=Vec3(z=1000.0), velocity=Vec3(x=320.0));
        player spawn MovePlayer(
            collision=CollisionMap(), wish=Vec3(y=1.0), profile=movement_profile(row[0])
        );
        assert abs(player.velocity.y - row[1]) < 0.001;
        assert abs(player.velocity.x - 320.0) < 0.001;
    }
    player = Player(pos=Vec3(z=100000.0), velocity=Vec3(x=320.0));
    for i in range(120) {
        heading = Vec3(x=player.velocity.x, y=player.velocity.y).normalized();
        player spawn MovePlayer(
            collision=CollisionMap(),
            wish=Vec3(x=-heading.y, y=heading.x),
            profile=movement_profile("q1"),
        );
    }
    assert Vec3(x=player.velocity.x, y=player.velocity.y).length() > 420.0;
}

test "each game's run and crouch speeds" {
    for row in [("q1", 320.0, 320.0), ("q2", 300.0, 100.0), ("q3", 320.0, 80.0)] {
        rules = movement_profile(row[0]);
        collision = mp_floor();
        collision.eye_height = rules.stand_eye_height;
        player = Player(pos=Vec3(z=24.03125 + rules.stand_eye_height), grounded=True);
        player spawn SetStance(collision=collision, profile=rules, crouch=False, dt=MP_TICK);
        assert player.walk_speed == row[1];
        for i in range(240) {
            player spawn MovePlayer(collision=collision, wish=Vec3(x=1.0), profile=rules);
        }
        assert player.grounded and abs(player.velocity.x - row[1]) < 0.01;
        for i in range(240) {
            player spawn SetStance(collision=collision, profile=rules, crouch=True, dt=MP_TICK);
            player spawn MovePlayer(collision=collision, wish=Vec3(x=1.0), profile=rules);
        }
        assert player.crouched == (row[0] != "q1");
        assert abs(player.velocity.x - row[2]) < 0.01;
    }
    for falling in [("q2", 100.0 / 120.0), ("q3", 320.0 / 120.0)] {
        player = Player(pos=Vec3(z=1000.0), crouched=True);
        player spawn MovePlayer(
            collision=CollisionMap(), wish=Vec3(x=1.0), profile=movement_profile(falling[0])
        );
        assert abs(player.velocity.x - falling[1]) < 0.001;
    }
}

test "Q3 wading slows the walk by the water's depth" {
    for row in [("q1", 320.0), ("q2", 320.0), ("q3", 320.0 * (1.0 - 0.5 / 3.0))] {
        player = mp_standing();
        for i in range(360) {
            player spawn MovePlayer(
                collision=mp_floor(),
                wish=Vec3(x=1.0),
                water_depth=1,
                profile=movement_profile(row[0]),
            );
        }
        assert abs(player.velocity.x - row[1]) < 0.01;
    }
}

test "each game swims at its own speed and sinks at its own drift" {
    for row in [("q1", 224.0, 42.0), ("q2", 150.0, 30.0), ("q3", 160.0, 60.0)] {
        rules = movement_profile(row[0]);
        swimmer = Player(pos=Vec3(z=1000.0), walk_speed=rules.max_speed);
        for i in range(360) {
            swimmer spawn MovePlayer(
                collision=CollisionMap(), water_depth=3, swim_wish=Vec3(x=1.0), profile=rules
            );
        }
        assert abs(swimmer.velocity.length() - row[1]) < 0.01;
        sinker = Player(pos=Vec3(z=1000.0), walk_speed=rules.max_speed);
        for i in range(600) {
            sinker spawn MovePlayer(collision=CollisionMap(), water_depth=3, profile=rules);
        }
        assert abs(sinker.velocity.z + row[2]) < 0.01;
    }
}

test "Q1 and Q2 swimmers jump up out of the depths while Q3 ones do not" {
    for game in ["q1", "q2", "q3"] {
        swimmer = Player(pos=Vec3(z=1000.0), liquid_kind=1);
        swimmer spawn MovePlayer(
            collision=CollisionMap(), water_depth=3, jump=True, profile=movement_profile(game)
        );
        assert (swimmer.velocity.z > 90.0) == (game != "q3");
    }
    held = Player(pos=Vec3(z=1000.0), liquid_kind=1, jump_held=True);
    held spawn MovePlayer(
        collision=CollisionMap(), water_depth=3, jump=True, profile=movement_profile("q2")
    );
    assert held.velocity.z < 0.0;
    lava = Player(pos=Vec3(z=1000.0), liquid_kind=3);
    lava spawn MovePlayer(
        collision=CollisionMap(), water_depth=3, jump=True, profile=movement_profile("q1")
    );
    assert lava.velocity.z > 45.0 and lava.velocity.z < 50.0;
}

def mp_ladder(top: float) -> CollisionMap;

test "Q2 ladders climb looking up or down while pressing forward" {
    rules = movement_profile("q2");
    collision = mp_ladder(4000.0);
    player = Player(pos=Vec3(x=15.9, z=24.03125 + 22.0), pitch=0.5, walk_speed=300.0);
    climbed = False;
    for i in range(120) {
        moved = player spawn MovePlayer(collision=collision, wish=Vec3(x=1.0), profile=rules);
        climbed = climbed or moved.climbing;
    }
    assert climbed and player.velocity.z > 150.0 and player.velocity.z < 210.0;
    assert player.pos.z > 24.0 + 22.0 + 150.0;
    for i in range(60) {
        player spawn MovePlayer(collision=collision, profile=rules);
    }
    height = player.pos.z;
    for i in range(60) {
        player spawn MovePlayer(collision=collision, profile=rules);
    }
    assert player.velocity.z == 0.0 and abs(player.pos.z - height) < 0.001;
    player spawn MovePlayer(collision=collision, command=Vec3(z=-1.0), profile=rules);
    assert player.velocity.z < 0.0;
    player.pitch = -0.5;
    for i in range(60) {
        player spawn MovePlayer(collision=collision, wish=Vec3(x=1.0), profile=rules);
    }
    assert player.velocity.z < -150.0 and player.velocity.z > -210.0;
    for game in ["q1", "q3"] {
        strider = Player(pos=Vec3(x=15.9, z=24.03125 + 22.0), pitch=0.5, grounded=True);
        for i in range(60) {
            strider spawn MovePlayer(
                collision=collision, wish=Vec3(x=1.0), profile=movement_profile(game)
            );
        }
        assert strider.grounded and abs(strider.pos.z - 46.03125) < 0.001;
    }
}

test "Q2 climbs off the top of a ladder onto its ledge" {
    rules = movement_profile("q2");
    collision = mp_ladder(100.0);
    player = Player(pos=Vec3(x=15.9, z=24.03125 + 22.0), pitch=0.5, walk_speed=300.0);
    for i in range(480) {
        player spawn MovePlayer(collision=collision, wish=Vec3(x=1.0), profile=rules);
    }
    assert player.grounded and player.pos.x > 48.0;
    assert abs(player.pos.z - (124.03125 + 22.0)) < 0.001;
}

test "Q2 currents carry swimmers and waders, and conveyors walkers" {
    swimmer = Player(pos=Vec3(z=1000.0), walk_speed=300.0);
    for i in range(360) {
        swimmer spawn MovePlayer(
            collision=CollisionMap(),
            water_depth=3,
            current=Vec3(x=1.0),
            profile=movement_profile("q2"),
        );
    }
    assert swimmer.velocity.x > 140.0 and swimmer.velocity.x < 150.0;
    still = Player(pos=Vec3(z=1000.0));
    still spawn MovePlayer(
        collision=CollisionMap(), water_depth=3, current=Vec3(x=1.0), profile=movement_profile("q3")
    );
    assert still.velocity.x == 0.0;
    wader = mp_standing();
    wader.walk_speed = 300.0;
    for i in range(240) {
        wader spawn MovePlayer(
            collision=mp_floor(),
            water_depth=1,
            current=Vec3(y=-1.0),
            profile=movement_profile("q2"),
        );
    }
    assert wader.grounded and abs(wader.velocity.y + 200.0) < 0.01;
    belt = mp_floor();
    belt.hulls[0].conveyor = Vec3(y=1.0);
    rider = mp_standing();
    rider.walk_speed = 300.0;
    for i in range(240) {
        rider spawn MovePlayer(collision=belt, profile=movement_profile("q2"));
    }
    assert abs(rider.velocity.y - 100.0) < 0.01;
}

test "Q1 rubs speed off a wall the view faces" {
    collision = mp_floor();
    collision.add_box(
        Vec3(x=32.0, y=-4000.0, z=-64.0),
        Vec3(x=64.0, y=4000.0, z=4000.0),
        Vec3(),
        mp_mins(),
        mp_maxs(),
    );
    collision.reindex();
    along: dict[str, float] = {};
    for game in ["q1", "q2"] {
        player = mp_standing(15.0, Vec3(x=200.0, y=200.0));
        player spawn MovePlayer(
            collision=collision,
            wish=Vec3(x=1.0, y=1.0).normalized(),
            profile=movement_profile(game),
        );
        along[game] = player.velocity.y;
    }
    assert along["q2"] > 190.0 and along["q1"] < along["q2"] * 0.6;
}

test "Q3 knockback skids without friction; Q1 and Q2 rub it off" {
    for row in [("q3", True), ("q2", False), ("q1", False)] {
        player = mp_standing(velocity=Vec3(x=300.0));
        player.knockback_time = 0.1;
        player spawn MovePlayer(collision=mp_floor(), profile=movement_profile(row[0]));
        assert (player.velocity.x > 299.0) == row[1];
    }
}

def mp_brush_map(game: str, contents: int) -> Bsp;

test "Q2 brush contents mark ladders and conveyors for traces" {
    ladder = build_brush_collision(mp_brush_map("q2", 0x28030000));
    hit = ladder.trace(Vec3(x=-40.0), Vec3(x=0.0));
    assert hit.fraction < 1.0 and hit.climbable and hit.conveyor is None;
    plain = build_brush_collision(mp_brush_map("q3", 0x20000001));
    assert not plain.trace(Vec3(x=-40.0), Vec3(x=0.0)).climbable;
    window = build_brush_collision(mp_brush_map("q2", 0x18800002));
    belt = window.trace(Vec3(z=80.0), Vec3(z=0.0)).conveyor;
    assert belt is not None and belt.z == -1.0 and belt.x == 0.0;
}

test "Q2 water currents reach the immersion at the feet" {
    level = Level(active=True, bsp=mp_brush_map("q2", 0x18080020));
    level.liquids = load_liquids(level.bsp);
    state = level.immersion(Vec3(z=45.0));
    assert state.depth >= 1 and state.kind == 1;
    assert state.current.y == 1.0 and state.current.x == 0.0 and state.current.z == 0.0;
    dry = level.immersion(Vec3(z=200.0));
    assert dry.depth == 0 and dry.current.length() == 0.0;
    arena = Level(active=True, bsp=mp_brush_map("q3", 0x80020));
    arena.liquids = load_liquids(arena.bsp);
    wet = arena.immersion(Vec3(z=45.0));
    assert wet.depth >= 1 and wet.current.length() == 0.0;
}

test "monsters keep the shared walk" {
    rules = movement_profile("");
    assert rules.max_speed == 320.0 and rules.friction == 6.0;
    assert rules.air_accelerate == 1.0 and rules.swim_accelerate == 4.0;
    assert not rules.climbs_ladders and not rules.can_duck;
    strider = mp_standing();
    for i in range(240) {
        strider spawn MovePlayer(collision=mp_floor(), wish=Vec3(x=1.0), profile=MovementProfile());
    }
    assert abs(strider.velocity.x - 320.0) < 0.01;
}

test "move commands wish each game's walk and run speeds" {
    for (game, top) in [("q1", 320.0), ("q2", 300.0)] {
        rules = movement_profile(game);
        assert rules.command_speed(0.5, 0.0, 0.0, False, 400.0, top) == 200.0;
        assert rules.command_speed(1.0, 0.0, 0.0, False, 400.0, top) == top;
        diagonal = rules.command_speed(0.5, 0.5, 0.0, False, 400.0, top);
        assert abs(diagonal - min(top, 200.0 * math.sqrt(2.0))) < 0.001;
        assert rules.command_speed(0.5, 0.0, 1.0, False, 400.0, top) == 200.0;
    }
    q3 = movement_profile("q3");
    assert q3.command_speed(0.5, 0.0, 0.0, False, 400.0, 320.0) == 160.0;
    assert q3.command_speed(1.0, 1.0, 0.0, False, 400.0, 320.0) == 320.0;
    held = q3.command_speed(1.0, 0.0, 1.0, False, 400.0, 320.0);
    assert abs(held - 320.0 / math.sqrt(2.0)) < 0.001;
    assert movement_profile("").command_speed(0.2, 0.0, 0.0, False, 0.0, 320.0) == 320.0;
}
