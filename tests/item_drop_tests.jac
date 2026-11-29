def armor(x: float) -> Pickup;

def tick(world: World, player: Player, seconds: float);

test "a team shows one member and respawns a random one (RespawnItem)" {
    world = World();
    team = ItemTeam(name="armor", seed=7);
    members = [armor(0.0), armor(1000.0), armor(2000.0)];
    for i in range(3) {
        item = members[i];
        if i > 0 {
            item.benched = True;
            item.active = False;
        }
        team +>:TeamMember:+> item;
        item +>:InTeam:+> team;
        world +>:HasPickup:+> item;
    }
    player = Player(health=100, pos=Vec3(z=10.0));
    tick(world, player, 0.1);
    assert not members[0].active and player.armor == 100;
    player.pos = Vec3(z=-100000.0);
    tick(world, player, 10.0);
    assert not any([item.active for item in members]);
    seen: list[int] = [];
    for attempt in range(12) {
        tick(world, player, 26.0);
        shown = [i for i in range(3) if members[i].active];
        assert len(shown) == 1;
        if shown[0] not in seen {
            seen.append(shown[0]);
        }
        player.pos = members[shown[0]].pos.add(Vec3(z=10.0));
        player.armor = 0;
        tick(world, player, 0.1);
        assert not members[shown[0]].active;
        player.pos = Vec3(z=-100000.0);
    }
    assert len(seen) >= 2;
}

test "a Q2 item team starts with one member chosen at random and keeps to it" {
    shown: list[int] = [];
    for seed in range(1, 40) {
        world = World();
        team = ItemTeam(name="lala", seed=seed);
        members = [armor(0.0), armor(1000.0)];
        for item in members {
            item.respawn = 0.0;
            team +>:TeamMember:+> item;
            item +>:InTeam:+> team;
            world +>:HasPickup:+> item;
        }
        chosen = start_item_team(team);
        assert chosen is not None;
        present = [i for i in range(2) if members[i].active];
        assert len(present) == 1 and members[present[0]] is chosen;
        absent = members[1 - present[0]];
        assert absent.benched and not absent.visual.visible and not chosen.benched;
        if present[0] not in shown {
            shown.append(present[0]);
        }
        player = Player(health=100, pos=absent.pos.add(Vec3(z=10.0)));
        tick(world, player, 30.0);
        assert player.armor == 0 and not absent.active;
        player.pos = chosen.pos.add(Vec3(z=10.0));
        tick(world, player, 0.1);
        assert player.armor == 100 and not chosen.active;
        tick(world, player, 30.0);
        assert not any([item.active for item in members]);
    }
    assert len(shown) == 2;
    alone = ItemTeam(name="adren", seed=3);
    only = armor(0.0);
    alone +>:TeamMember:+> only;
    assert start_item_team(alone) is only and only.active and not only.benched;
}

test "an untouchable item is shown and stays where it is" {
    world = World();
    cube = armor(0.0);
    cube.untouchable = True;
    cube.active = False;
    cube.waiting_for_use = True;
    cube.activate_on_use = True;
    world +>:HasPickup:+> cube;
    player = Player(health=100, pos=Vec3(z=10.0));
    tick(world, player, 0.5);
    assert not cube.active and player.armor == 0;
    cube.activation.pending = 1;
    tick(world, player, 0.5);
    assert cube.active and cube.visual.visible and player.armor == 0;
}

test "the random key spreads respawn waits, never below a second" {
    item = armor(0.0);
    item.jitter = 15.0;
    item.respawn = 10.0;
    waits = [respawn_wait(item) for i in range(40)];
    assert min(waits) >= 1.0 and max(waits) <= 25.0 and max(waits) - min(waits) > 10.0;
    item.jitter = 0.0;
    assert respawn_wait(item) == 10.0;
}

def drop_table(world: World);

def floor_map -> CollisionMap;

test "a dying player drops its weapon and powerups, which vanish after 30 s" {
    world = World();
    area = Area(name="0", bounds=AABB(mins=Vec3(), maxs=Vec3()));
    world ++> area;
    drop_table(world);
    collision = floor_map();
    victim = Player(health=0, pos=Vec3(z=50.0));
    move_to_area(victim, area);
    victim.inventory spawn AdjustInventory(kind="weapon_railgun", amount=1, capacity=1);
    victim.inventory spawn AdjustInventory(kind="slugs", amount=3, capacity=200);
    victim +>:Empowered:+> Powerup(kind="quad", remaining=12.6);
    index = ArenaContactIndex();
    index.prepare(world);
    assert not index.pickups;
    items = toss_items(world, victim, "railgun", collision, 26.0);
    assert len(items) == 2 and all([item.dropped and item.active for item in items]);
    assert all([in_flight(item) and abs(item.pos.z - 24.0) < 0.001 for item in items]);
    peak = 0.0;
    for step in range(200) {
        world spawn TossTick(collision=collision, dt=0.01);
        peak = max(peak, items[0].pos.z);
    }
    assert peak > 40.0;
    for item in items {
        assert not in_flight(item) and abs(item.pos.z - 16.0) < 0.5;
        assert item.pos.sub(Vec3()).length() > 60.0 and item.pos.sub(Vec3()).length() < 130.0;
    }
    assert abs(items[0].pos.y) < 0.001 and items[0].pos.x > 60.0;
    assert abs(items[1].pos.x - items[1].pos.y) < 0.5;
    index.prepare(world);
    assert len(index.pickups) == 2;
    taker = Player(health=100, pos=items[1].pos.add(Vec3(y=26.0, z=10.0)));
    tick(world, taker, 0.1);
    assert powerup_left(taker, "quad") == 12.0;
    assert len([world ->:HasPickup:->][?:Pickup]) == 1;
    taker.pos = Vec3(z=-100000.0);
    tick(world, taker, 30.0);
    assert not [world ->:HasPickup:->][?:Pickup];
    wall = floor_map();
    wall.add_box(
        Vec3(x=40.0, y=-100.0, z=0.0), Vec3(x=48.0, y=100.0, z=200.0), Vec3(), Vec3(), Vec3()
    );
    wall.reindex();
    victim.inventory spawn AdjustInventory(kind="slugs", amount=3, capacity=200);
    thrown = toss_items(world, victim, "railgun", wall, 26.0);
    for step in range(200) {
        world spawn TossTick(collision=wall, dt=0.01);
    }
    assert thrown[0].pos.x < 40.0 and thrown[0].pos.x > 30.0 and abs(thrown[0].pos.z - 16.0) < 0.5;
    victim.inventory spawn AdjustInventory(kind="slugs", amount=-3, capacity=200);
    assert not toss_items(world, victim, "machinegun", collision, 26.0);
    victim.inventory spawn AdjustInventory(kind="slugs", amount=-3, capacity=200);
    assert not toss_items(world, victim, "railgun", collision, 26.0);
}

test "powerups dress bodies and weapons in their shaders" {
    assert powerup_shaders([], 0.0) == [""];
    assert powerup_shaders(["quad"], 0.0) == ["", "powerups/quad"];
    assert powerup_shaders(["quad", "battlesuit"], 0.0, True) == [
        "",
        "powerups/quadWeapon",
        "powerups/battleWeapon",
    ];
    assert powerup_shaders(["invisibility", "quad"], 0.0) == ["powerups/invisibility"];
    assert powerup_shaders(["regen"], 0.15) == ["", "powerups/regen"];
    assert powerup_shaders(["regen"], 0.25) == [""];
}

test "dropped items are kept in saves: where they lie, the time they have left and a throw in the "
    "air" {
    world = World();
    area = Area(name="0", bounds=AABB(mins=Vec3(), maxs=Vec3()));
    world ++> area;
    drop_table(world);
    collision = floor_map();
    victim = Player(health=0, pos=Vec3(z=50.0));
    move_to_area(victim, area);
    victim.inventory spawn AdjustInventory(kind="weapon_railgun", amount=1, capacity=1);
    victim.inventory spawn AdjustInventory(kind="slugs", amount=3, capacity=200);
    victim +>:Empowered:+> Powerup(kind="quad", remaining=12.6);
    items = toss_items(world, victim, "railgun", collision, 26.0);
    for step in range(300) {
        world spawn TossTick(collision=collision, dt=0.01);
    }
    items[0].lifetime = 21.5;
    flying = restore_drop(
        world, "quad", Vec3(x=5.0, z=80.0), 0.5, area, 29.0, 7.0, Vec3(x=10.0, z=-20.0)
    );
    assert flying is not None and in_flight(flying);
    remove_pickup(world, items[1]);
    level = Level();
    level.name = "test";
    player = Player(health=100);
    data = snapshot(world, level, player, CombatState());
    assert len([line for line in data.splitlines() if line.startswith("DROP ")]) == 2;
    fresh = World();
    drop_table(fresh);
    stray = restore_drop(fresh, "quad", Vec3(), 0.0, None, 30.0, 30.0);
    assert stray is not None;
    restore(fresh, level, player, CombatState(), data);
    kept = dropped_items(fresh);
    assert len(kept) == 2 and stray not in kept and not stray.active;
    rail = kept[0];
    assert rail.rule.kind == "weapon_railgun" and rail.active and not in_flight(rail);
    assert abs(rail.lifetime - 21.5) < 0.001 and rail.pos.sub(items[0].pos).length() < 0.001;
    quad = kept[1];
    carrier = flight_of(quad);
    assert quad.rule.powerup == "quad"
        and abs(quad.duration - 7.0) < 0.001
        and abs(quad.lifetime - 29.0) < 0.001;
    assert carrier is not None
        and abs(carrier.velocity.x - 10.0) < 0.001
        and abs(carrier.velocity.z + 20.0) < 0.001;
    assert abs(quad.yaw - 0.5) < 0.001 and abs(quad.pos.z - 80.0) < 0.001;
    assert fresh.item_serial > 0;
}

test "a thrown item rests on player clip in Q3 and falls through it in Q2" {
    for game in ["q3", "q2"] {
        world = World();
        area = Area(name="0", bounds=AABB(mins=Vec3(), maxs=Vec3()));
        world ++> area;
        drop_table(world);
        collision = CollisionMap();
        sides = [Vec3(x=1.0), Vec3(x=-1.0), Vec3(y=1.0), Vec3(y=-1.0), Vec3(z=1.0), Vec3(z=-1.0)];
        for span in [[0.0, 64.0], [100.0, -92.0]] {
            collision.add_brush(
                sides,
                [2000.0, 2000.0, 2000.0, 2000.0, span[0], span[1]],
                Vec3(x=-16.0, y=-16.0, z=-24.0),
                Vec3(x=16.0, y=16.0, z=32.0),
                Vec3(),
            );
        }
        collision.models = [0, 0];
        collision.hulls[1].point_blocking = False;
        collision.clips.add(1);
        collision.reindex();
        thrown = restore_drop(world, "quad", Vec3(z=200.0), 0.0, area, 29.0, 7.0, Vec3(x=10.0));
        assert thrown is not None and in_flight(thrown);
        for step in range(300) {
            world spawn TossTick(collision=collision, dt=0.01, game=game);
        }
        assert not in_flight(thrown);
        if game == "q3" {
            assert abs(thrown.pos.z - 116.0) < 0.5, str(thrown.pos.z);
        } else {
            assert thrown.pos.z < 20.0, str(thrown.pos.z);
        }
    }
}
