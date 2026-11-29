def gap_room -> CollisionMap;

def supertank -> Opponent;

test "a boss's own box stands on the floor and cannot pass a narrow gap" {
    room = gap_room();
    boss = supertank();
    body = monster_collision(room, boss);
    feet = Vec3(y=-200.0, z=0.0);
    assert not body.trace(feet, feet).start_solid;
    assert body.trace(feet.add(Vec3(z=1.0)), feet.sub(Vec3(z=1.0))).fraction < 1.0;
    assert room.trace(feet, feet).start_solid;
    assert room.trace(Vec3(y=-200.0, z=24.0), Vec3(y=200.0, z=24.0)).fraction == 1.0;
    through = body.trace(feet.add(Vec3(z=1.0)), Vec3(y=200.0, z=1.0));
    assert through.fraction < 0.5 and through.normal.y < -0.9;
    boss.own_hull = False;
    assert monster_collision(room, boss).body is None;
    assert monster_body_key(boss) != monster_body_key(supertank());
}

test "a boss walking into a gap stops at its own edge" {
    room = gap_room();
    boss = supertank();
    boss.eye_height = 22.0;
    boss.pos = Vec3(y=-200.0, z=22.0);
    boss.grounded = True;
    space = StepSpace(
        collision=monster_collision(room, boss),
        game="q2",
        mins=Vec3(x=-64.0, y=-64.0, z=0.0),
        maxs=Vec3(x=64.0, y=64.0, z=112.0),
    );
    taken = 0;
    for i in range(40) {
        step = boss spawn WalkMove(space=space, yaw=90.0, dist=12.0);
        if step.moved {
            taken += 1;
        }
    }
    assert taken == 10 and boss.grounded and abs(boss.pos.z - 22.0) < 0.05;
    assert abs(boss.pos.y + 80.0) < 0.000001;
}

test "Q1 maps give monsters wider than 32 units hull 2" {
    player_cell = HullCell(normal=Vec3(z=1.0), distance=24.0);
    player_cell +>:HullFront:+> HullCell(contents=-1);
    player_cell +>:HullBack:+> HullCell(contents=-2);
    large_cell = HullCell(normal=Vec3(z=1.0), distance=24.0);
    large_cell +>:HullFront:+> HullCell(contents=-1);
    large_cell +>:HullBack:+> HullCell(contents=-2);
    collision = CollisionMap(
        hulls=[player_cell], large_hulls=[large_cell], offsets=[Vec3()], models=[0]
    );
    ogre = Opponent(own_hull=True, rule=OpponentRule(width=32.0, hull_bottom=-24.0, hull_top=64.0));
    knight = Opponent(
        own_hull=True, rule=OpponentRule(width=16.0, hull_bottom=-24.0, hull_top=40.0)
    );
    wide = monster_collision(collision, ogre);
    narrow = monster_collision(collision, knight);
    assert wide.hulls[0] is large_cell and wide.body is not None and not wide.body.planes;
    assert narrow.hulls[0] is player_cell and narrow.body is None;
}
