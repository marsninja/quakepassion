impl hold_weapon(bot: Opponent, key: str) {
    bot.shown_weapon = key;
    rig = bot.visual;
    if not isinstance(rig, PlayerRig) {
        return;
    }
    links = [edge bot ->:Arms:->];
    kits = [bot ->:Arms:->][?:WeaponKit];
    for i in range(min(len(links), len(kits))) {
        if links[i].key == key {
            hold_kit(rig, kits[i]);
            return;
        }
    }
}

impl bot_random(bot: Opponent) -> float {
    bot.shot_random = (bot.shot_random * 48271) % 2147483647;
    return float(bot.shot_random) / 2147483647.0;
}

impl bot_crandom(bot: Opponent) -> float {
    return bot_random(bot) * 2.0 - 1.0;
}

impl armed_with(bot: Opponent, rule: WeaponRule) -> bool {
    if quantity(bot.inventory, "weapon_" + rule.key) <= 0 {
        return False;
    }
    return not rule.ammo or quantity(bot.inventory, rule.ammo) >= rule.cost;
}

impl choose_weapon(bot: Opponent, mind: BotCharacter, inventory: list[int]) -> int {
    if bot.weapon_change < WEAPON_SWITCH_TIME {
        return bot.weapon_slot;
    }
    best = best_fight_weapon(mind.weapon_weights, mind.weapon_numbers, inventory);
    return best if best > 0 else bot.weapon_slot;
}

impl rule_named(rules: list[WeaponRule], key: str) -> WeaponRule | None {
    for rule in rules {
        if rule.key == key {
            return rule;
        }
    }
    return None;
}

impl rule_for(rules: list[WeaponRule], slot: int) -> WeaponRule | None {
    for rule in rules {
        if rule.slot == slot {
            return rule;
        }
    }
    return None;
}

impl foe_height(foe: Player, collision: CollisionMap) -> float {
    return foe.eye_height if isinstance(foe, Opponent) else collision.eye_height;
}

impl turn_between(a: float, b: float) -> float {
    return math.atan2(math.sin(b - a), math.cos(b - a));
}

impl aim_point(
    bot: Opponent, mind: BotCharacter, rule: WeaponRule, foe: Player, collision: CollisionMap
) -> Vec3 {
    accuracy = mind.accuracy_for(rule.key);
    skill = mind.skill_for(rule.key);
    accuracy = max(0.0001, accuracy);
    origin = foe.pos.sub(Vec3(z=foe_height(foe, collision)));
    if mind.aim_skill < 0.9
        and origin.sub(bot.enemy_origin).length() > 48.0
        and bot.enemy_velocity.dot(foe.velocity) < 0.0
    {
        accuracy *= 0.7;
    }
    target = origin.add(Vec3(z=8.0));
    distance = target.sub(bot.pos).length();
    if rule.speed > 0.0 and skill > 0.5 {
        target = origin.add(foe.velocity.scale(distance / rule.speed)).add(Vec3(z=8.0));
    }
    if rule.splash > 0 and rule.speed > 0.0 and skill > 0.6 and foe.grounded {
        floor = collision.trace_point(target, target.sub(Vec3(z=64.0)));
        if not floor.start_solid and floor.fraction < 1.0 {
            ground = target.lerp(target.sub(Vec3(z=64.0)), floor.fraction);
            sight = collision.trace_point(bot.pos, ground.add(Vec3(z=4.0)));
            if sight.fraction == 1.0 {
                target = ground.add(Vec3(z=4.0));
            }
        }
    }
    miss = 1.0 - accuracy;
    target = target.add(
        Vec3(
            x=20.0 * bot_crandom(bot) * miss,
            y=20.0 * bot_crandom(bot) * miss,
            z=10.0 * bot_crandom(bot) * miss,
        ),
    );
    toward = target.sub(bot.pos);
    reach = toward.length();
    if rule.speed <= 0.0 and rule.key != "gauntlet" {
        accuracy *= 0.6 + min(reach, 150.0) / 150.0 * 0.4;
    }
    view = toward.normalized();
    if accuracy < 0.8 and reach > 0.001 {
        view = Vec3(
            x=view.x + 0.3 * bot_crandom(bot) * (1.0 - accuracy),
            y=view.y + 0.3 * bot_crandom(bot) * (1.0 - accuracy),
            z=view.z + 0.3 * bot_crandom(bot) * (1.0 - accuracy),
        );
    }
    bot.bot_state.view_target = bot.pos.add(view.normalized().scale(max(reach, 1.0)));
    return target;
}

impl view_delta(a: float, b: float) -> float {
    value = (a - b) % 360.0;
    return value - 360.0 if value >= 180.0 else value;
}

impl look_at(bot: Opponent, target: Vec3) {
    toward = target.sub(bot.pos);
    flat = math.sqrt(toward.x * toward.x + toward.y * toward.y);
    if flat < 0.001 and abs(toward.z) < 0.001 {
        return;
    }
    bot.bot_state.ideal_yaw = math.degrees(math.atan2(toward.y, toward.x)) % 360.0;
    bot.bot_state.ideal_pitch = -math.degrees(math.atan2(toward.z, flat));
}

impl change_view(state: BotState, mind: BotCharacter, enemy: bool, seconds: float) {
    factor = max(0.01, min(1.0, mind.view_factor)) if enemy else 0.05;
    maxchange = max(1.0, min(1800.0, mind.view_maxchange)) if enemy else 360.0;
    maxchange = max(maxchange, 240.0) * seconds;
    for axis in [0, 1] {
        current = state.yaw if axis == 0 else state.pitch;
        ideal = state.ideal_yaw if axis == 0 else state.ideal_pitch;
        speed = state.yaw_speed if axis == 0 else state.pitch_speed;
        desired = view_delta(current % 360.0, ideal % 360.0) * factor;
        speed += speed - desired;
        if speed > 180.0 {
            speed = maxchange;
        }
        if speed < -180.0 {
            speed = -maxchange;
        }
        current = (current + max(-maxchange, min(maxchange, speed))) % 360.0;
        speed *= 0.45 * (1.0 - factor);
        if axis == 0 {
            state.yaw = current;
            state.yaw_speed = speed;
        } else {
            state.pitch = current - 360.0 if current > 180.0 else current;
            state.pitch_speed = speed;
        }
    }
}

impl steer_view(bot: Opponent, mind: BotCharacter, enemy: bool, dt: float) {
    state = bot.bot_state;
    yaw = math.degrees(bot.yaw) % 360.0;
    pitch = -math.degrees(bot.pitch);
    shown = state.from_yaw
        + view_delta(state.yaw, state.from_yaw) * min(1.0, state.view_wait / BOT_VIEW_FRAME);
    if not state.view_ready or abs(view_delta(yaw, shown)) > 1.0 {
        state.view_ready = True;
        state.yaw = yaw;
        state.pitch = pitch;
        state.from_yaw = yaw;
        state.from_pitch = pitch;
        state.yaw_speed = 0.0;
        state.pitch_speed = 0.0;
        state.view_wait = 0.0;
    }
    state.view_wait += dt;
    while state.view_wait >= BOT_VIEW_FRAME {
        state.view_wait -= BOT_VIEW_FRAME;
        state.from_yaw = state.yaw;
        state.from_pitch = state.pitch;
        change_view(state, mind, enemy, BOT_VIEW_FRAME);
    }
    blend = state.view_wait / BOT_VIEW_FRAME;
    bot.yaw = math.radians(
        (state.from_yaw + view_delta(state.yaw, state.from_yaw) * blend) % 360.0
    );
    drawn = state.from_pitch + (state.pitch - state.from_pitch) * blend;
    bot.pitch = -math.radians(max(-PITCH_CLAMP, min(PITCH_CLAMP, drawn)));
}

impl look_ahead(bot: Opponent) {
    here_point = bot.pos.sub(Vec3(z=bot.eye_height));
    remaining = 300.0;
    for waypoint in bot.route {
        leg = waypoint.sub(here_point);
        span = leg.length();
        if span >= remaining {
            look_at(bot, here_point.add(leg.scale(remaining / span)).add(Vec3(z=bot.eye_height)));
            return;
        }
        remaining -= span;
        here_point = waypoint;
    }
    if bot.route {
        look_at(bot, here_point.add(Vec3(z=bot.eye_height)));
    } elif bot.steering.length() > 0.001 {
        look_at(bot, bot.pos.add(Vec3(x=bot.steering.x, y=bot.steering.y).scale(300.0)));
    }
}

impl spread_direction(bot: Opponent, forward: Vec3, rule: WeaponRule) -> Vec3 {
    if rule.spread <= 0.0 {
        return forward;
    }
    side = right_from(math.atan2(forward.y, forward.x));
    up = side.cross(forward).normalized();
    angle = bot_random(bot) * math.pi * 2.0;
    radius = bot_crandom(bot);
    return forward.add(side.scale(math.cos(angle) * radius * rule.spread)).add(
        up.scale(math.sin(angle) * radius * rule.vertical_spread)
    ).normalized();
}

impl bot_fire(
    world: World,
    bot: Opponent,
    rule: WeaponRule,
    human: Player,
    collision: CollisionMap,
    state: CombatState,
) {
    forward = forward_from(bot.yaw, bot.pitch);
    if rule.ammo {
        bot.inventory spawn AdjustInventory(kind=rule.ammo, amount=-rule.cost);
    }
    bot.weapon_wait = rule.interval * fire_interval_scale(bot);
    bot.attack_flash = min(0.25, max(0.1, rule.interval));
    if isinstance(bot.visual, PlayerRig) {
        bot.visual.shots += 1;
    }
    if rule.slot - 1 < len(Q3_FIRE_SOUNDS) {
        request_sound(bot, Q3_FIRE_SOUNDS[rule.slot - 1]);
    }
    scale = damage_scale(bot, "q3") * float(min(100, bot.max_health)) / 100.0;
    start = bot.pos;
    if rule.speed > 0.0 {
        heading = forward;
        if rule.gravity {
            heading = forward.add(Vec3(z=0.2)).normalized();
        }
        world +>:HasProjectile:+> Projectile(
            pos=start.add(heading.scale(16.0)),
            velocity=heading.scale(rule.speed),
            damage=int(float(rule.damage) * scale),
            splash=int(float(rule.splash) * scale),
            radius=rule.radius,
            gravity=rule.gravity,
            remaining=rule.fuse if rule.gravity else 10.0,
            effect=rule.effect,
            hostile=True,
            owner=bot,
        );
        return;
    }
    reach = min(rule.reach, 8192.0);
    if rule.key == "gauntlet" {
        reach = 64.0;
    }
    struck: list[Player] = [];
    totals: list[int] = [];
    bodies: list[Corpse] = [];
    wounds: list[int] = [];
    for pellet in range(max(1, rule.pellets)) {
        shot = spread_direction(bot, forward, rule);
        finish = start.add(shot.scale(reach));
        wall = collision.trace_point(start, finish);
        hit = line_of_fire(world, bot, human, start, finish, collision, wall.fraction);
        endpoint = start.lerp(finish, hit.fraction);
        if rule.piercing {
            rail_trail(world, start, endpoint);
        } elif rule.key == "lightning" {
            beam_trail(world, start, endpoint, "lightning");
        }
        if hit.actor is not None {
            if hit.actor is not human {
                impact_spray(world, endpoint, shot.scale(-1.0), True, rule.key);
            }
            found = False;
            for slot in range(len(struck)) {
                if struck[slot] is hit.actor {
                    totals[slot] += rule.damage;
                    found = True;
                }
            }
            if not found {
                struck.append(hit.actor);
                totals.append(rule.damage);
            }
        } elif hit.corpse is not None {
            body = hit.corpse;
            impact_spray(world, endpoint, shot.scale(-1.0), True, rule.key);
            if body not in bodies {
                bodies.append(body);
                wounds.append(0);
            }
            wounds[bodies.index(body)] += int(float(rule.damage) * scale);
        } elif wall.fraction < 1.0 and not wall.start_solid and rule.key != "gauntlet" {
            if wall.model > 0 {
                state.impacts.append(
                    WeaponImpact(
                        model=wall.model, amount=int(float(rule.damage) * scale), origin=endpoint
                    ),
                );
            }
            surface = collision.surface_class(wall);
            if surface < 2 {
                impact_spray(world, endpoint, wall.normal);
            }
            wall_impact(world, "q3", rule.key, endpoint, wall.normal, surface, wall.model);
        }
    }
    for slot in range(len(bodies)) {
        damage_corpse(world, bodies[slot], wounds[slot]);
    }
    for slot in range(len(struck)) {
        strike(
            struck[slot],
            int(float(totals[slot]) * scale),
            bot,
            source=start,
            means=rule.key,
            tally=state,
        );
    }
}

impl ready_to_fire(
    bot: Opponent, mind: BotCharacter, rule: WeaponRule, foe: Player, collision: CollisionMap
) -> bool {
    if bot.weapon_wait > 0.0
        or bot.enemy_sight < mind.reaction
        or bot.weapon_change < WEAPON_SWITCH_TIME
        or bot.throttle_wait > 0.0
    {
        return False;
    }
    if bot.throttle_shoot <= 0.0 {
        if bot_random(bot) > mind.fire_throttle {
            bot.throttle_wait = mind.fire_throttle;
            return False;
        }
        bot.throttle_shoot = 1.0 - mind.fire_throttle;
    }
    toward = bot.aim_target.sub(bot.pos);
    distance = toward.length();
    if rule.key == "gauntlet" and distance > 60.0 {
        return False;
    }
    fov = math.radians(120.0 if distance < 100.0 else 50.0) * 0.5;
    wanted_yaw = math.atan2(toward.y, toward.x);
    wanted_pitch = math.atan2(toward.z, math.sqrt(toward.x * toward.x + toward.y * toward.y));
    if abs(turn_between(bot.yaw, wanted_yaw)) > fov
        or abs(turn_between(bot.pitch, wanted_pitch)) > fov
    {
        return False;
    }
    sight = collision.trace_point(bot.pos, bot.aim_target);
    if sight.start_solid or sight.fraction < 1.0 {
        return False;
    }
    if rule.splash > 0 and rule.radius > 0.0 {
        forward = forward_from(bot.yaw, bot.pitch);
        start = bot.pos.sub(forward.scale(12.0));
        shot = collision.trace_point(start, start.add(forward.scale(1000.0)));
        reach = shot.fraction * 1000.0;
        enemy_reach = foe.pos.sub(start).length();
        if reach < enemy_reach - 32.0
            and reach < rule.radius
            and float(rule.splash) - 0.5 * reach * 0.5 > 0.0
        {
            return False;
        }
    }
    return True;
}

impl walk_in_direction(
    bot: Opponent,
    direction: Vec3,
    collision: CollisionMap,
    liquids: LiquidProbe | None = None,
    jump: bool = False,
) -> int {
    if bot.water_depth >= 2 {
        return 1;
    }
    origin = bot.pos.sub(Vec3(z=bot.eye_height));
    ahead = direction.normalized().scale(40.0);
    wall = collision.trace_point(origin.add(Vec3(z=8.0)), origin.add(ahead).add(Vec3(z=8.0)));
    if wall.start_solid or wall.fraction < 1.0 {
        return 0;
    }
    level = Vec3(x=direction.x, y=direction.y).normalized();
    leap = jump or gap_distance(collision, origin, level, liquids) > 0.0;
    if not leap {
        probe = origin.add(ahead);
        floor = collision.trace_point(probe, probe.sub(Vec3(z=64.0)));
        return 1 if floor.fraction < 1.0 else 0;
    }
    landing = predict_jump(collision, origin, bot.velocity, level, liquids);
    if landing.frames >= 30 or landing.hurt or landing.liquid >= 2 {
        return 0;
    }
    if landing.ground {
        flight = landing.velocity.normalized();
        if gap_distance(collision, landing.point, flight, liquids) > 0.0
            or gap_distance(collision, landing.point, level, liquids) > 0.0
        {
            return 0;
        }
    }
    away = landing.point.sub(origin);
    if math.sqrt(away.x * away.x + away.y * away.y) < 20.0 {
        return 0;
    }
    return 2;
}

impl can_step(
    bot: Opponent, direction: Vec3, collision: CollisionMap, liquids: LiquidProbe | None = None
) -> bool {
    return walk_in_direction(bot, direction, collision, liquids) == 1;
}

impl attack_move(
    bot: Opponent,
    mind: BotCharacter,
    foe: Player,
    collision: CollisionMap,
    liquids: LiquidProbe | None = None,
) {
    memory = bot.bot_state;
    now = memory.clock;
    bot.steering = Vec3();
    gap = foe.pos.sub(bot.pos);
    horizontal = math.sqrt(gap.x * gap.x + gap.y * gap.y);
    if mind.attack_skill < 0.2 {
        bot.crouched = False;
        return;
    }
    distance = gap.length();
    if horizontal < 0.001 {
        return;
    }
    forward = Vec3(x=gap.x / horizontal, y=gap.y / horizontal);
    if bot.water_depth >= 2 {
        forward = gap.normalized();
    }
    backward = forward.scale(-1.0);
    jump = False;
    if memory.crouch_time < now - 1.0 {
        if bot_random(bot) < mind.jumper {
            jump = True;
        } elif bot_random(bot) < mind.croucher {
            memory.crouch_time = now + mind.croucher * 5.0;
        }
    }
    bot.crouched = memory.crouch_time > now;
    if bot.crouched {
        jump = False;
    }
    if jump {
        if memory.jump_time > now {
            jump = False;
        } else {
            memory.jump_time = now + 1.0;
        }
    }
    ideal = 0.0 if bot.weapon_slot == 1 else IDEAL_ATTACKDIST;
    span = 0.0 if bot.weapon_slot == 1 else ATTACK_RANGE;
    airborne = not bot.grounded and bot.water_depth < 2;
    moved = 0;
    if mind.attack_skill <= 0.4 {
        if airborne {
            moved = 0;
        } elif distance > ideal + span {
            moved = walk_in_direction(bot, forward, collision, liquids, jump);
            if moved != 0 {
                bot.steering = forward;
            }
        } elif distance < ideal - span {
            moved = walk_in_direction(bot, backward, collision, liquids, jump);
            if moved != 0 {
                bot.steering = backward;
            }
        }
    } else {
        memory.strafe_time += 0.1;
        change = 0.4 + (1.0 - mind.attack_skill) * 0.2;
        if mind.attack_skill > 0.7 {
            change += bot_crandom(bot) * 0.2;
        }
        if memory.strafe_time > change and bot_random(bot) > 0.935 {
            memory.strafe_right = not memory.strafe_right;
            memory.strafe_time = 0.0;
        }
        for attempt in range(2) {
            side = Vec3(x=forward.y, y=-forward.x);
            if memory.strafe_right {
                side = side.scale(-1.0);
            }
            if bot_random(bot) > 0.9 {
                side = side.add(backward);
            } elif distance > ideal + span {
                side = side.add(forward);
            } elif distance < ideal - span {
                side = side.add(backward);
            }
            if airborne {
                break;
            }
            moved = walk_in_direction(bot, side, collision, liquids, jump);
            if moved != 0 {
                bot.steering = side.normalized();
                break;
            }
            memory.strafe_right = not memory.strafe_right;
            memory.strafe_time = 0.0;
        }
    }
    if moved == 2 and bot.grounded {
        bot.velocity.z = 270.0;
        bot.grounded = False;
    }
}

impl act_bot(
    world: World,
    bot: Opponent,
    mind: BotCharacter,
    human: Player,
    collision: CollisionMap,
    state: CombatState,
    rules: list[WeaponRule],
    dt: float,
) {
    memory = bot.bot_state;
    held = rule_for(rules, bot.weapon_slot);
    if held is not None and held.key != bot.shown_weapon and bot.weapon_change >= 0.2 {
        hold_weapon(bot, held.key);
    }
    bot.weapon_wait = max(0.0, bot.weapon_wait - dt);
    bot.weapon_change += dt;
    bot.throttle_wait = max(0.0, bot.throttle_wait - dt);
    bot.throttle_shoot = max(0.0, bot.throttle_shoot - dt);
    bot.enemy_sample -= dt;
    bot.jump_wait = max(0.0, bot.jump_wait - dt);
    foe = memory.enemy;
    if foe is not None {
        bot.enemy_sight += dt;
    }
    visible = foe is not None and foe.health > 0 and memory.sight;
    travel = memory.travel;
    task = memory.obstacles.top();
    if memory.view_mode == "enemy" and visible {
        look_at(bot, memory.view_target);
    } elif memory.view_mode == "activate"
        and task is not None
        and not (travel.view_set and travel.weapon)
    {
        look_at(bot, task.target);
    } elif memory.view_mode == "chase" {
        look_at(bot, memory.last_enemy_origin.add(Vec3(z=bot.eye_height)));
    } elif memory.view_mode == "roam" {
        spot = memory.roam_target;
        if spot is not None {
            look_at(bot, spot.add(Vec3(z=bot.eye_height)));
        }
    } elif travel.view_set {
        memory.ideal_yaw = travel.yaw;
        memory.ideal_pitch = travel.pitch;
    } elif memory.view_mode != "enemy" {
        look_ahead(bot);
    }
    steer_view(bot, mind, foe is not None, dt);
    rule = rule_for(rules, bot.weapon_slot);
    if rule is None or not armed_with(bot, rule) {
        return;
    }
    if travel.attack and rule.key == travel.weapon {
        if bot.weapon_wait <= 0.0 and bot.weapon_change >= WEAPON_SWITCH_TIME {
            bot_fire(world, bot, rule, human, collision, state);
        }
        return;
    }
    aim = memory.shoot_target;
    if memory.ainode == "seek_activate" and aim is not None and task is not None {
        toward = aim.sub(bot.pos);
        wanted_yaw = math.atan2(toward.y, toward.x);
        wanted_pitch = math.atan2(toward.z, math.sqrt(toward.x * toward.x + toward.y * toward.y));
        if rule.slot == task.weapon
            and bot.weapon_wait <= 0.0
            and bot.weapon_change >= WEAPON_SWITCH_TIME
            and abs(turn_between(bot.yaw, wanted_yaw)) <= math.radians(10.0)
            and abs(turn_between(bot.pitch, wanted_pitch)) <= math.radians(10.0)
        {
            bot_fire(world, bot, rule, human, collision, state);
        }
        return;
    }
    if memory.ainode in ["battle_fight", "battle_retreat", "battle_nbg"]
        and visible
        and foe is not None
        and ready_to_fire(bot, mind, rule, foe, collision)
    {
        bot_fire(world, bot, rule, human, collision, state);
    }
}
