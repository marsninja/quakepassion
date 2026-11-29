impl holding_weapon(game: str, key: str, player: Player, state: CombatState) {
    equip_player(player, state, game);
    for rule in state.rules {
        if rule.key == key {
            player.inventory spawn AdjustInventory(kind="weapon_" + key, amount=1);
            if rule.ammo {
                player.inventory spawn AdjustInventory(kind=rule.ammo, amount=50, capacity=200);
            }
            assert select_weapon(player, state, rule.slot);
            state.cooldown = 0.0;
            state.lowering = 0.0;
            state.raising = 0.0;
        }
    }
}

impl missile_start(game: str, key: str, shots: int = 1) -> Vec3 {
    world = World();
    player = Player(pos=Vec3(x=10.0, y=20.0, z=30.0));
    state = CombatState();
    holding_weapon(game, key, player, state);
    for i in range(shots) {
        for old in [world ->:HasProjectile:->][?:Projectile] {
            world del --> old;
        }
        state.cooldown = 0.0;
        assert fire_weapon(world, player, CollisionMap(), state);
    }
    missile = [world ->:HasProjectile:->][?:Projectile][0];
    offset = missile.pos.sub(player.pos);
    return Vec3(x=offset.x, y=offset.dot(right_from(0.0)), z=offset.z);
}

impl near(a: Vec3, b: Vec3) -> bool {
    return a.sub(b).length() < 0.0001;
}
