test "the player drops a crumb when the last goes out of sight, and Q2 monsters follow them" {
    world = World();
    player = Player(health=100, pos=Vec3(z=22.0));
    collision = CollisionMap();
    for step in range(12) {
        collision.add_box(
            Vec3(x=float(step) * 64.0 + 30.0, y=-500.0, z=-500.0),
            Vec3(x=float(step) * 64.0 + 34.0, y=500.0, z=500.0),
            Vec3(),
            Vec3(),
            Vec3(),
        );
    }
    collision.reindex();
    for step in range(12) {
        player.pos = Vec3(x=float(step) * 64.0, z=22.0);
        world spawn TrailTick(player=player, dt=0.6, collision=collision);
    }
    trail = trail_of(world);
    marks = [trail ->:Crumb:->][?:TrailMark];
    assert len(marks) == 8;
    assert min([mark.pos.x for mark in marks]) == 256.0;
    assert max([mark.pos.x for mark in marks]) == 704.0;
    for pause in range(20) {
        world spawn TrailTick(player=player, dt=0.1, collision=collision);
    }
    marks = [trail ->:Crumb:->][?:TrailMark];
    assert len(marks) == 8 and min([mark.pos.x for mark in marks]) == 256.0;
    first = next_crumb(world, 0.0);
    assert first is not None and first.pos.x == 256.0 and first.yaw == 0.0;
    quick = World();
    quick spawn TrailTick(player=player, dt=0.01, collision=collision);
    assert len([trail_of(quick) ->:Crumb:->][?:TrailMark]) == 1;
    player.pos = Vec3(x=768.0, z=22.0);
    for tick in range(8) {
        quick spawn TrailTick(player=player, dt=0.01, collision=collision);
    }
    assert len([trail_of(quick) ->:Crumb:->][?:TrailMark]) == 1;
    for tick in range(3) {
        quick spawn TrailTick(player=player, dt=0.01, collision=collision);
    }
    laid = [trail_of(quick) ->:Crumb:->][?:TrailMark];
    assert len(laid) == 2 and max([mark.pos.x for mark in laid]) == 768.0;
    player.pos = Vec3(x=768.0, y=400.0, z=22.0);
    for tick in range(30) {
        quick spawn TrailTick(player=player, dt=0.01, collision=collision);
    }
    assert len([trail_of(quick) ->:Crumb:->][?:TrailMark]) == 2;
    player.health = 0;
    player.pos = Vec3(x=896.0, z=22.0);
    for tick in range(30) {
        quick spawn TrailTick(player=player, dt=0.01, collision=collision);
    }
    assert len([trail_of(quick) ->:Crumb:->][?:TrailMark]) == 2;
    player.health = 100;
    player.pos = Vec3(x=704.0, z=22.0);
    guard = Opponent(
        game="q2",
        health=100,
        pos=Vec3(z=22.0),
        alert=8.0,
        sighted=True,
        last_seen=Vec3(z=22.0),
        attack_wait=10.0,
        trail_stamp=0.0,
    );
    world +>:HasOpponent:+> guard;
    state = CombatState();
    for tick in range(5) {
        world spawn CombatTick(player=player, collision=collision, state=state, dt=0.01);
    }
    assert guard.lost_sight and guard.pursue_next and guard.last_seen.x == 0.0;
    for tick in range(10) {
        world spawn CombatTick(player=player, collision=collision, state=state, dt=0.01);
    }
    assert guard.last_seen.x == 256.0 and guard.trail_stamp == first.stamp;
    assert guard.ideal_yaw == 0.0;
    newest = next_crumb(world, 1000.0);
    assert newest is not None and newest.pos.x == 256.0;
}
