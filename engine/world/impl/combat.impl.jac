impl rest_disturbed(enemy: Opponent, collision: CollisionMap) -> bool {
    serial = enemy.rest_serial;
    if serial < 0
        or enemy.pos.x != enemy.rest_pos.x
        or enemy.pos.y != enemy.rest_pos.y
        or enemy.pos.z != enemy.rest_pos.z
    {
        return True;
    }
    revision = collision.revision;
    if revision.serial == serial {
        return False;
    }
    origin = enemy.pos.sub(Vec3(z=enemy.eye_height));
    for (index, changed) in revision.changes.items() {
        if changed > serial and collision.reaches(index, origin, 64.0) {
            return True;
        }
    }
    enemy.rest_serial = revision.serial;
    return False;
}

impl solid_actor(actor: Opponent) -> bool {
    return (actor.health > 0 or dying_solid(actor))
        and not lying_down(actor)
        and not actor.dormant
        and not actor.rule.decoration
        and not actor.rule.script
        and actor.visual.visible;
}

impl actor_overlap(body: Vec3, top_drop: float, actor: Opponent) -> Vec3 | None {
    if not solid_actor(actor) {
        return None;
    }
    return box_overlap(
        body,
        top_drop,
        actor.pos.sub(Vec3(z=actor.eye_height)),
        actor.rule.width,
        actor.rule.hull_bottom,
        actor.rule.hull_top,
    );
}

impl box_overlap(
    body: Vec3, top_drop: float, origin: Vec3, width: float, bottom: float, top: float
) -> Vec3 | None {
    if body.z - 24.0 >= origin.z + top or body.z + 32.0 - top_drop <= origin.z + bottom {
        return None;
    }
    reach = 16.0 + width;
    apart = body.sub(origin);
    if abs(apart.x) >= reach or abs(apart.y) >= reach {
        return None;
    }
    depth_x = reach - abs(apart.x);
    depth_y = reach - abs(apart.y);
    if depth_x < depth_y {
        return Vec3(x=depth_x if apart.x >= 0.0 else -depth_x);
    }
    return Vec3(y=depth_y if apart.y >= 0.0 else -depth_y);
}

impl ClearActors.begin with World entry {
    if self.player.health > 0 {
        visit [here ->:HasOpponent:->];
    }
}

impl ClearActors.shove with Opponent entry {
    body = self.player.pos.sub(Vec3(z=self.collision.eye_height));
    push = actor_overlap(body, self.collision.top_drop, here);
    if push is None {
        return;
    }
    moved = self.collision.trace(body, body.add(push));
    if moved.start_solid or moved.fraction < 1.0 {
        return;
    }
    self.player.pos = self.player.pos.add(push);
    if push.x != 0.0 and self.player.velocity.x * push.x < 0.0 {
        self.player.velocity.x = 0.0;
    }
    if push.y != 0.0 and self.player.velocity.y * push.y < 0.0 {
        self.player.velocity.y = 0.0;
    }
}

impl show_wounds(enemy: Opponent, wounded: bool) {
    if enemy.wounded == wounded {
        return;
    }
    hurt = [enemy ->:Bloodied:->][?:ModelResource];
    if not hurt {
        return;
    }
    shown = [enemy.visual ->:UsesModel:->][?:ModelResource];
    if not shown {
        return;
    }
    if wounded {
        enemy.healthy_skin = shown[0];
        enemy.visual del --> shown[0];
        enemy.visual +>:UsesModel:+> hurt[0];
    } else {
        healthy = enemy.healthy_skin;
        if healthy is None {
            return;
        }
        enemy.visual del --> shown[0];
        enemy.visual +>:UsesModel:+> healthy;
    }
    enemy.wounded = wounded;
}

impl FindPatient.begin with World entry {
    visit [here ->:HasOpponent:->];
}

impl FindPatient.consider with Opponent entry {
    if here is self.medic
        or here.health > 0
        or here.gibbed
        or here.dormant
        or here.arena
        or not here.visual.visible
        or not here.death_animation
        or here.rule.inert
        or here.rule.decoration
        or here.rule.passive
        or here.rule.script
        or here.rule.successor
        or here.kind in [
            "monster_supertank",
            "monster_boss2",
            "monster_jorg",
            "monster_makron",
            "misc_insane",
        ]
    {
        return;
    }
    if here.animation_time < float(len(here.death_animation)) - 1.0 {
        return;
    }
    for claimant in [here <-:Mends:<-][?:Opponent] {
        if claimant.health > 0 {
            return;
        }
    }
    if here.pos.sub(self.medic.pos).length() > 1024.0 {
        return;
    }
    sight = self.collision.trace_point(self.medic.pos, here.pos);
    if sight.start_solid or sight.fraction < 1.0 {
        return;
    }
    best = self.best;
    if best is None or here.rule.health > best.rule.health {
        self.best = here;
    }
}

impl raise_patient(patient: Opponent, medic: Opponent, hunted: Player | None) {
    patient.health = patient.rule.health;
    patient.revived = True;
    show_wounds(patient, False);
    patient.visual.visible = True;
    patient.pose_name = "";
    patient.animation_time = 0.0;
    patient.attack_clock = -1.0;
    patient.readied = -1;
    patient.attack_flash = 0.0;
    patient.attack_wait = 1.0;
    patient.attack_profile = -1;
    patient.pain_wait = 0.0;
    patient.pain_down = False;
    patient.duck_wait = 0.0;
    patient.leaping = False;
    patient.remains = 0;
    patient.pending_gibs = -1;
    patient.pending_explosion = False;
    patient.route = [];
    patient.route_areas = [];
    patient.foe = None;
    patient.patrol_goal = None;
    patient.holding = False;
    patient.velocity = Vec3();
    if hunted is not None and hunted.health > 0 {
        patient.last_seen = hunted.pos.add(Vec3());
        patient.alert = 8.0;
        patient.sighted = True;
        medic.last_seen = hunted.pos.add(Vec3());
        medic.alert = 8.0;
    }
    medic del --> patient;
}

impl cable_event(
    world: World,
    medic: Opponent,
    patient: Opponent,
    profile: AttackProfile,
    at: float,
    collision: CollisionMap,
    hunted: Player | None,
) {
    if patient.health > 0 or patient.gibbed {
        return;
    }
    body = patient.pos.sub(Vec3(z=patient.eye_height * 0.5));
    sight = collision.trace_point(medic.pos, body);
    if body.sub(medic.pos).length() > 256.0 or sight.start_solid or sight.fraction < 1.0 {
        return;
    }
    beam_trail(world, medic.pos.add(forward_from(medic.yaw, 0.0).scale(16.0)), body, "drain");
    if abs(at - profile.revive_at) < 0.001 {
        raise_patient(patient, medic, hunted);
    }
}

impl arm_bot(bot: Opponent) {
    bot.inventory spawn AdjustInventory(kind="weapon_gauntlet", amount=1, capacity=1);
    bot.inventory spawn AdjustInventory(kind="weapon_machinegun", amount=1, capacity=1);
    bot.inventory spawn AdjustInventory(kind="bullets", amount=100, capacity=200);
    bot.weapon_slot = 2;
    bot.weapon_wait = 0.0;
    bot.weapon_change = WEAPON_SWITCH_TIME;
    bot.fighting = False;
    bot.enemy_sight = 0.0;
}

impl notices(watcher: Opponent, target: Vec3, distance: float, hostile: bool) -> bool {
    if distance >= 1000.0 {
        return False;
    }
    if distance < 120.0 {
        return True;
    }
    toward = target.sub(watcher.pos);
    toward.z = 0.0;
    facing = toward.length() < 0.001
        or toward.normalized().dot(forward_from(watcher.yaw, 0.0)) > 0.3;
    if distance < 500.0 {
        return facing or hostile;
    }
    return facing;
}

impl skips_attack_waits(enemy: Opponent) -> bool {
    return enemy.game == "q1" and enemy.skill >= 3;
}

impl attack_pause(enemy: Opponent, melee: bool = False) -> float {
    if melee or skips_attack_waits(enemy) {
        return 0.0;
    }
    roll = float((enemy.shot_random * 16807) % 2147483647) / 2147483647.0;
    return enemy.rule.rest_min + enemy.rule.rest_random * roll;
}

impl attack_chance(enemy: Opponent, distance: float, melee: bool) -> float {
    rule = enemy.rule;
    if enemy.game == "q2" {
        if melee {
            return 0.25 if enemy.skill <= 0 else 1.0;
        }
        chance = 0.0;
        if enemy.holding or rule.movement == "none" {
            chance = 0.4;
        } elif distance <= 80.0 {
            chance = 0.2;
        } elif distance < 500.0 {
            chance = rule.near_chance if rule.near_chance >= 0.0 else 0.1;
        } elif distance < 1000.0 {
            chance = rule.mid_chance if rule.mid_chance >= 0.0 else 0.02;
        }
        if enemy.skill <= 0 {
            chance *= 0.5;
        } elif enemy.skill >= 2 {
            chance *= 2.0;
        }
        return chance;
    }
    if melee {
        return 1.0;
    }
    has_melee = melee_reach(enemy) > 0.0;
    if distance < 120.0 {
        return 0.9;
    }
    if distance < 500.0 {
        if rule.near_chance >= 0.0 {
            return rule.near_chance;
        }
        return 0.2 if has_melee else 0.4;
    }
    if distance < 1000.0 {
        if rule.mid_chance >= 0.0 {
            return rule.mid_chance;
        }
        return 0.05 if has_melee else 0.1;
    }
    return 0.0;
}

impl attack_roll(enemy: Opponent, distance: float, melee: bool) -> bool {
    chance = attack_chance(enemy, distance, melee);
    if chance >= 1.0 {
        return True;
    }
    enemy.shot_random = (enemy.shot_random * 48271) % 2147483647;
    return float(enemy.shot_random) / 2147483647.0 < chance;
}

impl CombatState.random -> float {
    self.random_state = (self.random_state * 48271) % 2147483647;
    return float(self.random_state) / 2147483647.0 * 2.0 - 1.0;
}

impl actor_fraction(
    start: Vec3,
    finish: Vec3,
    eye: Vec3,
    height: float,
    top_drop: float = 0.0,
    width: float = 16.0,
    bottom: float = -24.0,
    top: float = 32.0,
) -> float {
    lo = eye.sub(Vec3(x=width, y=width, z=height - bottom));
    hi = eye.add(Vec3(x=width, y=width, z=top - height - top_drop));
    origins = [start.x, start.y, start.z];
    deltas = [finish.x - start.x, finish.y - start.y, finish.z - start.z];
    mins = [lo.x, lo.y, lo.z];
    maxs = [hi.x, hi.y, hi.z];
    enter = 0.0;
    leave = 1.0;
    for axis in range(3) {
        if abs(deltas[axis]) < 0.000001 {
            if origins[axis] < mins[axis] or origins[axis] > maxs[axis] {
                return 1.0;
            }
        } else {
            a = (mins[axis] - origins[axis]) / deltas[axis];
            b = (maxs[axis] - origins[axis]) / deltas[axis];
            enter = max(enter, min(a, b));
            leave = min(leave, max(a, b));
            if enter > leave {
                return 1.0;
            }
        }
    }
    return enter;
}

impl opponent_fraction(start: Vec3, finish: Vec3, enemy: Opponent) -> float {
    return actor_fraction(
        start,
        finish,
        enemy.pos,
        enemy.eye_height,
        0.0,
        enemy.rule.width,
        enemy.rule.hull_bottom,
        enemy.rule.hull_top,
    );
}

impl ensure_profiles(enemy: Opponent) {
    if not enemy.profiles {
        enemy.profiles = rule_profiles(enemy.rule);
    }
}

impl melee_order(enemy: Opponent, index: int) -> int {
    order = 0;
    for i in range(index) {
        if enemy.profiles[i].kind == "melee" {
            order += 1;
        }
    }
    return order;
}

impl select_profile(enemy: Opponent, index: int) {
    ensure_profiles(enemy);
    enemy.attack_profile = index;
    profile = current_profile(enemy);
    enemy.attack_melee = index >= 0 and profile.kind == "melee";
    enemy.alternate_melee = enemy.attack_melee and melee_order(enemy, index) == 1;
}

impl profile_frames(enemy: Opponent, index: int) -> list[int] {
    if index >= 0 and index < len(enemy.profile_animations) and enemy.profile_animations[index] {
        return enemy.profile_animations[index];
    }
    ensure_profiles(enemy);
    if index < 0 or index >= len(enemy.profiles) {
        return enemy.attack_animation;
    }
    if enemy.profiles[index].kind == "melee" {
        if melee_order(enemy, index) == 1 and enemy.alternate_melee_animation {
            return enemy.alternate_melee_animation;
        }
        if enemy.melee_animation {
            return enemy.melee_animation;
        }
    }
    return enemy.attack_animation;
}

impl speaker_for(enemy: Opponent, path: str) -> Speaker | None {
    if not path {
        return None;
    }
    for i in range(len(enemy.speaker_paths)) {
        if enemy.speaker_paths[i] == path and i < len(enemy.speakers) {
            return enemy.speakers[i];
        }
    }
    return None;
}

impl profile_speaker(enemy: Opponent) -> Speaker | None {
    profile = current_profile(enemy);
    speaker = speaker_for(enemy, profile.sound);
    if speaker is not None {
        return speaker;
    }
    return enemy.melee_speaker if profile.kind == "melee" else enemy.attack_speaker;
}

impl request_sound(enemy: Opponent, path: str) {
    speaker = speaker_for(enemy, path);
    if speaker is not None {
        speaker.origin = enemy.pos.add(Vec3());
        speaker.requests += 1;
    }
}

impl body_class(enemy: Opponent) -> str {
    return enemy.rule.movement if enemy.rule.movement in ["fly", "swim"] else "walk";
}

impl provoked(victim: Opponent, attacker: Opponent) -> bool {
    if victim.game == "q1" {
        return victim.kind != attacker.kind or victim.kind == "monster_army";
    }
    return body_class(victim) == body_class(attacker)
        and victim.kind != attacker.kind
        and attacker.kind not in [
            "monster_tank",
            "monster_supertank",
            "monster_makron",
            "monster_jorg",
        ];
}

impl react_to_damage(victim: Opponent, attacker: Opponent) {
    if victim.arena or attacker is victim or attacker is victim.foe or attacker.health <= 0 {
        return;
    }
    if victim.foe is None {
        victim.resume_hunt = victim.alert > 0.0;
    }
    if provoked(victim, attacker) or (victim.game == "q2" and attacker.foe is victim) {
        victim.foe = attacker;
        victim.last_seen = attacker.pos.add(Vec3());
        victim.last_seen_height = attacker.eye_height;
    } elif victim.game == "q2" {
        rival = attacker.foe;
        victim.foe = rival;
        victim.last_seen = attacker.last_seen.add(Vec3());
        victim.last_seen_height = attacker.last_seen_height;
        if isinstance(rival, Opponent) {
            victim.last_seen = rival.pos.add(Vec3());
            victim.last_seen_height = rival.eye_height;
        }
    } else {
        return;
    }
    victim.alert = 8.0;
    victim.sighted = True;
    victim.decision_wait = 0.0;
}

impl gibbable_corpse(enemy: Opponent) -> bool {
    return enemy.health <= 0
        and enemy.game != "q1"
        and enemy.gib_rule is not None
        and not enemy.gibbed
        and not enemy.dormant;
}

impl brutal_toward(enemy: Opponent, foe: Player) -> bool {
    limit = enemy.rule.brutal_health;
    if limit >= 0 or isinstance(foe, Opponent) or -foe.death_overkill <= limit {
        return False;
    }
    return current_profile(enemy).trigger != "corpse"
        or enemy.attack_clock >= 0.0
        or enemy.readied >= 0;
}

impl corpse_attack(enemy: Opponent) -> int {
    ensure_profiles(enemy);
    for i in range(len(enemy.profiles)) {
        if enemy.profiles[i].trigger == "corpse" {
            return i;
        }
    }
    return -1;
}

impl in_void(victim: Opponent) -> bool {
    for world in [victim <-:HasOpponent:<-][?:World] {
        return in_no_drop(world, victim.pos.sub(Vec3(z=victim.eye_height)));
    }
    return False;
}

impl burst(victim: Opponent, overkill: int) {
    victim.gibbed = True;
    victim.visual.visible = False;
    victim.pending_gibs = overkill;
    rule = victim.gib_rule;
    if rule is not None {
        request_sound(victim, rule.sound);
    }
}

impl pain_sequence(enemy: Opponent) -> Reaction | None {
    index = enemy.pain_variant - 1;
    if enemy.pain_down or index < 0 or index >= len(enemy.rule.pains) {
        return None;
    }
    return enemy.rule.pains[index];
}

impl death_sequence(enemy: Opponent) -> Reaction | None {
    index = enemy.death_variant - 1;
    if index < 0 or index >= len(enemy.rule.deaths) {
        return None;
    }
    return enemy.rule.deaths[index];
}

impl reaction_length(sequence: Reaction) -> float {
    return float(len(sequence.frames)) / 10.0 + max(0.0, sequence.hold_time);
}

impl frame_sounds(enemy: Opponent, events: list[FrameEvent], pose: float, reached: float) {
    for event in events {
        if float(event.frame) < pose or float(event.frame) >= reached or not event.sounds {
            continue;
        }
        choice = len(event.sounds) - 1;
        if len(event.sounds) > 1 {
            total = 0.0;
            for i in range(len(event.sounds)) {
                total += event.weights[i] if i < len(event.weights) else 1.0;
            }
            roll = monster_random(enemy) * total;
            for i in range(len(event.sounds)) {
                roll -= event.weights[i] if i < len(event.weights) else 1.0;
                if roll < 0.0 {
                    choice = i;
                    break;
                }
            }
        }
        request_sound(enemy, event.sounds[choice]);
    }
}

impl pain_length(enemy: Opponent) -> float {
    if enemy.pain_down {
        return reaction_length(enemy.rule.knockdown);
    }
    sequence = pain_sequence(enemy);
    if sequence is not None {
        return float(len(sequence.frames)) / 10.0;
    }
    return enemy.rule.pain_duration;
}

impl choose_reaction(
    enemy: Opponent,
    sequences: list[Reaction],
    damage: int,
    airborne: bool = False,
    head_shot: bool = False,
) -> int {
    pool: list[int] = [];
    total = 0.0;
    for i in range(len(sequences)) {
        sequence = sequences[i];
        if sequence.airborne or sequence.head_shot {
            if (sequence.airborne and airborne) or (sequence.head_shot and head_shot) {
                return i + 1;
            }
            continue;
        }
        if damage < sequence.min_damage
            or (sequence.max_damage >= 0 and damage > sequence.max_damage)
            or enemy.health < sequence.min_health
            or (sequence.max_health >= 0 and enemy.health > sequence.max_health)
        {
            continue;
        }
        pool.append(i);
        total += max(0.0, sequence.weight);
    }
    if not pool {
        return 0;
    }
    choice = pool[-1];
    if len(pool) > 1 {
        roll = monster_random(enemy) * total;
        accumulated = 0.0;
        for i in pool {
            accumulated += max(0.0, sequences[i].weight);
            if roll < accumulated {
                choice = i;
                break;
            }
        }
    }
    if sequences[choice].chance < 1.0 and monster_random(enemy) >= sequences[choice].chance {
        return 0;
    }
    return choice + 1;
}

impl pain_cry(victim: Opponent) {
    sounds = victim.rule.pain_sounds;
    if sounds {
        request_sound(victim, sounds[(victim.shot_random // 7919) % len(sounds)]);
    }
}

impl knock_down(victim: Opponent) {
    victim.pain_down = True;
    victim.pain_variant = 0;
    victim.attack_clock = -1.0;
    victim.leaping = False;
    victim.pain_wait = reaction_length(victim.rule.knockdown);
    victim.pain_cooldown = max(victim.pain_cooldown, victim.pain_wait);
    victim.attack_flash = 0.0;
    victim.attack_wait = max(victim.attack_wait, victim.pain_wait);
    victim.decision_wait = 0.0;
    pain_cry(victim);
}

impl dying_solid(actor: Opponent) -> bool {
    sequence = death_sequence(actor);
    return sequence is not None
        and not actor.gibbed
        and actor.animation_time < float(sequence.unsolid_frame);
}

impl lying_down(actor: Opponent) -> bool {
    lying = actor.rule.knockdown;
    if not actor.pain_down or actor.health <= 0 or lying.hold_frame < 0 {
        return False;
    }
    pose = pain_pose_time(actor);
    return pose >= float(lying.unsolid_frame) and pose < float(lying.hold_frame + 1);
}

impl feel_pain(victim: Opponent, taken: int) {
    rule = victim.rule;
    if rule.leap_painless and victim.leaping {
        return;
    }
    if rule.pain_health_reset > 0 {
        victim.health = rule.pain_health_reset;
    }
    if taken < rule.pain_threshold {
        return;
    }
    if rule.knockdown_damage > 0 and taken >= rule.knockdown_damage and not victim.pain_down {
        knock_down(victim);
        return;
    }
    if rule.knockdown_rehit > 0.0 and not victim.pain_down {
        if victim.pain_wait > 0.0 {
            victim.pain_cooldown = rule.knockdown_rehit;
            return;
        }
        if victim.pain_cooldown > 0.0 {
            knock_down(victim);
            return;
        }
    }
    if rule.pain_cry == "hit" {
        pain_cry(victim);
    }
    thrown = victim.velocity.z > 100.0;
    if victim.pain_down or (rule.pain_interval > 0.0 and victim.pain_cooldown > 0.0) {
        current = pain_sequence(victim);
        if thrown and victim.pain_wait > 0.0 and current is not None and not current.airborne {
            for i in range(len(rule.pains)) {
                if rule.pains[i].airborne {
                    victim.pain_variant = i + 1;
                    victim.pain_wait = pain_length(victim);
                    victim.attack_wait = max(victim.attack_wait, victim.pain_wait);
                    break;
                }
            }
        }
        return;
    }
    if taken <= rule.pain_shrug_damage and monster_random(victim) < rule.pain_shrug_chance {
        return;
    }
    if victim.skill >= 2
        and victim.attack_clock >= 0.0
        and current_profile(victim).name in rule.pain_immune
    {
        return;
    }
    if victim.attack_clock >= 0.0 {
        shrugs = current_profile(victim).pain_shrugs;
        shown = int(attack_pose_time(victim));
        if shown < len(shrugs) and monster_random(victim) <= shrugs[shown] {
            return;
        }
    }
    if rule.pain_cry == "due" {
        pain_cry(victim);
    }
    if rule.pain_due_wait {
        victim.pain_cooldown = rule.pain_interval;
    }
    sure = rule.pain_sure_after >= 0.0 and victim.pain_rested > rule.pain_sure_after;
    if not sure
        and rule.pain_chance_scale > 0.0
        and monster_random(victim) * rule.pain_chance_scale > float(taken)
    {
        return;
    }
    choice = choose_reaction(victim, rule.pains, taken, thrown);
    sequence = rule.pains[choice - 1] if choice > 0 else None;
    victim.pain_cooldown = sequence.interval
        if sequence is not None and sequence.interval >= 0.0
        else rule.pain_interval;
    plays = sequence is not None or (not rule.pains and rule.pain_duration > 0.0);
    if victim.game == "q2"
        and victim.skill >= 3
        and not (sequence is not None and sequence.nightmare)
    {
        plays = False;
    }
    if sequence is not None and sequence.sound {
        if plays or sequence.cries {
            request_sound(victim, sequence.sound);
        }
    } elif not rule.pain_cry {
        pain_cry(victim);
    }
    if not plays {
        return;
    }
    victim.pain_variant = choice;
    victim.attack_clock = -1.0;
    victim.leaping = False;
    victim.duck_wait = 0.0;
    victim.pain_wait = pain_length(victim);
    victim.attack_flash = 0.0;
    victim.attack_wait = max(victim.attack_wait, victim.pain_wait);
    victim.decision_wait = 0.0;
}

impl begin_death(victim: Opponent, taken: int, point: Vec3 | None) {
    rule = victim.rule;
    head = point is not None and abs(victim.pos.z - victim.eye_height + 25.0 - point.z) <= 4.0;
    victim.death_variant = choose_reaction(victim, rule.deaths, taken, False, head);
    select_death(victim);
    sequence = death_sequence(victim);
    if sequence is not None and (sequence.toss_side > 0.0 or sequence.toss_up > 0.0) {
        victim.velocity = Vec3(
            x=(monster_random(victim) * 2.0 - 1.0) * sequence.toss_side,
            y=(monster_random(victim) * 2.0 - 1.0) * sequence.toss_side,
            z=sequence.toss_up + monster_random(victim) * sequence.toss_up_random,
        );
        victim.grounded = False;
    }
    request_sound(
        victim, sequence.sound if sequence is not None and sequence.sound else rule.death_sound
    );
}

impl select_death(victim: Opponent) {
    index = victim.death_variant - 1;
    if index >= 0 and index < len(victim.death_animations) and victim.death_animations[index] {
        victim.death_animation = victim.death_animations[index];
    }
}

impl dying_shot(
    world: World,
    enemy: Opponent,
    event: FrameEvent,
    profile: AttackProfile,
    collision: CollisionMap,
    person: Player,
    tally: CombatState | None,
) {
    forward = forward_from(enemy.yaw, 0.0);
    start = enemy.pos.sub(Vec3(z=enemy.eye_height)).add(forward.scale(event.muzzle.x)).add(
        right_from(enemy.yaw).scale(event.muzzle.y)
    ).add(Vec3(z=event.muzzle.z));
    yaw = enemy.yaw - math.radians(event.aim_yaw);
    pitch = math.radians(event.aim_pitch);
    heading = Vec3(
        x=math.cos(yaw) * math.cos(pitch), y=math.sin(yaw) * math.cos(pitch), z=math.sin(pitch)
    );
    request_sound(enemy, profile.sound);
    if profile.missile_speed > 0.0 {
        flash_muzzle(enemy, profile, start);
        launch_missile(world, enemy, heading, profile, person, start);
    } else {
        opponent_shot(
            world, enemy, person, collision, profile, 0.0, person, tally, 0, start, heading
        );
    }
}

impl death_events(
    world: World,
    enemy: Opponent,
    sequence: Reaction,
    advance: float,
    collision: CollisionMap,
    person: Player,
    tally: CombatState | None,
) -> float {
    ensure_profiles(enemy);
    start = enemy.animation_time;
    finish = start + advance;
    if enemy.death_burst > 0 {
        if finish < float(int(start) + 1) {
            return advance;
        }
        for event in sequence.events {
            if event.fire and event.frame == int(start) {
                for profile in enemy.profiles {
                    if profile.name == event.fire {
                        dying_shot(world, enemy, event, profile, collision, person, tally);
                    }
                }
            }
        }
        enemy.death_burst -= 1;
        return advance - 1.0;
    }
    frame_sounds(enemy, sequence.events, start, finish);
    for event in sequence.events {
        leaves = event.leaves;
        if leaves is not None and float(event.frame) >= start and float(event.frame) < finish {
            leave_behind(enemy, leaves);
        }
        if not event.fire or float(event.frame) < start or float(event.frame) >= finish {
            continue;
        }
        for profile in enemy.profiles {
            if profile.name != event.fire {
                continue;
            }
            dying_shot(world, enemy, event, profile, collision, person, tally);
            if event.held and profile.burst_max > 1 {
                enemy.shot_random = (enemy.shot_random * 48271) % 2147483647;
                enemy.death_burst = profile.burst_min
                    - 1
                    + enemy.shot_random % (profile.burst_max - profile.burst_min + 1);
            }
        }
    }
    return advance;
}

impl leaving_of(enemy: Opponent) -> Fixture | None {
    figures = [enemy ->:Sheds:->][?:Fixture];
    return figures[0] if figures else None;
}

impl place_leaving(enemy: Opponent, spot: Vec3, yaw: float, clock: float) {
    figure = leaving_of(enemy);
    if figure is None {
        return;
    }
    figure.pos = spot;
    figure.yaw = yaw;
    figure.clock = clock;
    figure.visual.visible = True;
    area = area_of(enemy);
    if area is not None {
        move_to_area(figure, area);
    }
    for hum in [figure ->:Hums:->][?:Speaker] {
        hum.origin = spot.add(Vec3());
        hum.playing = True;
    }
}

impl leave_behind(enemy: Opponent, leaves: Leaving) {
    place_leaving(
        enemy, enemy.standing().add(enemy.visual.offset).add(leaves.offset), enemy.yaw, 0.0
    );
}

impl corpse_settled(enemy: Opponent) -> bool {
    return enemy.health <= 0
        and (
            not enemy.death_animation or enemy.animation_time >= float(len(enemy.death_animation))
        );
}

impl drop_due(enemy: Opponent) -> bool {
    waits = False;
    for sequence in enemy.rule.deaths {
        waits = waits or sequence.drop_frame > 0;
    }
    if not waits {
        return True;
    }
    sequence = death_sequence(enemy);
    return sequence is not None and enemy.animation_time >= float(sequence.drop_frame);
}

impl instagib_on -> bool {
    return _instagib.on;
}

impl set_instagib(on: bool) {
    _instagib.on = on;
}

impl damage_opponent(
    victim: Opponent,
    amount: int,
    inventory: Inventory | None = None,
    state: CombatState | None = None,
    bypass_armor: bool = False,
    attacker: Player | None = None,
    means: str = "",
    tally: CombatState | None = None,
    bypass_protection: bool = False,
) -> int {
    point = victim.struck;
    victim.struck = None;
    if victim.dormant or victim.rule.script or victim.rule.decoration {
        return 0;
    }
    if victim.health <= 0 {
        if gibbable_corpse(victim) and amount > 0 {
            victim.remains -= amount;
            if gibs_at(victim.gib_rule, victim.remains) {
                burst(victim, -victim.remains);
            }
        }
        return 0;
    }
    if _instagib.on and amount > 0 and not victim.arena {
        amount = victim.health + 1000;
        bypass_armor = True;
        bypass_protection = True;
    }
    if victim.rule.power_screen > 0
        and not bypass_armor
        and attacker is not None
        and amount > 0
        and not crouching(victim)
    {
        if victim.power_cells < 0 {
            victim.power_cells = victim.rule.power_screen;
        }
        toward = attacker.pos.sub(victim.pos);
        toward.z = 0.0;
        if victim.power_cells > 0
            and toward.length() > 0.001
            and toward.normalized().dot(forward_from(victim.yaw, 0.0)) > 0.3
        {
            saved = min(victim.power_cells, amount // 3);
            victim.power_cells -= saved;
            amount -= saved;
        }
    }
    damage = victim spawn Damage(
        amount=amount,
        bypass_armor=bypass_armor,
        bypass_protection=bypass_protection,
        attacker=attacker,
        means=means,
    );
    if state is not None and damage.dealt > 0 {
        state.hit_flash = 0.15;
        state.hits += 1;
    }
    if damage.killed {
        if not victim.rule.inert and not victim.rule.good_guy {
            if state is not None {
                state.kills += 1;
            } elif tally is not None and not victim.arena {
                tally.kills += 1;
            }
        }
        if not victim.revived {
            victim.activation spawn Fire(inventory=inventory);
        }
        victim.visual.visible = (
            bool(victim.death_animation) or isinstance(victim.visual, PlayerRig)
        )
            and not victim.rule.vanish_on_death;
        victim.attack_clock = -1.0;
        victim.attack_flash = 0.0;
        victim.leaping = False;
        victim.pain_down = False;
        victim.pose_name = "death";
        victim.animation_time = 0.0;
        victim.respawn_wait = 1.7 if victim.arena else 3.0;
        victim.pending_explosion = victim.rule.death_splash > 0;
        victim.remains = -damage.overkill;
        victim.death_variant = 0;
        victim.death_burst = 0;
        if gibs_at(victim.gib_rule, victim.remains) and not (victim.arena and in_void(victim)) {
            burst(victim, damage.overkill);
        } else {
            begin_death(victim, damage.dealt + damage.overkill, point);
        }
        return damage.dealt;
    }
    if isinstance(attacker, Opponent) {
        react_to_damage(victim, attacker);
    } elif attacker is not None and not victim.arena and not victim.rule.passive {
        if victim.game == "q1" and victim.alert <= 0.0 {
            victim.attack_wait = max(victim.attack_wait, 1.0);
        }
        victim.foe = None;
        victim.resume_hunt = False;
        if victim.last_seen.sub(attacker.pos).length() > 0.001 {
            victim.last_seen = attacker.pos.add(Vec3());
            victim.last_seen_height = 22.0;
        }
        victim.alert = 8.0;
        victim.sighted = True;
        victim.decision_wait = 0.0;
    }
    if damage.dealt <= 0 {
        return 0;
    }
    if isinstance(victim.visual, PlayerRig) {
        victim.visual.hurt = True;
        return damage.dealt;
    }
    if victim.health < victim.max_health // 2 {
        show_wounds(victim, True);
    }
    if victim.game == "q2" and crouching(victim) {
        return damage.dealt;
    }
    feel_pain(victim, damage.dealt);
    if victim.skill >= 3 and victim.game in ["q1", "q2"] {
        victim.pain_cooldown = max(victim.pain_cooldown, 5.0);
    }
    return damage.dealt;
}

impl knock_back(actor: Player, game: str, direction: Vec3, amount: float, self_hit: bool = False) {
    if amount <= 0.0 or direction.length() < 0.000001 {
        return;
    }
    if isinstance(actor, Opponent)
        and (
            actor.dormant
            or actor.rule.script
            or actor.rule.decoration
            or actor.rule.movement == "none"
        )
    {
        return;
    }
    speed = 0.0;
    if game == "q2" {
        mass = 200.0;
        if isinstance(actor, Opponent) {
            if actor.health <= 0 {
                return;
            }
            mass = max(50.0, Q2_MASSES.get(actor.kind, 200.0));
        }
        human = self_hit and not isinstance(actor, Opponent);
        speed = (1600.0 if human else 500.0) * amount / mass;
    } elif game == "q3" {
        if (isinstance(actor, Opponent) and not actor.arena) or actor.health <= 0 {
            return;
        }
        knock = min(amount, 200.0);
        speed = 1000.0 * knock / 200.0;
        if actor.knockback_time <= 0.0 {
            actor.knockback_time = max(0.05, min(0.2, knock * 0.002));
        }
    } else {
        if isinstance(actor, Opponent) {
            return;
        }
        speed = amount * 8.0;
    }
    actor.velocity = actor.velocity.add(direction.normalized().scale(speed));
    if actor.velocity.z > 0.0 {
        actor.grounded = False;
    }
}

impl strike(
    target: Player,
    amount: int,
    attacker: Opponent,
    source: Vec3 | None = None,
    means: str = "",
    tally: CombatState | None = None,
    kick: int = -1,
) -> int {
    origin = source if source is not None else attacker.pos;
    push = float(amount if kick < 0 else kick);
    if isinstance(target, Opponent) {
        knock_back(target, attacker.game, target.pos.sub(origin), push);
        dealt = damage_opponent(target, amount, attacker=attacker, means=means, tally=tally);
        if dealt > 0 and target.arena {
            target.alert = max(target.alert, 8.0);
            target.last_seen = attacker.pos;
            target.foe = attacker;
        }
        return dealt;
    }
    if target.health > 0 or body_struck(target) {
        knock_back(target, attacker.game, target.pos.sub(origin), push);
    }
    result = target spawn Damage(amount=amount, source=source, attacker=attacker, means=means);
    return result.dealt;
}

impl Aim.begin with World entry {
    visit [here ->:HasOpponent:->];
    visit [here ->:HasCorpse:->];
}

impl Aim.test_corpse with Corpse entry {
    if not shootable(here) {
        return;
    }
    hit = actor_fraction(self.start, self.finish, here.pos, here.eye_height, 40.0);
    if hit < self.fraction {
        self.fraction = hit;
        self.target = None;
        self.corpse = here;
    }
}

impl Aim.test_target with Opponent entry {
    corpse = gibbable_corpse(here);
    if here is self.ignore
        or (here.health <= 0 and not corpse)
        or here.dormant
        or here.pain_down
        or here.rule.decoration
    {
        return;
    }
    settled = corpse and not here.arena and corpse_settled(here);
    hit = actor_fraction(
        self.start,
        self.finish,
        here.pos,
        here.eye_height,
        (40.0 if here.arena else 0.0) if corpse else (32.0 if crouching(here) else 0.0),
        here.rule.dead_width if settled else here.rule.width,
        here.rule.dead_bottom if settled else here.rule.hull_bottom,
        here.rule.dead_top if settled else here.rule.hull_top,
    );
    if hit < self.fraction {
        self.fraction = hit;
        self.target = here;
        self.corpse = None;
    }
}

impl line_of_fire(
    world: World,
    shooter: Opponent,
    person: Player | None,
    start: Vec3,
    finish: Vec3,
    collision: CollisionMap,
    limit: float,
) -> LineHit {
    result = LineHit(fraction=limit);
    if person is not None and (person.health > 0 or body_struck(person)) {
        hit = actor_fraction(start, finish, person.pos, collision.eye_height, collision.top_drop);
        if hit < result.fraction {
            result.actor = person;
            result.fraction = hit;
        }
    }
    query = world spawn Aim(
        start=start,
        finish=finish,
        height=collision.eye_height,
        fraction=result.fraction,
        ignore=shooter,
    );
    if query.target is not None and query.fraction < result.fraction {
        result.actor = query.target;
        result.fraction = query.fraction;
    } elif query.corpse is not None and query.fraction < result.fraction {
        result.actor = None;
        result.corpse = query.corpse;
        result.fraction = query.fraction;
    }
    return result;
}

impl selected_weapon(state: CombatState) -> WeaponRule {
    for rule in state.rules {
        if rule.slot == state.weapon {
            return rule;
        }
    }
    return WeaponRule(
        slot=state.weapon,
        key="",
        name="Heavy" if state.weapon == 2 else "Basic",
        ammo="shells" if state.weapon == 2 else "",
        damage=50 if state.weapon == 2 else 15,
        interval=0.7 if state.weapon == 2 else 0.3,
        reach=4096.0,
    );
}

impl shot_game(state: CombatState, rule: WeaponRule) -> str {
    return rule.game or state.game;
}

impl weapon_cue(state: CombatState, game: str, path: str) -> str {
    return game + ":" + path if state.game == "passion" and game else path;
}

impl owns_weapon(player: Player, rule: WeaponRule) -> bool {
    return quantity(player.inventory, owned_kind(rule)) > 0
        or (rule.hand_thrown and quantity(player.inventory, rule.ammo) > 0);
}

impl select_weapon(player: Player, state: CombatState, slot: int) -> bool {
    if state.grenade_phase > 0 {
        return False;
    }
    if not state.rules {
        if slot not in [1, 2] {
            return False;
        }
        state.weapon = slot;
        return True;
    }
    for rule in state.rules {
        if rule.slot == slot and owns_weapon(player, rule) {
            state.weapon = slot;
            return True;
        }
    }
    return False;
}

impl muzzle_point(player: Player, game: str) -> Vec3 {
    ahead = forward_from(player.yaw, player.pitch);
    side = right_from(player.yaw);
    up = side.cross(ahead).normalized();
    if game == "q1" {
        return player.pos.add(ahead.scale(8.0)).sub(Vec3(z=6.0));
    }
    if game == "q2" {
        return player.pos.add(ahead.scale(8.0)).add(side.scale(7.0)).sub(up.scale(8.0));
    }
    return player.pos.add(ahead.scale(14.0)).add(side.scale(5.0)).sub(up.scale(6.0));
}

impl launch_point(
    player: Player, rule: WeaponRule, direction: Vec3, collision: CollisionMap, state: CombatState
) -> Vec3 {
    ahead = rule.muzzle.x;
    aside = rule.muzzle.y;
    above = rule.muzzle.z;
    if rule.muzzle_alternates and state.shots % 2 == 0 {
        aside = -aside;
    }
    if rule.muzzle_jitter > 0.0 {
        aside += state.random() * rule.muzzle_jitter;
        above += state.random() * rule.muzzle_jitter;
    }
    if rule.muzzle_orbit > 0.0 {
        turn = float(state.shots % 6) * math.pi / 3.0;
        ahead -= rule.muzzle_orbit * math.sin(turn);
        above += rule.muzzle_orbit * math.cos(turn);
    }
    reach = direction.scale(ahead);
    if rule.muzzle_level {
        reach.z = 0.0;
    }
    point = player.pos.add(reach).add(right_from(player.yaw).scale(aside)).add(Vec3(z=above));
    if collision.trace_point(player.pos, point).fraction < 1.0 {
        return player.pos;
    }
    return point;
}

impl discharge_lightning(
    world: World, player: Player, collision: CollisionMap, state: CombatState, rule: WeaponRule
) {
    cells = quantity(player.inventory, rule.ammo);
    player.inventory spawn AdjustInventory(kind=rule.ammo, amount=-cells);
    state.cooldown = rule.interval * fire_interval_scale(player);
    state.flash = 0.08;
    state.shots += 1;
    amount = int(float(35 * cells) * damage_scale(player, shot_game(state, rule)));
    center = player.pos.sub(Vec3(z=collision.eye_height - 4.0));
    blast_actors(
        world,
        center,
        amount,
        float(amount + 40),
        False,
        player,
        collision,
        state,
        game=shot_game(state, rule),
    );
}

impl fire_weapon(
    world: World, player: Player, collision: CollisionMap, state: CombatState
) -> bool {
    if player.health <= 0 or state.cooldown > 0.000001 {
        return False;
    }
    rule = selected_weapon(state);
    if rule.hand_thrown or (state.rules and not owns_weapon(player, rule)) {
        return False;
    }
    game = shot_game(state, rule);
    if rule.ammo and quantity(player.inventory, rule.ammo) < rule.cost {
        return False;
    }
    direction = forward_from(player.yaw, player.pitch);
    if game == "q3" and rule.key == "gauntlet" {
        fist = launch_point(player, rule, direction, collision, state);
        reach = fist.add(direction.scale(rule.reach));
        wall = collision.trace_point(fist, reach);
        touch = world spawn Aim(
            start=fist, finish=reach, height=collision.eye_height, fraction=wall.fraction
        );
        if touch.target is None {
            return False;
        }
    }
    if game == "q1" and rule.key == "lightning" and player.water_depth > 1 {
        discharge_lightning(world, player, collision, state, rule);
        return True;
    }
    if rule.ammo {
        player.inventory spawn AdjustInventory(kind=rule.ammo, amount=-rule.cost);
    }
    scale = damage_scale(player, game);
    state.cooldown = rule.interval * fire_interval_scale(player);
    state.flash = 0.08;
    state.shots += 1;
    if game == "q3" and rule.key != "gauntlet" {
        state.accuracy_shots += 1;
    }
    state.impact_model = -1;
    if rule.punch > 0.0 {
        state.punch = rule.punch;
        state.punch_time = rule.punch_time;
        state.punch_left = rule.punch_time;
    }
    if game == "q2" and rule.key == "machinegun" {
        climb = 1.5 * float(state.climb);
        direction = forward_from(player.yaw, player.pitch + math.radians(climb));
        state.punch = climb;
        state.punch_time = 0.1;
        state.punch_left = 0.1;
        state.climb = min(9, state.climb + 1);
    }
    side = right_from(player.yaw);
    up = side.cross(direction).normalized();
    origin = launch_point(player, rule, direction, collision, state);
    if rule.speed > 0.0 {
        velocity = direction.scale(rule.speed);
        if rule.gravity and game == "q3" {
            velocity = direction.add(Vec3(z=0.2)).normalized().scale(rule.speed);
        } elif rule.gravity {
            velocity = velocity.add(Vec3(z=200.0));
        }
        world +>:HasProjectile:+> Projectile(
            pos=origin,
            velocity=velocity,
            damage=int(float(rule.damage) * scale),
            splash=int(float(rule.splash) * scale),
            radius=rule.radius,
            gravity=rule.gravity,
            remaining=rule.fuse,
            lead=0.05 if game == "q3" else 0.0,
            effect=rule.effect,
            game=rule.game,
            beam_damage=int(float(rule.beam_damage) * scale),
            beam_radius=rule.beam_radius,
            burst_damage=int(float(rule.burst_damage) * scale),
            burst_radius=rule.burst_radius,
            kick=int(float(rule.kick) * scale) if rule.kick >= 0 else -1,
        );
        if game == "q2" and rule.effect in ["q2_bolt", "q2_hyperbolt", "q2_rocket"] {
            check_dodge(world, player, direction, collision, state);
        }
        state.target = player.pos;
        return True;
    }
    victims: list[Opponent] = [];
    amounts: list[int] = [];
    kicks: list[float] = [];
    bodies: list[Corpse] = [];
    wounds: list[int] = [];
    for pellet in range(rule.pellets) {
        shot = direction;
        if rule.spread > 0.0 and rule.circular {
            turn = (state.random() + 1.0) * math.pi;
            shot = shot.add(side.scale(math.cos(turn) * state.random() * rule.spread)).add(
                up.scale(math.sin(turn) * state.random() * rule.spread)
            );
        } elif rule.spread > 0.0 {
            shot = shot.add(side.scale(state.random() * rule.spread)).add(
                up.scale(state.random() * rule.vertical_spread)
            );
        }
        finish = origin.add(shot.normalized().scale(rule.reach));
        wall = collision.trace_point(origin, finish);
        query = world spawn Aim(
            start=origin, finish=finish, height=collision.eye_height, fraction=wall.fraction
        );
        state.target = origin.lerp(finish, query.fraction);
        hits: list[Opponent] = [];
        if rule.piercing {
            for enemy in [world ->:HasOpponent:->][?:Opponent] {
                if enemy.health > 0
                    and not enemy.dormant
                    and opponent_fraction(origin, finish, enemy) < wall.fraction
                {
                    hits.append(enemy);
                }
            }
            if game in ["q2", "q3"] {
                rail_trail(
                    world,
                    muzzle_point(player, game),
                    origin.lerp(finish, wall.fraction),
                    game + "_rail",
                );
            }
        } elif query.target is not None {
            hits.append(query.target);
        } elif query.corpse is not None {
            body = query.corpse;
            impact_spray(
                world,
                origin.lerp(finish, query.fraction),
                shot.normalized().scale(-1.0),
                True,
                rule.key,
            );
            if body not in bodies {
                bodies.append(body);
                wounds.append(0);
            }
            wounds[bodies.index(body)] += int(float(rule.damage) * scale);
        }
        if rule.key == "lightning" {
            beam_trail(
                world,
                muzzle_point(player, game),
                origin.lerp(finish, query.fraction),
                "player_lightning",
            );
        }
        for victim in hits {
            fraction = opponent_fraction(origin, finish, victim);
            impact_spray(
                world, origin.lerp(finish, fraction), shot.normalized().scale(-1.0), True, rule.key
            );
            victim.last_seen = player.pos;
            victim.last_seen_height = collision.eye_height;
            victim.alert = 8.0;
            victim.struck = player.pos.lerp(finish, fraction);
            if victim not in victims {
                victims.append(victim);
                amounts.append(0);
                kicks.append(0.0);
            }
            amounts[victims.index(victim)] += int(float(rule.damage) * scale);
            kicks[victims.index(victim)] += float(rule.kick if rule.kick >= 0 else rule.damage)
                * scale;
        }
        if (not hits or rule.piercing) and query.corpse is None and wall.fraction < 1.0 {
            struck_at = origin.lerp(finish, wall.fraction);
            surface = collision.surface_class(wall);
            if surface < 2 {
                impact_spray(world, struck_at, wall.normal);
            }
            wall_impact(world, game, rule.key, struck_at, wall.normal, surface, wall.model);
            state.impact_model = wall.model;
            state.impacts.append(
                WeaponImpact(
                    model=wall.model,
                    amount=int(float(rule.damage) * scale),
                    origin=origin.lerp(finish, wall.fraction),
                ),
            );
        }
    }
    for i in range(len(bodies)) {
        damage_corpse(world, bodies[i], wounds[i]);
    }
    if game == "q3" and rule.key != "gauntlet" and any([victim.health > 0 for victim in victims]) {
        state.accuracy_hits += 1;
    }
    for i in range(len(victims)) {
        knock_back(victims[i], game, direction, kicks[i]);
        damage_opponent(
            victims[i], amounts[i], player.inventory, state, attacker=player, means=rule.key
        );
    }
    if game == "q3" and rule.key == "railgun" {
        if victims {
            state.rail_streak += 1;
            if state.rail_streak >= 2 {
                state.rail_streak -= 2;
                state.awards.append("impressive");
            }
        } else {
            state.rail_streak = 0;
        }
    }
    return True;
}

impl throw_hand_grenade(
    world: World,
    player: Player,
    collision: CollisionMap,
    state: CombatState,
    rule: WeaponRule,
    held: bool,
) -> bool {
    change = player.inventory spawn AdjustInventory(kind=rule.ammo, amount=-rule.cost);
    if change.accepted != -rule.cost {
        return False;
    }
    speed = 400.0 + (3.0 - state.grenade_remaining) * (400.0 / 3.0);
    scale = damage_scale(player, shot_game(state, rule));
    aim = forward_from(player.yaw, player.pitch);
    grenade = Projectile(
        pos=launch_point(player, rule, aim, collision, state),
        velocity=aim.scale(speed).add(Vec3(z=200.0)),
        damage=int(float(rule.damage) * scale),
        splash=int(float(rule.splash) * scale),
        radius=rule.radius,
        gravity=True,
        remaining=max(0.001, state.grenade_remaining),
        effect=rule.effect,
        game=rule.game,
    );
    state.shots += 1;
    state.flash = 0.08;
    state.cooldown = rule.interval * fire_interval_scale(player);
    if held {
        projectile_blast(world, grenade, player, collision, state);
    } else {
        world +>:HasProjectile:+> grenade;
    }
    state.grenade_phase = 4 if held else 0;
    state.grenade_clock = 0.0;
    state.grenade_remaining = 0.0;
    return True;
}

impl release_live_grenade(
    world: World, player: Player, collision: CollisionMap, state: CombatState
) -> bool {
    if shot_game(state, selected_weapon(state)) != "q2" or state.grenade_phase not in [2, 3] {
        return False;
    }
    rule = selected_weapon(state);
    if not rule.hand_thrown {
        return False;
    }
    state.grenade_remaining = 0.0;
    released = throw_hand_grenade(world, player, collision, state, rule, True);
    state.grenade_phase = 0;
    return released;
}

impl bfg_wind_up(
    world: World,
    player: Player,
    collision: CollisionMap,
    state: CombatState,
    rule: WeaponRule,
    dt: float,
) -> bool {
    state.charge = max(0.0, state.charge - dt);
    if state.charge > 0.000001 {
        return False;
    }
    rest = state.cooldown;
    state.cooldown = 0.0;
    if rule.key == "bfg" and fire_weapon(world, player, collision, state) {
        state.cooldown = max(0.0, rest);
    } else {
        state.cooldown = rest;
    }
    return False;
}

impl chaingun_frame(
    world: World,
    player: Player,
    collision: CollisionMap,
    state: CombatState,
    rule: WeaponRule,
    held: bool,
) -> bool {
    if not held {
        if state.spin > 10 {
            state.cues.append(weapon_cue(state, "q2", "sound/weapons/Chngnd1a.wav"));
        }
        state.spin = 0;
        return False;
    }
    if state.cooldown > 0.000001 {
        return False;
    }
    if quantity(player.inventory, rule.ammo) < rule.cost {
        state.spin = 0;
        out_of_ammo(player, state);
        return False;
    }
    state.spin += 1;
    if state.spin == 1 {
        state.cues.append(weapon_cue(state, "q2", "sound/weapons/Chngnu1a.wav"));
    }
    shots = 1 if state.spin <= 5 else (2 if state.spin <= 10 else 3);
    fired = False;
    for shot in range(shots) {
        state.cooldown = 0.0;
        if fire_weapon(world, player, collision, state) {
            fired = True;
        }
    }
    state.cooldown = 0.1 * fire_interval_scale(player);
    return fired;
}

impl out_of_ammo(player: Player, state: CombatState) {
    if shot_game(state, selected_weapon(state)) in ["q2", "q3"] {
        state.cues.append(
            weapon_cue(state, shot_game(state, selected_weapon(state)), "sound/weapons/noammo.wav")
        );
    }
    fallback_weapon(player, state);
}

impl weapon_rule(state: CombatState, slot: int) -> WeaponRule | None {
    for rule in state.rules {
        if rule.slot == slot {
            return rule;
        }
    }
    return None;
}

impl has_ammo_for(player: Player, rule: WeaponRule) -> bool {
    return not rule.ammo or quantity(player.inventory, rule.ammo) >= rule.cost;
}

impl swap_weapon(state: CombatState, rule: WeaponRule) {
    old = selected_weapon(state);
    state.holstered = old.slot;
    state.lowering = old.lower_time;
    state.raising = rule.raise_time;
    state.switches += 1;
    state.weapon = rule.slot;
    state.spin = 0;
    state.climb = 0;
    state.charge = 0.0;
    state.cooldown = max(state.cooldown, old.lower_time + rule.raise_time);
}

impl change_weapon(player: Player, state: CombatState, slot: int) -> bool {
    if state.grenade_phase > 0 or state.charge > 0.0 or not state.rules {
        return select_weapon(player, state, slot);
    }
    rule = weapon_rule(state, slot);
    if state.rules[0].role > 0 and rule is None {
        return change_role(player, state, slot);
    }
    if rule is None or not owns_weapon(player, rule) {
        if state.game == "q1" {
            state.messages.append("no weapon.");
        } elif state.game == "q2" and rule is not None {
            state.messages.append("Out of item: " + rule.name);
        }
        return False;
    }
    if not has_ammo_for(player, rule) {
        if state.game == "q1" {
            state.messages.append("not enough ammo.");
        } elif state.game == "q2" {
            state.messages.append(
                ("No " if quantity(player.inventory, rule.ammo) == 0 else "Not enough ")
                    + rule.ammo
                    + " for "
                    + rule.name
                    + ".",
            );
        }
        return False;
    }
    if rule.slot == state.weapon {
        return False;
    }
    swap_weapon(state, rule);
    return True;
}

impl change_role(player: Player, state: CombatState, role: int) -> bool {
    held = [rule for rule in state.rules if rule.role == role and owns_weapon(player, rule)];
    if len(held) == 0 {
        state.messages.append("no weapon.");
        return False;
    }
    current = -1;
    for i in range(len(held)) {
        if held[i].slot == state.weapon {
            current = i;
        }
    }
    for step in range(1, len(held) + 1) {
        rule = held[(current + step) % len(held)];
        if rule.slot != state.weapon and has_ammo_for(player, rule) {
            swap_weapon(state, rule);
            return True;
        }
    }
    if current < 0 {
        state.messages.append("not enough ammo.");
    }
    return False;
}

impl cycle_weapon(player: Player, state: CombatState, step: int) -> bool {
    if step == 0 or not state.rules or state.grenade_phase > 0 or state.charge > 0.0 {
        return False;
    }
    slots = [pair[1] for pair in sorted([(rule.role, rule.slot) for rule in state.rules])];
    if state.weapon not in slots {
        return False;
    }
    current = slots.index(state.weapon);
    for offset in range(1, len(slots)) {
        rule = weapon_rule(state, slots[(current + offset * step) % len(slots)]);
        if rule is not None and owns_weapon(player, rule) and has_ammo_for(player, rule) {
            swap_weapon(state, rule);
            return True;
        }
    }
    return False;
}

impl pickup_switch(player: Player, state: CombatState, key: str, fresh: bool) -> bool {
    if state.grenade_phase > 0 or state.charge > 0.0 {
        return False;
    }
    for rule in state.rules {
        if owned_kind(rule) != "weapon_" + key
            or rule.slot == state.weapon
            or not owns_weapon(player, rule)
        {
            continue;
        }
        if (state.game in ["q2", "passion"] and not fresh)
            or (state.game == "q3" and key == "machinegun")
        {
            return False;
        }
        swap_weapon(state, rule);
        return True;
    }
    return False;
}

impl fallback_weapon(player: Player, state: CombatState) -> bool {
    for slot in state.fallback {
        for rule in state.rules {
            if rule.slot != slot or not owns_weapon(player, rule) {
                continue;
            }
            if rule.avoid_underwater and player.water_depth > 1 {
                continue;
            }
            if not rule.ammo or quantity(player.inventory, rule.ammo) >= rule.cost {
                swap_weapon(state, rule);
                state.cooldown = max(state.cooldown, 0.2);
                return True;
            }
        }
    }
    return False;
}

impl weapon_input(
    world: World, player: Player, collision: CollisionMap, state: CombatState, held: bool, dt: float
) -> bool {
    if player.health <= 0 {
        release_live_grenade(world, player, collision, state);
        return False;
    }
    if dt <= 0.0 {
        return False;
    }
    rule = selected_weapon(state);
    was_firing = state.firing;
    state.firing = held;
    state.quiet = False;
    state.punch_left = max(0.0, state.punch_left - dt);
    if not held {
        state.climb = 0;
    }
    if state.charge > 0.0 {
        return bfg_wind_up(world, player, collision, state, rule, dt);
    }
    if shot_game(state, rule) == "q2" and rule.key == "chaingun" {
        return chaingun_frame(world, player, collision, state, rule, held);
    }
    if state.grenade_phase == 0 {
        if not held or state.cooldown > 0.000001 {
            return False;
        }
        if rule.ammo and quantity(player.inventory, rule.ammo) < rule.cost {
            out_of_ammo(player, state);
            return False;
        }
        if shot_game(state, rule) == "q2" and rule.key == "bfg" {
            state.charge = 0.8;
            state.flash = 0.08;
            state.cooldown = rule.interval * fire_interval_scale(player);
            return True;
        }
        if not rule.hand_thrown {
            fired = fire_weapon(world, player, collision, state);
            if fired and shot_game(state, rule) == "q3" and rule.key == "lightning" and was_firing {
                state.quiet = True;
                if state.shots % 12 == 0 {
                    state.cues.append(
                        weapon_cue(state, "q3", "sound/weapons/lightning/lg_hum.wav")
                    );
                }
            }
            return fired;
        }
        if not owns_weapon(player, rule) {
            return False;
        }
        state.grenade_phase = 1;
        state.grenade_clock = 1.0;
        return False;
    }
    if state.grenade_phase == 4 {
        if not held {
            state.grenade_phase = 0;
        }
        return False;
    }
    if state.grenade_phase == 1 {
        pulling = state.grenade_clock;
        state.grenade_clock = max(0.0, state.grenade_clock - dt);
        if shot_game(state, rule) == "q2" and pulling > 0.5 and state.grenade_clock <= 0.5 {
            state.cues.append(weapon_cue(state, "q2", "sound/weapons/hgrena1b.wav"));
        }
        if state.grenade_clock > 0.000001 {
            return False;
        }
        state.grenade_phase = 2;
        state.grenade_remaining = 3.2;
        if not held {
            state.grenade_phase = 3;
            state.grenade_clock = 0.1;
        }
        return False;
    }
    state.grenade_remaining = max(0.0, state.grenade_remaining - dt);
    if state.grenade_remaining <= 0.000001 {
        return throw_hand_grenade(world, player, collision, state, rule, True);
    }
    if state.grenade_phase == 2 {
        if not held {
            state.grenade_phase = 3;
            state.grenade_clock = 0.1;
        }
        return False;
    }
    state.grenade_clock = max(0.0, state.grenade_clock - dt);
    if state.grenade_clock <= 0.000001 {
        return throw_hand_grenade(world, player, collision, state, rule, False);
    }
    return False;
}

impl blast_actors(
    world: World,
    origin: Vec3,
    splash: int,
    radius: float,
    hostile: bool,
    player: Player,
    collision: CollisionMap,
    state: CombatState,
    direct: Player | None = None,
    attacker: Opponent | None = None,
    game: str = "",
) -> bool {
    hurt = False;
    blast_game = game or state.game;
    if splash <= 0 or radius <= 0.0 {
        return hurt;
    }
    for body in [world ->:HasCorpse:->][?:Corpse] {
        if not shootable(body) {
            continue;
        }
        base = body.pos.sub(Vec3(z=body.eye_height));
        gap = Vec3(
            x=max(0.0, abs(origin.x - base.x) - 16.0),
            y=max(0.0, abs(origin.y - base.y) - 16.0),
            z=max(0.0, base.z - 24.0 - origin.z, origin.z - base.z + 8.0),
        );
        reach = gap.length();
        if reach >= radius {
            continue;
        }
        sight = collision.trace_point(origin, base.add(Vec3(z=-12.0)));
        if sight.start_solid or sight.fraction < 1.0 {
            continue;
        }
        damage_corpse(world, body, int(blast_strength(blast_game, splash, radius, reach)));
    }
    actors: list[Player] = [player];
    actors.extend([enemy for enemy in [world ->:HasOpponent:->][?:Opponent] if not enemy.dormant]);
    for actor in actors {
        corpse = (isinstance(actor, Opponent) and gibbable_corpse(actor)) or body_struck(actor);
        if actor is direct or (actor.health <= 0 and not corpse) {
            continue;
        }
        height = actor.eye_height if isinstance(actor, Opponent) else collision.eye_height;
        feet = actor.pos.sub(Vec3(z=height));
        center = feet.add(Vec3(z=4.0));
        distance = center.sub(origin).length();
        if blast_game == "q3" {
            width = actor.rule.width if isinstance(actor, Opponent) else 15.0;
            gap = Vec3(
                x=max(0.0, abs(origin.x - feet.x) - width),
                y=max(0.0, abs(origin.y - feet.y) - width),
                z=max(0.0, feet.z - 24.0 - origin.z, origin.z - feet.z - 32.0),
            );
            distance = gap.length();
        }
        if distance >= radius {
            continue;
        }
        sight = collision.trace_point(origin, center);
        if sight.start_solid or sight.fraction < 1.0 {
            continue;
        }
        strength = blast_strength(blast_game, splash, radius, distance);
        self_hit = (actor is player and not hostile)
            or (hostile and attacker is not None and actor is attacker);
        push = strength;
        if self_hit {
            strength *= 0.5;
            if blast_game != "q3" {
                push = strength;
            }
        }
        if isinstance(actor, Opponent) {
            strength *= actor.rule.blast_scale;
        }
        amount = int(strength);
        if not (corpse and isinstance(actor, Opponent)) {
            away = feet.sub(origin).add(Vec3(z=24.0 if blast_game == "q3" else 0.0));
            knock_back(actor, blast_game, away, float(int(push)), self_hit);
        }
        if isinstance(actor, Opponent) {
            living = actor.health > 0;
            actor.struck = origin.add(Vec3());
            dealt = damage_opponent(
                actor,
                amount,
                player.inventory,
                None if hostile else state,
                attacker=attacker if hostile else player,
                means="splash",
                tally=state if hostile else None,
            );
            hurt = hurt or (living and dealt > 0);
        } else {
            actor spawn Damage(
                amount=amount,
                means="splash",
                source=origin,
                attacker=attacker if hostile else player,
            );
        }
    }
    return hurt;
}

impl missile_knock(projectile: Projectile, victim: Player, game: str) {
    amount = float(projectile.damage);
    if projectile.kick >= 0 {
        amount = float(projectile.kick);
    } elif game == "q2" and projectile.splash > 0 and not projectile.gravity {
        amount = 0.0;
    }
    if game in ["q2", "q3"] {
        knock_back(victim, game, projectile.velocity, amount);
    } else {
        knock_back(victim, game, victim.pos.sub(projectile.pos), amount);
    }
}

impl projectile_blast(
    world: World,
    projectile: Projectile,
    player: Player,
    collision: CollisionMap,
    state: CombatState,
    direct: Player | None = None,
) {
    if projectile.splash <= 0 or projectile.radius <= 0.0 {
        return;
    }
    hurt = blast_actors(
        world,
        projectile.pos,
        projectile.splash,
        projectile.radius,
        projectile.hostile,
        player,
        collision,
        state,
        direct,
        projectile.owner,
        projectile.game,
    );
    if hurt and not projectile.hostile and (projectile.game or state.game) == "q3" {
        state.accuracy_hits += 1;
    }
    state.impacts.append(
        WeaponImpact(origin=projectile.pos, splash=projectile.splash, radius=projectile.radius)
    );
    explode(world, projectile.pos, blast_kind(projectile.game or state.game, projectile.effect));
}

impl death_explosion(
    world: World, enemy: Opponent, player: Player, collision: CollisionMap, state: CombatState
) {
    enemy.pending_explosion = False;
    origin = enemy.pos.sub(Vec3(z=enemy.eye_height - 4.0));
    blast_actors(
        world,
        origin,
        enemy.rule.death_splash,
        enemy.rule.death_radius,
        True,
        player,
        collision,
        state,
        enemy,
    );
    state.impacts.append(
        WeaponImpact(origin=origin, splash=enemy.rule.death_splash, radius=enemy.rule.death_radius)
    );
    kind = blast_kind(state.game, "q2_grenade" if enemy.grounded else "q2_rocket");
    explode(world, origin, kind);
}

impl projectile_beams(
    world: World,
    projectile: Projectile,
    player: Player,
    collision: CollisionMap,
    state: CombatState,
) {
    projectile.beams = [];
    if projectile.hostile {
        if player.health <= 0 {
            return;
        }
        center = player.pos.sub(Vec3(z=collision.eye_height - 4.0));
        if center.sub(projectile.pos).length() > projectile.beam_radius {
            return;
        }
        finish = projectile.pos.add(center.sub(projectile.pos).normalized().scale(2048.0));
        trace = collision.trace_point(projectile.pos, finish);
        if trace.start_solid {
            return;
        }
        projectile.beams.append(projectile.pos.lerp(finish, trace.fraction));
        if actor_fraction(
            projectile.pos, finish, player.pos, collision.eye_height, collision.top_drop
        )
            < trace.fraction
        {
            player spawn Damage(amount=projectile.beam_damage, source=projectile.pos, energy=True);
        }
        return;
    }
    actors = [
        enemy
        for enemy in [world ->:HasOpponent:->][?:Opponent]
        if not enemy.dormant and enemy.health > 0
    ];
    for target in actors {
        center = target.pos.sub(Vec3(z=target.eye_height - 4.0));
        if center.sub(projectile.pos).length() > projectile.beam_radius {
            continue;
        }
        finish = projectile.pos.add(center.sub(projectile.pos).normalized().scale(2048.0));
        trace = collision.trace_point(projectile.pos, finish);
        if trace.start_solid {
            continue;
        }
        projectile.beams.append(projectile.pos.lerp(finish, trace.fraction));
        for victim in actors {
            if opponent_fraction(projectile.pos, finish, victim) < trace.fraction {
                damage_opponent(
                    victim, projectile.beam_damage, player.inventory, state, attacker=player
                );
            }
        }
        if trace.fraction < 1.0 {
            state.impacts.append(
                WeaponImpact(
                    model=trace.model,
                    amount=projectile.beam_damage,
                    origin=projectile.pos.lerp(finish, trace.fraction),
                ),
            );
        }
    }
}

impl projectile_energy_burst(
    world: World,
    projectile: Projectile,
    player: Player,
    collision: CollisionMap,
    state: CombatState,
) {
    if projectile.hostile {
        center = player.pos.sub(Vec3(z=collision.eye_height - 4.0));
        distance = center.sub(projectile.pos).length();
        sight = collision.trace_point(projectile.pos, center);
        if player.health > 0
            and distance < projectile.burst_radius
            and not sight.start_solid
            and sight.fraction >= 1.0
        {
            player spawn Damage(
                amount=int(
                    float(projectile.burst_damage)
                        * (1.0 - math.sqrt(distance / projectile.burst_radius)),
                ),
                means="splash",
                source=projectile.pos,
                energy=True,
            );
        }
        state.impacts.append(
            WeaponImpact(
                origin=projectile.pos,
                splash=projectile.burst_damage,
                radius=projectile.burst_radius,
                energy_burst=True,
            ),
        );
        return;
    }
    for victim in [world ->:HasOpponent:->][?:Opponent] {
        if victim.dormant or victim.health <= 0 {
            continue;
        }
        center = victim.pos.sub(Vec3(z=victim.eye_height - 4.0));
        distance = center.sub(projectile.pos).length();
        if distance >= projectile.burst_radius {
            continue;
        }
        sight = collision.trace_point(projectile.pos, center);
        owner_sight = collision.trace_point(player.pos, center);
        if sight.start_solid
            or sight.fraction < 1.0
            or owner_sight.start_solid
            or owner_sight.fraction < 1.0
        {
            continue;
        }
        amount = int(
            float(projectile.burst_damage) * (1.0 - math.sqrt(distance / projectile.burst_radius))
        );
        damage_opponent(victim, amount, player.inventory, state, attacker=player, means="splash");
    }
    state.impacts.append(
        WeaponImpact(
            origin=projectile.pos,
            splash=projectile.burst_damage,
            radius=projectile.burst_radius,
            energy_burst=True,
        ),
    );
}

impl ProjectileTick.start with World entry {
    self.world = here;
    visit [here ->:HasProjectile:->];
}

impl ProjectileTick.move with Projectile entry {
    shot = here.game or self.state.game;
    if here.base is None {
        here.base = here.pos.add(Vec3());
    }
    world = self.world;
    if world is None or self.dt <= 0.0 {
        return;
    }
    step = min(self.dt, here.remaining);
    here.age += step;
    here.remaining = max(0.0, here.remaining - self.dt);
    if here.phase > 0 {
        here.burst_wait = max(0.0, here.burst_wait - step);
        if here.phase == 1 and here.burst_wait <= 0.000001 {
            projectile_energy_burst(world, here, self.player, self.collision, self.state);
            here.phase = 2;
        }
        if here.remaining <= 0.0 {
            world del --> here;
        }
        return;
    }
    quarry: Player = self.player;
    if here.quarry is not None {
        quarry = here.quarry;
    }
    if here.hostile and here.homing > 0.0 and quarry.health > 0 {
        here.homing_wait = max(0.0, here.homing_wait - step);
        if here.homing_wait <= 0.000001 {
            here.homing_wait = 0.2;
            target = quarry.pos.sub(Vec3(z=12.0));
            here.velocity = target.sub(here.pos).normalized().scale(here.homing);
        }
    }
    if here.lead > 0.0 {
        step += here.lead;
        here.lead = 0.0;
    }
    if here.gravity {
        here.velocity.z -= 800.0 * step;
    }
    finish = here.pos.add(here.velocity.scale(step));
    wall = self.collision.trace_point(here.pos, finish);
    victim: Opponent | None = None;
    body: Corpse | None = None;
    fraction = wall.fraction;
    player_hit = False;
    if here.hostile {
        hit = actor_fraction(
            here.pos, finish, self.player.pos, self.collision.eye_height, self.collision.top_drop
        );
        if (self.player.health > 0 or body_struck(self.player)) and hit < fraction {
            fraction = hit;
            player_hit = True;
        }
        query = world spawn Aim(
            start=here.pos,
            finish=finish,
            height=self.collision.eye_height,
            fraction=fraction,
            ignore=here.owner,
        );
        if query.target is not None and query.fraction < fraction {
            victim = query.target;
            fraction = query.fraction;
            player_hit = False;
        } elif query.corpse is not None and query.fraction < fraction {
            body = query.corpse;
            fraction = query.fraction;
            player_hit = False;
        }
    } else {
        query = world spawn Aim(
            start=here.pos, finish=finish, height=self.collision.eye_height, fraction=wall.fraction
        );
        victim = query.target;
        body = query.corpse;
        fraction = query.fraction;
    }
    if body is not None {
        here.pos = here.pos.lerp(finish, fraction);
        damage_corpse(world, body, here.damage);
        missile_hit_flesh(
            world, shot, here.effect, here.pos, here.velocity.normalized().scale(-1.0)
        );
        projectile_blast(world, here, self.player, self.collision, self.state);
        world del --> here;
        return;
    }
    here.pos = here.pos.lerp(finish, fraction);
    struck: Player | None = self.player if player_hit else victim;
    if struck is not None {
        missile_knock(here, struck, shot);
    }
    if player_hit {
        self.player spawn Damage(
            amount=here.damage,
            source=here.pos.sub(here.velocity.normalized()),
            attacker=here.owner,
            means=Q3_MISSILE_MEANS.get(here.effect, ""),
            energy=shot == "q2" and here.effect in ["q2_bolt", "q2_hyperbolt", "q2_bfg"],
        );
        missile_hit_flesh(
            world, shot, here.effect, here.pos, here.velocity.normalized().scale(-1.0), viewer=True
        );
        projectile_blast(
            world,
            here,
            self.player,
            self.collision,
            self.state,
            self.player if here.damage > 0 else None,
        );
        world del --> here;
        return;
    }
    if victim is not None {
        if not here.hostile and victim.health > 0 and shot == "q3" {
            self.state.accuracy_hits += 1;
        }
        victim.struck = here.pos.add(Vec3());
        damage_opponent(
            victim,
            here.damage,
            self.player.inventory,
            None if here.hostile else self.state,
            attacker=here.owner if here.hostile else self.player,
            means=Q3_MISSILE_MEANS.get(here.effect, ""),
            tally=self.state if here.hostile else None,
        );
        missile_hit_flesh(
            world, shot, here.effect, here.pos, here.velocity.normalized().scale(-1.0)
        );
    } elif wall.fraction < 1.0 and here.gravity and here.remaining > 0.0 and not wall.start_solid {
        arena = shot == "q3";
        here.velocity = here.velocity.sub(
            wall.normal.scale(2.0 * here.velocity.dot(wall.normal))
        ).scale(0.65 if arena else 0.5);
        here.pos = here.pos.add(wall.normal.scale(0.1));
        here.base = here.pos.add(Vec3());
        if wall.normal.z > (0.2 if arena else 0.7) and here.velocity.length() < 40.0 {
            here.velocity = Vec3();
        }
        return;
    } elif wall.fraction >= 1.0 and here.remaining > 0.0 {
        if here.beam_damage > 0 {
            here.beam_wait -= step;
            if here.beam_wait <= 0.000001 {
                projectile_beams(world, here, self.player, self.collision, self.state);
                here.beam_wait = 0.1;
            }
        }
        return;
    }
    if victim is None and wall.fraction < 1.0 {
        surface = self.collision.surface_class(wall);
        if surface >= 2 {
            world del --> here;
            return;
        }
        here.pos = here.pos.add(wall.normal.scale(0.1));
        self.state.impacts.append(
            WeaponImpact(model=wall.model, amount=here.damage, origin=here.pos)
        );
        wall_impact(world, shot, here.effect, here.pos, wall.normal, surface, wall.model);
    } elif victim is None and shot == "q3" {
        wall_impact(world, "q3", here.effect, here.pos, Vec3(z=1.0));
    }
    projectile_blast(world, here, self.player, self.collision, self.state, victim);
    if here.burst_damage > 0 and (victim is not None or wall.fraction < 1.0) {
        here.pos = here.pos.sub(here.velocity.scale(0.1));
        here.velocity = Vec3();
        here.beams = [];
        here.phase = 1;
        here.burst_wait = 0.1;
        here.remaining = 0.5;
    } else {
        world del --> here;
    }
}

impl load_opponent_signals(world: World, bsp: Bsp) {
    for index in range(len(bsp.entities)) {
        if bsp.entities[index].fields.get("classname", "").startswith("monster_") {
            world +>:HasSignal:+> Signal(entities=[index]);
        }
    }
}

impl current_profile(enemy: Opponent) -> AttackProfile {
    ensure_profiles(enemy);
    if enemy.attack_profile >= 0 and enemy.attack_profile < len(enemy.profiles) {
        return enemy.profiles[enemy.attack_profile];
    }
    for profile in enemy.profiles {
        if profile.kind == "ranged" {
            return profile;
        }
    }
    if enemy.profiles {
        return enemy.profiles[0];
    }
    return AttackProfile(damage=enemy.rule.damage);
}

impl melee_reach(enemy: Opponent) -> float {
    ensure_profiles(enemy);
    reach = 0.0;
    for profile in enemy.profiles {
        if profile.kind == "melee" {
            reach = max(reach, profile.reach);
        }
    }
    return reach;
}

impl attack_times(enemy: Opponent) -> list[float] {
    profile = current_profile(enemy);
    if enemy.skill >= 3 and profile.nightmare_times {
        return profile.times + profile.nightmare_times;
    }
    return profile.times;
}

impl attack_duration(enemy: Opponent) -> float {
    return current_profile(enemy).duration + float(enemy.burst_count - 1) * 0.1;
}

impl attack_event_count(enemy: Opponent) -> int {
    return len(attack_times(enemy)) + enemy.burst_count - 1;
}

impl attack_event_time(enemy: Opponent) -> float {
    if enemy.burst_count > 1 {
        return attack_times(enemy)[0] + float(enemy.attack_event) * 0.1;
    }
    return attack_times(enemy)[enemy.attack_event];
}

impl faces_to_attack(enemy: Opponent) -> bool {
    if enemy.game == "q2" {
        return True;
    }
    return enemy.game == "q1" and enemy.kind in Q1_ATTACK_STATE_CHECKS;
}

impl facing_ideal(enemy: Opponent, target: Vec3) -> bool {
    toward = target.sub(enemy.pos);
    if abs(toward.x) < 0.000001 and abs(toward.y) < 0.000001 {
        return True;
    }
    delta = math.degrees(enemy.yaw - math.atan2(toward.y, toward.x)) % 360.0;
    return delta <= 45.0 or delta >= 315.0;
}

impl ready_attack(enemy: Opponent, index: int, target: Vec3) {
    if faces_to_attack(enemy) and not facing_ideal(enemy, target) {
        enemy.readied = index;
        return;
    }
    begin_attack(enemy, index, target);
}

impl draw_burst(enemy: Opponent, profile: AttackProfile) {
    enemy.burst_count = 1;
    if profile.burst_max > 1 and not enemy.attack_melee {
        enemy.shot_random = (enemy.shot_random * 48271) % 2147483647;
        enemy.burst_count = profile.burst_min
            + enemy.shot_random % (profile.burst_max - profile.burst_min + 1);
    }
}

impl begin_attack(enemy: Opponent, index: int, target: Vec3) {
    select_profile(enemy, index);
    profile = enemy.profiles[index];
    enemy.attack_target = target.add(Vec3());
    enemy.attack_clock = 0.0;
    enemy.attack_event = 0;
    draw_burst(enemy, profile);
    enemy.attack_wait = attack_duration(enemy) + attack_pause(enemy, melee=profile.kind == "melee");
    if profile.finished >= 0.0 and not skips_attack_waits(enemy) {
        enemy.attack_wait = max(attack_duration(enemy), profile.finished);
    }
    enemy.attack_flash = attack_duration(enemy);
}

impl attack_pose_at(enemy: Opponent, clock: float) -> float {
    pose = clock * 10.0;
    profile = current_profile(enemy);
    if profile.kind != "melee" and profile.hold_frame >= 0 and pose >= float(profile.hold_frame) {
        pose -= min(float(enemy.burst_count - 1), pose - float(profile.hold_frame));
    }
    return pose;
}

impl attack_pose_time(enemy: Opponent) -> float {
    return attack_pose_at(enemy, enemy.attack_clock);
}

impl attack_clock_at(enemy: Opponent, authored: float) -> float {
    profile = current_profile(enemy);
    if profile.kind != "melee"
        and profile.hold_frame >= 0
        and authored > float(profile.hold_frame) * 0.1 + 0.000001
    {
        return authored + float(enemy.burst_count - 1) * 0.1;
    }
    return authored;
}

impl choose_attack(enemy: Opponent, distance: float, turns: dict[str, int] | None = None) -> int {
    ensure_profiles(enemy);
    close: list[int] = [];
    far: list[int] = [];
    for i in range(len(enemy.profiles)) {
        profile = enemy.profiles[i];
        if profile.dodge_only or profile.kind == "revive" or profile.trigger {
            continue;
        }
        if distance < profile.min_range
            or distance > profile.max_range
            or enemy.skill < profile.min_skill
        {
            continue;
        }
        if profile.kind == "melee" {
            close.append(i);
        } else {
            far.append(i);
        }
    }
    pool = close or far;
    if not pool {
        return -1;
    }
    if len(pool) == 1 {
        return pool[0];
    }
    group = enemy.profiles[pool[0]].rotation;
    in_turn = bool(group);
    for i in pool {
        if enemy.profiles[i].rotation != group {
            in_turn = False;
        }
    }
    if in_turn {
        count = 0;
        if turns is not None {
            count = turns.get(group, 0) % len(pool);
            turns[group] = (count + 1) % len(pool);
        }
        return pool[count];
    }
    total = 0.0;
    for i in pool {
        total += max(0.0, enemy.profiles[i].weight);
    }
    enemy.shot_random = (enemy.shot_random * 48271) % 2147483647;
    roll = float(enemy.shot_random) / 2147483647.0 * total;
    accumulated = 0.0;
    for i in pool {
        accumulated += max(0.0, enemy.profiles[i].weight);
        if roll < accumulated {
            return i;
        }
    }
    return pool[-1];
}

impl rotate_yaw(direction: Vec3, degrees: float) -> Vec3 {
    if degrees == 0.0 {
        return direction;
    }
    angle = degrees * math.pi / 180.0;
    return Vec3(
        x=direction.x * math.cos(angle) - direction.y * math.sin(angle),
        y=direction.x * math.sin(angle) + direction.y * math.cos(angle),
        z=direction.z,
    );
}

impl muzzle_origin(
    enemy: Opponent, profile: AttackProfile, index: int, collision: CollisionMap | None = None
) -> Vec3 {
    if not profile.muzzles {
        return enemy.pos;
    }
    offset = profile.muzzles[index % len(profile.muzzles)];
    origin = enemy.pos.sub(Vec3(z=enemy.eye_height));
    point = origin.add(forward_from(enemy.yaw, 0.0).scale(offset.x)).add(
        right_from(enemy.yaw).scale(offset.y)
    ).add(Vec3(z=offset.z));
    if collision is not None {
        wall = collision.trace_point(origin, point);
        if wall.start_solid {
            return enemy.pos;
        }
        if wall.fraction < 1.0 {
            return origin.lerp(point, max(0.0, wall.fraction - 0.01));
        }
    }
    return point;
}

impl flash_muzzle(enemy: Opponent, profile: AttackProfile, origin: Vec3) {
    if profile.flash.length() > 0.0 {
        enemy.flash_origin = origin.add(Vec3());
        enemy.flash_color = profile.flash;
        enemy.flash_clock = enemy.attack_clock;
    }
}

impl muzzle_flash_age(enemy: Opponent) -> float {
    if enemy.flash_clock < 0.0 or enemy.attack_clock < enemy.flash_clock {
        return -1.0;
    }
    age = enemy.attack_clock - enemy.flash_clock;
    return age if age < MUZZLE_FLASH_TIME else -1.0;
}

impl opponent_aim(
    enemy: Opponent, player: Player, profile: AttackProfile, start: Vec3 | None = None
) -> Vec3 {
    target = enemy.attack_target
        if profile.lock_aim
        else player.pos.sub(player.velocity.scale(profile.aim_lag));
    direction = target.sub(enemy.pos if start is None else start).normalized();
    if profile.aim_spread > 0.0 or profile.aim_vertical > 0.0 {
        side = right_from(math.atan2(direction.y, direction.x));
        up = side.cross(direction).normalized();
        enemy.shot_random = (enemy.shot_random * 48271) % 2147483647;
        horizontal = float(enemy.shot_random) / 2147483647.0 * 2.0 - 1.0;
        enemy.shot_random = (enemy.shot_random * 48271) % 2147483647;
        vertical = float(enemy.shot_random) / 2147483647.0 * 2.0 - 1.0;
        direction = direction.add(side.scale(horizontal * profile.aim_spread)).add(
            up.scale(vertical * profile.aim_vertical)
        ).normalized();
    }
    return direction;
}

impl opponent_shot(
    world: World,
    enemy: Opponent,
    player: Player,
    collision: CollisionMap,
    profile: AttackProfile | None = None,
    yaw_offset: float = 0.0,
    person: Player | None = None,
    tally: CombatState | None = None,
    event: int = 0,
    origin: Vec3 | None = None,
    heading: Vec3 | None = None,
) {
    if profile is None {
        profile = current_profile(enemy);
    }
    if person is None and not isinstance(player, Opponent) {
        person = player;
    }
    start = origin if origin is not None else muzzle_origin(enemy, profile, event, collision);
    flash_muzzle(enemy, profile, start);
    direction = heading
        if heading is not None
        else rotate_yaw(opponent_aim(enemy, player, profile, start), yaw_offset);
    side = right_from(math.atan2(direction.y, direction.x));
    up = side.cross(direction).normalized();
    struck: list[Player] = [];
    totals: list[int] = [];
    for i in range(profile.pellets) {
        if profile.volley and i > 0 {
            start = muzzle_origin(enemy, profile, i, collision);
        }
        shot = direction;
        if profile.spread > 0.0 {
            enemy.shot_random = (enemy.shot_random * 48271) % 2147483647;
            horizontal = float(enemy.shot_random) / 2147483647.0 * 2.0 - 1.0;
            enemy.shot_random = (enemy.shot_random * 48271) % 2147483647;
            vertical = float(enemy.shot_random) / 2147483647.0 * 2.0 - 1.0;
            shot = shot.add(side.scale(horizontal * profile.spread)).add(
                up.scale(
                    vertical
                        * (
                            profile.vertical_spread
                                if profile.vertical_spread >= 0.0
                                else profile.spread
                        ),
                ),
            );
        }
        finish = start.add(shot.normalized().scale(8192.0));
        wall = collision.trace_point(start, finish);
        if profile.rail {
            rail_trail(world, start, start.lerp(finish, wall.fraction));
        }
        hit = line_of_fire(world, enemy, person, start, finish, collision, wall.fraction);
        if hit.actor is not None {
            amount = 6 if enemy.arena else profile.damage;
            found = False;
            for slot in range(len(struck)) {
                if struck[slot] is hit.actor {
                    totals[slot] += amount;
                    found = True;
                }
            }
            if not found {
                struck.append(hit.actor);
                totals.append(amount);
            }
        } elif wall.fraction < 1.0 and not wall.start_solid {
            surface = collision.surface_class(wall);
            if surface < 2 {
                impact_spray(world, start.lerp(finish, wall.fraction), wall.normal);
            }
            wall_impact(
                world,
                enemy.game,
                "railgun"
                    if profile.rail
                    else ("bullet" if profile.pellets == 1 or profile.volley else "shotgun"),
                start.lerp(finish, wall.fraction),
                wall.normal,
                surface,
                wall.model,
            );
        }
    }
    for slot in range(len(struck)) {
        strike(
            struck[slot],
            int(float(totals[slot]) * damage_scale(enemy, "q3" if enemy.arena else "")),
            enemy,
            source=start,
            tally=tally,
        );
    }
}

impl opponent_beam(
    world: World,
    enemy: Opponent,
    player: Player,
    collision: CollisionMap,
    profile: AttackProfile,
    amount: int,
    person: Player | None = None,
    tally: CombatState | None = None,
) {
    if person is None and not isinstance(player, Opponent) {
        person = player;
    }
    origin = enemy.pos.add(Vec3(z=18.0));
    flash_muzzle(enemy, profile, origin);
    height = player.eye_height if isinstance(player, Opponent) else collision.eye_height;
    target = player.pos.sub(Vec3(z=height - 20.0));
    direction = target.sub(origin).normalized();
    finish = origin.add(direction.scale(profile.reach));
    wall = collision.trace_point(origin, finish);
    hit = line_of_fire(world, enemy, person, origin, finish, collision, wall.fraction);
    endpoint = origin.lerp(finish, hit.fraction);
    beam_trail(world, origin, endpoint, profile.beam_kind);
    if hit.actor is not None and amount > 0 {
        strike(hit.actor, amount, enemy, source=origin, tally=tally);
    }
}

impl launch_missile(
    world: World,
    enemy: Opponent,
    direction: Vec3,
    profile: AttackProfile,
    quarry: Player,
    start: Vec3 | None = None,
) {
    velocity = direction.scale(profile.missile_speed);
    if profile.gravity {
        velocity.z = 200.0;
    }
    world +>:HasProjectile:+> Projectile(
        pos=(enemy.pos if start is None else start).add(Vec3()),
        velocity=velocity,
        damage=profile.damage,
        hostile=True,
        effect=profile.missile_effect,
        gravity=profile.gravity,
        splash=profile.splash,
        radius=profile.radius,
        homing=profile.homing,
        homing_wait=0.2 if profile.homing > 0.0 else 0.0,
        beam_damage=profile.beam_damage,
        beam_radius=profile.beam_radius,
        burst_damage=profile.burst_damage,
        burst_radius=profile.burst_radius,
        remaining=2.5 if profile.gravity else 5.0,
        owner=enemy,
        quarry=quarry,
    );
}

impl launch_leap(enemy: Opponent, player: Player, profile: AttackProfile) {
    goal = player.pos.sub(enemy.pos);
    goal.z = 0.0;
    if goal.length() < 0.001 {
        goal = forward_from(enemy.yaw, 0.0);
    }
    lift = profile.leap_lift;
    if profile.leap_lift_random > 0.0 {
        enemy.shot_random = (enemy.shot_random * 48271) % 2147483647;
        lift += float(enemy.shot_random) / 2147483647.0 * profile.leap_lift_random;
    }
    enemy.pos = enemy.pos.add(Vec3(z=1.0));
    enemy.velocity = goal.normalized().scale(profile.leap_speed).add(Vec3(z=lift));
    enemy.grounded = False;
    enemy.leaping = True;
    enemy.route = [];
}

impl event_damage(enemy: Opponent, profile: AttackProfile, index: int) -> int {
    if profile.damages and index < len(profile.damages) {
        return profile.damages[index];
    }
    amount = profile.damage;
    if profile.random_scale > 0.0 {
        total = 0.0;
        for sample in range(3) {
            enemy.shot_random = (enemy.shot_random * 48271) % 2147483647;
            total += float(enemy.shot_random) / 2147483647.0;
        }
        return int(total * profile.random_scale);
    }
    if profile.damage_max > amount {
        enemy.shot_random = (enemy.shot_random * 48271) % 2147483647;
        amount += enemy.shot_random % (profile.damage_max - amount + 1);
    }
    return amount;
}

impl monster_collision(collision: CollisionMap, enemy: Opponent) -> CollisionMap {
    if not enemy.own_hull {
        return collision.for_body(
            enemy.eye_height, 0.0, None, None, "monster" if striding(enemy) else "player"
        );
    }
    rule = enemy.rule;
    return collision.for_body(
        enemy.eye_height,
        0.0,
        Vec3(x=-rule.width, y=-rule.width, z=rule.hull_bottom),
        Vec3(x=rule.width, y=rule.width, z=rule.hull_top),
        "monster" if striding(enemy) else "player",
    );
}

impl striding(enemy: Opponent) -> bool {
    return not enemy.arena and enemy.character is None;
}

impl monster_random(enemy: Opponent) -> float {
    enemy.shot_random = (enemy.shot_random * 48271) % 2147483647;
    return float(enemy.shot_random) / 2147483647.0;
}

impl seed_steps(enemy: Opponent) {
    if enemy.step_random <= 0 {
        enemy.step_random = max(1, (enemy.shot_random * 69621) % 2147483647);
    }
}

impl walk_gait(enemy: Opponent) -> Gait {
    others = enemy.rule.other_walks;
    if enemy.walk_cycle > 0 and enemy.walk_cycle <= len(others) {
        return others[enemy.walk_cycle - 1];
    }
    return enemy.rule.walk;
}

impl walk_frames(enemy: Opponent) -> list[int] {
    if enemy.walk_cycle > 0 and enemy.walk_cycle <= len(enemy.walk_animations) {
        return enemy.walk_animations[enemy.walk_cycle - 1];
    }
    return enemy.walk_animation;
}

impl choose_walk(enemy: Opponent) {
    count = len(enemy.walk_animations);
    enemy.walk_cycle = 0;
    if count > 0 {
        enemy.walk_cycle = min(count, int(monster_random(enemy) * float(count + 1)));
    }
}

impl frame_step(enemy: Opponent) -> float {
    rule = enemy.rule;
    walk = walk_gait(enemy);
    gait = walk if enemy.pose_name == "walk" and walk.steps else rule.run;
    if not gait.steps {
        return rule.speed * 0.1;
    }
    return gait.steps[int(enemy.animation_time) % len(gait.steps)] * rule.step_scale;
}

impl monster_body_key(enemy: Opponent) -> str {
    clip = "m" if striding(enemy) else "p";
    if not enemy.own_hull {
        return clip + str(enemy.eye_height);
    }
    return clip
        + str(enemy.eye_height)
        + ":"
        + str(enemy.rule.width)
        + ":"
        + str(enemy.rule.hull_bottom)
        + ":"
        + str(enemy.rule.hull_top);
}

impl bucket_key(x: int, y: int) -> str {
    return str(x) + ":" + str(y);
}

impl StepField.file(body: Opponent) {
    spot = body.standing();
    key = bucket_key(int(math.floor(spot.x / 64.0)), int(math.floor(spot.y / 64.0)));
    if key not in self.neighbors {
        self.neighbors[key] = [];
    }
    self.neighbors[key].append(body);
    self.widest = max(self.widest, body.rule.width);
}

impl StepField.space(
    opponent: Opponent, foe: Player | None, dist: float, view: CollisionMap
) -> StepSpace {
    rule = opponent.rule;
    mins = Vec3(x=-rule.width, y=-rule.width, z=rule.hull_bottom);
    maxs = Vec3(x=rule.width, y=rule.width, z=rule.hull_top);
    origin = opponent.pos.sub(Vec3(z=opponent.eye_height));
    space = StepSpace(
        collision=view, game=opponent.game, mins=mins, maxs=maxs, liquids=self.liquids
    );
    if not opponent.own_hull {
        box = view.hull_box();
        space.mins = box.mins;
        space.maxs = box.maxs;
    }
    reach = rule.width + self.widest + abs(dist) + 2.0;
    span = int(math.ceil(reach / 64.0));
    x = int(math.floor(opponent.pos.x / 64.0));
    y = int(math.floor(opponent.pos.y / 64.0));
    for dx in range(-span, span + 1) {
        for dy in range(-span, span + 1) {
            key = bucket_key(x + dx, y + dy);
            if key not in self.neighbors {
                continue;
            }
            for other in self.neighbors[key] {
                if other is opponent or not solid_actor(other) {
                    continue;
                }
                space.solids.append(other.solid_box());
            }
        }
    }
    person = self.player;
    if person is not None and person.health > 0 {
        feet = person.pos.sub(Vec3(z=self.player_height));
        space.solids.append(
            AABB(
                mins=feet.add(Vec3(x=-16.0, y=-16.0, z=-24.0)),
                maxs=feet.add(Vec3(x=16.0, y=16.0, z=32.0 - self.player_drop)),
            ),
        );
    }
    if foe is not None {
        space.chasing = opponent.alert > 0.0;
        space.seek_z = foe.pos.z
            - (foe.eye_height if isinstance(foe, Opponent) else self.player_height);
        space.seek_client = not isinstance(foe, Opponent);
    }
    liquids = self.liquids;
    if opponent.game == "q2" and liquids is not None {
        feet = origin.add(Vec3(z=space.mins.z + 1.0));
        if liquids.kind_at(feet) > 0 {
            space.water_level = 1;
            if liquids.kind_at(feet.add(Vec3(z=26.0))) > 0 {
                space.water_level = 2;
                if liquids.kind_at(feet.add(Vec3(z=48.0))) > 0 {
                    space.water_level = 3;
                }
            }
        }
    }
    return space;
}

impl body_stop(field: StepField, opponent: Opponent, start: Vec3, finish: Vec3) -> BodyStop {
    rule = opponent.rule;
    mins = Vec3(x=-rule.width, y=-rule.width, z=rule.hull_bottom);
    maxs = Vec3(x=rule.width, y=rule.width, z=rule.hull_top);
    reach = rule.width + field.widest + 2.0;
    stop = BodyStop();
    for x in range(
        int(math.floor((min(start.x, finish.x) - reach) / 64.0)),
        int(math.floor((max(start.x, finish.x) + reach) / 64.0)) + 1,
    ) {
        for y in range(
            int(math.floor((min(start.y, finish.y) - reach) / 64.0)),
            int(math.floor((max(start.y, finish.y) + reach) / 64.0)) + 1,
        ) {
            key = bucket_key(x, y);
            if key not in field.neighbors {
                continue;
            }
            for other in field.neighbors[key] {
                if other is opponent or not solid_actor(other) {
                    continue;
                }
                solid = other.solid_box();
                fraction = sweep_entry(start, finish, mins, maxs, solid);
                if fraction < stop.fraction {
                    stop.fraction = fraction;
                    stop.other = other;
                    stop.box = solid;
                }
            }
        }
    }
    person = field.player;
    if person is not None and person.health > 0 {
        feet = person.pos.sub(Vec3(z=field.player_height));
        solid = AABB(
            mins=feet.add(Vec3(x=-16.0, y=-16.0, z=-24.0)),
            maxs=feet.add(Vec3(x=16.0, y=16.0, z=32.0 - field.player_drop)),
        );
        fraction = sweep_entry(start, finish, mins, maxs, solid);
        if fraction < stop.fraction {
            stop.fraction = fraction;
            stop.other = person;
            stop.box = solid;
        }
    }
    return stop;
}

impl body_sweep(field: StepField, opponent: Opponent, start: Vec3, finish: Vec3) -> float {
    return body_stop(field, opponent, start, finish).fraction;
}

impl stands_clear(
    enemy: Opponent, collision: CollisionMap, foe: Player | None, field: StepField | None
) -> bool {
    enemy.settle();
    walk = enemy spawn WalkMove(
        space=sequence_space(enemy, collision, foe, 0.0, field), yaw=0.0, dist=0.0
    );
    return walk.moved;
}

impl sequence_space(
    enemy: Opponent,
    collision: CollisionMap,
    foe: Player | None,
    dist: float,
    field: StepField | None,
) -> StepSpace {
    view = monster_collision(collision, enemy);
    if field is not None {
        return field.space(enemy, foe, dist, view);
    }
    lone = StepField(player_height=collision.eye_height, player_drop=collision.top_drop);
    if isinstance(foe, Opponent) {
        lone.file(foe);
    } elif foe is not None {
        lone.player = foe;
    }
    return lone.space(enemy, foe, dist, view);
}

impl frames_begun(enemy: Opponent, count: int, pose: float, reached: float) -> list[int] {
    if pose <= 0.000001 {
        enemy.step_frame = -1;
    }
    begun: list[int] = [];
    for frame in range(max(enemy.step_frame + 1, int(math.ceil(pose - 0.000001))), count) {
        if float(frame) >= reached {
            break;
        }
        begun.append(frame);
        enemy.step_frame = frame;
    }
    return begun;
}

impl sequence_steps(enemy: Opponent) -> bool {
    if enemy.rule.movement not in ["fly", "swim"] {
        return True;
    }
    return enemy.health > 0 and not (enemy.rule.movement == "swim" and enemy.water_depth < 2);
}

impl sequence_step(
    enemy: Opponent,
    collision: CollisionMap,
    yaw: float,
    dist: float,
    seconds: float,
    foe: Player | None = None,
    field: StepField | None = None,
    still: bool = False,
) -> bool {
    if (dist == 0.0 and not still) or not sequence_steps(enemy) {
        return False;
    }
    enemy.settle();
    start = enemy.pos;
    walk = enemy spawn WalkMove(
        space=sequence_space(enemy, collision, foe, dist, field), yaw=yaw, dist=dist
    );
    enemy.stride(start, seconds);
    return walk.moved;
}

impl pain_stagger(
    enemy: Opponent,
    collision: CollisionMap,
    dt: float,
    blocker: Player | None = None,
    field: StepField | None = None,
) {
    if enemy.pain_wait <= 0.0 or enemy.health <= 0 {
        return;
    }
    sequence = enemy.rule.knockdown if enemy.pain_down else pain_sequence(enemy);
    if sequence is None {
        return;
    }
    elapsed = pain_length(enemy) - enemy.pain_wait;
    pose = pain_pose_at(enemy, elapsed);
    reached = pain_pose_at(enemy, elapsed + min(dt, enemy.pain_wait));
    rise = float(sequence.hold_frame + 1);
    if enemy.pain_down
        and sequence.hold_frame >= 0
        and rise >= pose
        and rise < reached
        and not stands_clear(enemy, collision, blocker, field)
    {
        enemy.pain_wait += sequence.hold_time + 0.1;
        enemy.pain_cooldown = max(enemy.pain_cooldown, enemy.pain_wait);
        enemy.attack_wait = max(enemy.attack_wait, enemy.pain_wait);
        return;
    }
    frame_sounds(enemy, sequence.events, pose, reached);
    facing = anglemod(math.degrees(enemy.yaw));
    still = enemy.game == "q2" and enemy.rule.movement in ["fly", "swim"];
    paces = len(sequence.steps);
    for frame in frames_begun(enemy, len(sequence.frames) if still else paces, pose, reached) {
        dist = sequence.steps[frame] * enemy.rule.step_scale if frame < paces else 0.0;
        yaw = enemy.ideal_yaw if enemy.game == "q1" and dist > 0.0 else facing;
        sequence_step(
            enemy, collision, yaw, dist, (float(frame + 1) - pose) * 0.1, blocker, field, still
        );
    }
}

impl death_stride(
    enemy: Opponent, collision: CollisionMap, dt: float, field: StepField | None = None
) {
    sequence = death_sequence(enemy);
    if sequence is None or not sequence.steps or enemy.gibbed or dt <= 0.0 {
        return;
    }
    pose = enemy.animation_time;
    facing = anglemod(math.degrees(enemy.yaw));
    for frame in frames_begun(enemy, len(sequence.steps), pose, pose + dt * 10.0) {
        sequence_step(
            enemy,
            collision,
            facing,
            sequence.steps[frame] * enemy.rule.step_scale,
            (float(frame + 1) - pose) * 0.1,
            None,
            field,
        );
    }
}

impl attack_charge(
    enemy: Opponent,
    player: Player,
    collision: CollisionMap,
    dt: float,
    field: StepField | None = None,
) {
    profile = current_profile(enemy);
    steps = profile.steps;
    if not steps or dt <= 0.0 or dt > 0.05 {
        return;
    }
    clock = enemy.attack_clock;
    for frame in range(len(steps)) {
        begins = attack_clock_at(enemy, float(frame) * 0.1);
        dist = steps[frame] * enemy.rule.step_scale;
        if begins < clock or begins >= clock + dt or dist == 0.0 {
            continue;
        }
        seconds = begins + 0.1 - clock;
        if enemy.game != "q1" {
            sequence_step(
                enemy, collision, anglemod(math.degrees(enemy.yaw)), dist, seconds, player, field
            );
            continue;
        }
        if not sequence_steps(enemy) {
            continue;
        }
        enemy.settle();
        start = enemy.pos;
        origin = enemy.pos.sub(Vec3(z=enemy.eye_height));
        target = player.pos.sub(
            Vec3(z=player.eye_height if isinstance(player, Opponent) else collision.eye_height)
        );
        space = sequence_space(enemy, collision, player, dist, field);
        side = profile.sides[frame] if frame < len(profile.sides) else 0.0;
        if side != 0.0 {
            left = Vec3(x=-math.sin(enemy.yaw), y=math.cos(enemy.yaw));
            enemy spawn WalkMove(
                space=space, yaw=vectoyaw(target.add(left.scale(side)).sub(origin)), dist=dist
            );
        } else {
            seed_steps(enemy);
            enemy.ideal_yaw = vectoyaw(target.sub(origin));
            enemy spawn MoveToGoal(
                space=space,
                dist=dist,
                goal=target,
                near=player.solid_box()
                    if isinstance(player, Opponent)
                    else AABB(
                        mins=target.add(Vec3(x=-16.0, y=-16.0, z=-24.0)),
                        maxs=target.add(Vec3(x=16.0, y=16.0, z=32.0 - collision.top_drop)),
                    ),
            );
        }
        enemy.stride(start, seconds);
    }
}

impl advance_attack_segment(
    world: World,
    enemy: Opponent,
    player: Player,
    collision: CollisionMap,
    dt: float,
    person: Player | None = None,
    tally: CombatState | None = None,
    field: StepField | None = None,
) {
    if enemy.attack_clock < 0.0 or enemy.health <= 0 or enemy.dormant {
        return;
    }
    profile = current_profile(enemy);
    attack_charge(enemy, player, collision, dt, field);
    speaker = profile_speaker(enemy);
    if speaker is not None and dt > 0.0 {
        speaker.origin = enemy.pos.add(Vec3());
        for at in profile.sound_times {
            if (enemy.attack_clock + 0.000001 < at and enemy.attack_clock + dt + 0.000001 >= at)
                or (at == 0.0 and enemy.attack_clock == 0.0)
            {
                cue = speaker;
                other = speaker_for(enemy, profile.alternate_sound);
                if other is not None
                    and float((enemy.shot_random * 69621) % 2147483647) / 2147483647.0 > 0.5
                {
                    cue = other;
                    cue.origin = enemy.pos.add(Vec3());
                }
                cue.requests += 1;
            }
        }
    }
    extra = speaker_for(enemy, profile.extra_sound);
    if extra is not None and dt > 0.0 {
        extra.origin = enemy.pos.add(Vec3());
        for at in profile.extra_sound_times {
            if (enemy.attack_clock + 0.000001 < at and enemy.attack_clock + dt + 0.000001 >= at)
                or (at == 0.0 and enemy.attack_clock == 0.0)
            {
                extra.requests += 1;
            }
        }
    }
    enemy.attack_clock += dt;
    while enemy.attack_event < attack_event_count(enemy)
        and attack_event_time(enemy) <= enemy.attack_clock + 0.000001
    {
        enemy.attack_event += 1;
        event_index = enemy.attack_event - 1;
        if enemy.burst_count > 1 and event_index > 0 and speaker is not None {
            speaker.requests += 1;
        }
        if profile.kind == "revive" {
            if isinstance(player, Opponent) {
                at = profile.times[event_index] if event_index < len(profile.times) else -1.0;
                cable_event(world, enemy, player, profile, at, collision, person);
            }
            continue;
        }
        delta = player.pos.sub(enemy.pos);
        distance = delta.length();
        sight = collision.trace_point(enemy.pos, player.pos);
        if (player.health <= 0 and not body_struck(player))
            or (
                (not profile.lock_aim or profile.kind == "melee")
                and (sight.start_solid or sight.fraction < 1.0 or distance > profile.max_range)
            )
        {
            continue;
        }
        if profile.kind == "melee" {
            if distance <= profile.reach {
                amount = event_damage(enemy, profile, event_index);
                dealt = strike(
                    player,
                    amount,
                    enemy,
                    source=enemy.pos,
                    tally=tally,
                    kick=0 if enemy.game == "q2" else -1,
                );
                if dealt > 0 {
                    request_sound(enemy, profile.hit_sound);
                }
                if dealt > 0 and profile.knockback != 0.0 {
                    player.velocity = player.velocity.add(
                        delta.normalized().scale(profile.knockback)
                    );
                    if player.velocity.z > 0.0 {
                        player.grounded = False;
                    }
                }
            }
        } elif profile.kind == "leap" {
            launch_leap(enemy, player, profile);
        } elif profile.kind == "beam" {
            opponent_beam(
                world,
                enemy,
                player,
                collision,
                profile,
                event_damage(enemy, profile, event_index),
                person,
                tally,
            );
        } elif profile.missile_speed > 0.0 {
            start = muzzle_origin(enemy, profile, 0 if profile.volley else event_index, collision);
            flash_muzzle(enemy, profile, start);
            direction = opponent_aim(enemy, player, profile, start);
            if event_index < len(profile.missile_yaw) {
                direction = rotate_yaw(direction, profile.missile_yaw[event_index]);
            }
            count = max(1, profile.missile_count);
            for shot in range(count) {
                aimed = rotate_yaw(direction, (float(shot) - float(count - 1) * 0.5) * 6.0)
                    if count > 1
                    else direction;
                if profile.volley and shot > 0 {
                    start = muzzle_origin(enemy, profile, shot, collision);
                }
                launch_missile(world, enemy, aimed, profile, player, start);
            }
        } else {
            offset = profile.missile_yaw[event_index]
                if event_index < len(profile.missile_yaw)
                else 0.0;
            opponent_shot(
                world, enemy, player, collision, profile, offset, person, tally, event_index
            );
        }
    }
    enemy.attack_flash = max(0.0, attack_duration(enemy) - enemy.attack_clock);
    if enemy.attack_clock >= attack_duration(enemy) {
        enemy.attack_clock = -1.0;
        if profile.chain and monster_random(enemy) < profile.chain_chance {
            for i in range(len(enemy.profiles)) {
                if enemy.profiles[i].name == profile.chain {
                    begin_attack(enemy, i, player.pos);
                    break;
                }
            }
        }
    }
}

impl refires(
    enemy: Opponent, player: Player, collision: CollisionMap, profile: AttackProfile
) -> bool {
    distance = player.pos.sub(enemy.pos).length();
    if profile.repeat_near > 0.0 and distance < profile.repeat_near {
        return True;
    }
    if enemy.skill < profile.repeat_skill or distance < profile.repeat_from {
        return False;
    }
    if not profile.repeat_unseen {
        sight = collision.trace_point(enemy.pos, player.pos);
        valid = distance <= profile.reach
            if profile.kind == "melee"
            else (distance > melee_reach(enemy) and distance >= profile.min_range);
        if not valid or distance > profile.max_range or sight.start_solid or sight.fraction < 1.0 {
            return False;
        }
    }
    return monster_random(enemy) < profile.repeat_chance;
}

impl seek_attack(enemy: Opponent, clock: float) {
    enemy.attack_clock = clock;
    enemy.attack_event = 0;
    while enemy.attack_event < attack_event_count(enemy)
        and attack_event_time(enemy) < clock - 0.000001
    {
        enemy.attack_event += 1;
    }
}

impl advance_attack(
    world: World,
    enemy: Opponent,
    player: Player,
    collision: CollisionMap,
    dt: float,
    person: Player | None = None,
    tally: CombatState | None = None,
    field: StepField | None = None,
) {
    profile = current_profile(enemy);
    if profile.repeat_start < 0.0
        or profile.repeat_end < profile.repeat_start
        or profile.repeat_end > profile.duration + 0.000001
    {
        advance_attack_segment(world, enemy, player, collision, dt, person, tally, field);
        return;
    }
    remaining = dt;
    while remaining > 0.000001 and enemy.attack_clock >= 0.0 {
        boundary = attack_clock_at(enemy, profile.repeat_end);
        final = boundary >= attack_duration(enemy) - 0.000001;
        before = enemy.attack_clock;
        step = remaining;
        crossing = before < boundary - 0.000001 and before + step >= boundary - 0.000001;
        if crossing {
            step = max(0.0, boundary - before);
        }
        advance_attack_segment(world, enemy, player, collision, step, person, tally, field);
        remaining = max(0.0, remaining - step);
        if not crossing
            or enemy.health <= 0
            or player.health <= 0
            or (enemy.attack_clock < 0.0 and not final)
        {
            continue;
        }
        if refires(enemy, player, collision, profile) {
            draw_burst(enemy, profile);
            seek_attack(enemy, attack_clock_at(enemy, profile.repeat_start));
        } elif profile.repeat_skip >= 0.0 {
            seek_attack(enemy, attack_clock_at(enemy, profile.repeat_skip));
        } else {
            continue;
        }
        advance_attack_segment(world, enemy, player, collision, 0.0, person, tally, field);
    }
}

impl pain_pose_time(enemy: Opponent) -> float {
    return pain_pose_at(enemy, pain_length(enemy) - enemy.pain_wait);
}

impl pain_pose_at(enemy: Opponent, seconds: float) -> float {
    elapsed = max(0.0, seconds) * 10.0;
    if enemy.pain_down and enemy.rule.knockdown.hold_frame >= 0 {
        hold_frame = float(enemy.rule.knockdown.hold_frame);
        hold = enemy.rule.knockdown.hold_time * 10.0;
        if elapsed < hold_frame {
            return elapsed;
        }
        if elapsed < hold_frame + hold {
            return hold_frame;
        }
        return elapsed - hold;
    }
    return elapsed;
}

impl KillBox.overlaps(actor: Player, height: float) -> bool {
    other = actor.pos.sub(Vec3(z=height));
    pad = 1.0 if self.game == "q1" else 0.0;
    return abs(other.x - self.origin.x) < 32.0 + pad
        and abs(other.y - self.origin.y) < 32.0 + pad
        and abs(other.z - self.origin.z) < 56.0 + pad;
}

impl KillBox.begin with World entry {
    person = self.bystander;
    if person is not None
        and person is not self.mover
        and person.health > 0
        and self.overlaps(person, self.bystander_height)
    {
        person spawn Damage(
            amount=100000,
            bypass_armor=True,
            bypass_protection=True,
            means="telefrag",
            attacker=self.mover,
        );
        self.victims += 1;
    }
    visit [here ->:HasOpponent:->];
}

impl KillBox.strike with Opponent entry {
    if here is self.mover or here.health <= 0 or here.dormant {
        return;
    }
    if self.game == "q3" and not here.arena {
        return;
    }
    if not self.overlaps(here, here.eye_height) {
        return;
    }
    damage_opponent(
        here,
        100000,
        bypass_armor=True,
        attacker=self.mover,
        means="telefrag",
        tally=self.tally,
        bypass_protection=True,
    );
    self.victims += 1;
}

impl duck_length(enemy: Opponent) -> float {
    rule = enemy.rule;
    extra = max(0, rule.duck_down + 10 - rule.duck_hold);
    return float(len(rule.duck_frames) + extra) / 10.0;
}

impl duck_pose_time(enemy: Opponent) -> float {
    rule = enemy.rule;
    elapsed = max(0.0, duck_length(enemy) - enemy.duck_wait) * 10.0;
    extra = float(max(0, rule.duck_down + 10 - rule.duck_hold));
    hold = float(rule.duck_hold);
    if elapsed < hold {
        return elapsed;
    }
    if elapsed < hold + extra {
        return hold;
    }
    return elapsed - extra;
}

impl crouching(enemy: Opponent) -> bool {
    if enemy.health <= 0 {
        return False;
    }
    if enemy.duck_wait > 0.0 {
        pose = duck_pose_time(enemy);
        return pose >= float(enemy.rule.duck_down) and pose < float(enemy.rule.duck_up);
    }
    if enemy.attack_clock >= 0.0 and enemy.attack_profile >= 0 {
        profile = current_profile(enemy);
        return profile.crouch_start >= 0.0
            and enemy.attack_clock >= profile.crouch_start
            and enemy.attack_clock < attack_clock_at(enemy, profile.crouch_end);
    }
    return False;
}

impl Dodge.duck with Opponent entry {
    rule = here.rule;
    if not rule.duck_frames or not here.duck_animation or here.health <= 0 or here.pain_down {
        return;
    }
    if self.roll > 0.25 {
        return;
    }
    if here.alert <= 0.0 and here.foe is None {
        here.last_seen = self.shooter.pos.add(Vec3());
        here.last_seen_height = 22.0;
        here.alert = 8.0;
    }
    here.pain_wait = 0.0;
    here.leaping = False;
    here.attack_flash = 0.0;
    here.attack_clock = -1.0;
    here.attack_profile = -1;
    ensure_profiles(here);
    crouch = -1;
    for i in range(len(here.profiles)) {
        if here.profiles[i].dodge_only {
            crouch = i;
        }
    }
    threshold = 0.33 if here.skill == 1 else 0.66;
    if crouch >= 0 and here.skill >= 1 and self.choice <= threshold {
        here.duck_wait = 0.0;
        begin_attack(here, crouch, self.shooter.pos);
    } else {
        here.duck_wait = duck_length(here);
        world = self.world;
        if rule.duck_grenade and here.skill >= 2 and self.grenade_roll > 0.5 and world is not None {
            for profile in here.profiles {
                if profile.name == rule.duck_grenade {
                    ahead = Vec3(x=math.cos(here.yaw), y=math.sin(here.yaw));
                    launch_missile(
                        world, here, ahead, profile, self.shooter, muzzle_origin(here, profile, 0)
                    );
                }
            }
        }
    }
    self.ducked = True;
}

impl check_dodge(
    world: World, player: Player, direction: Vec3, collision: CollisionMap, state: CombatState
) -> Opponent | None {
    finish = player.pos.add(direction.scale(8192.0));
    wall = collision.trace_point(player.pos, finish);
    query = world spawn Aim(
        start=player.pos, finish=finish, height=collision.eye_height, fraction=wall.fraction
    );
    target = query.target;
    if target is None or target.health <= 0 or target.arena {
        return None;
    }
    if target.skill == 0 and state.random() * 0.5 + 0.5 > 0.25 {
        return None;
    }
    toward = player.pos.sub(target.pos);
    toward.z = 0.0;
    if toward.length() < 0.000001 {
        return None;
    }
    facing = Vec3(x=math.cos(target.yaw), y=math.sin(target.yaw));
    if facing.dot(toward.normalized()) <= 0.3 {
        return None;
    }
    target spawn Dodge(
        shooter=player,
        roll=state.random() * 0.5 + 0.5,
        choice=state.random() * 0.5 + 0.5,
        grenade_roll=state.random() * 0.5 + 0.5,
        world=world,
    );
    return target;
}

impl CombatTick.nearby(pos: Vec3) -> list[Opponent] {
    result: list[Opponent] = [];
    x = int(math.floor(pos.x / 64.0));
    y = int(math.floor(pos.y / 64.0));
    for dx in [-1, 0, 1] {
        for dy in [-1, 0, 1] {
            key = bucket_key(x + dx, y + dy);
            if key in self.field.neighbors {
                result.extend(self.field.neighbors[key]);
            }
        }
    }
    return result;
}

impl CombatTick.stride_heading(opponent: Opponent) -> Vec3 {
    if opponent.rule.movement == "none" {
        return Vec3();
    }
    if opponent.patrol_goal is None {
        if opponent.alert <= 0.0 {
            return Vec3();
        }
        if opponent.game == "q2" and not opponent.sighted {
            gap = opponent.last_seen.sub(Vec3(z=opponent.last_seen_height)).sub(
                opponent.standing().sub(Vec3(z=opponent.eye_height))
            );
            if gap.length() < 64.0 {
                return Vec3();
            }
        }
    }
    yaw = math.radians(opponent.ideal_yaw);
    return Vec3(x=math.cos(yaw), y=math.sin(yaw));
}

impl CombatTick.stride_frame(
    opponent: Opponent, foe: Player, patient: Opponent | None, view: CollisionMap
) {
    opponent.settle();
    if opponent.readied >= 0 {
        return;
    }
    seed_steps(opponent);
    start = opponent.pos;
    lift = Vec3(z=opponent.eye_height);
    origin = opponent.pos.sub(lift);
    dist = frame_step(opponent);
    if opponent.sliding and opponent.rule.slide_step > 0.0 {
        dist = opponent.rule.slide_step;
    }
    space = self.field.space(opponent, foe, dist, view);
    foe_height = foe.eye_height if isinstance(foe, Opponent) else self.collision.eye_height;
    target = foe.pos.sub(Vec3(z=foe_height));
    near = foe.solid_box()
        if isinstance(foe, Opponent)
        else AABB(
            mins=target.add(Vec3(x=-16.0, y=-16.0, z=-24.0)),
            maxs=target.add(Vec3(x=16.0, y=16.0, z=32.0 - self.collision.top_drop)),
        );
    patrol = opponent.patrol_goal;
    if patrol is not None {
        corner = patrol.sub(lift);
        aimed = opponent.walk_goal;
        if aimed is None or aimed.x != patrol.x or aimed.y != patrol.y or aimed.z != patrol.z {
            opponent.ideal_yaw = vectoyaw(corner.sub(origin));
            opponent.walk_goal = patrol;
        }
        space.seek_z = corner.z;
        space.seek_client = False;
        opponent spawn MoveToGoal(
            space=space, dist=dist, goal=corner, near=near if opponent.alert > 0.0 else None
        );
    } else {
        opponent.walk_goal = None;
        if opponent.sliding {
            opponent spawn SlideMove(space=space, yaw=vectoyaw(target.sub(origin)), dist=dist);
        } elif opponent.game == "q2"
            and patient is None
            and opponent.sighted
            and not opponent.pursuing
        {
            self.pursue(opponent, target, dist, space, near);
        } else {
            goal = target;
            if opponent.game != "q1" and not opponent.pursuing {
                goal = opponent.last_seen.sub(Vec3(z=opponent.last_seen_height));
                space.seek_z = goal.z;
                space.seek_client = False;
                if opponent.game == "q2" {
                    near = AABB(
                        mins=goal.sub(Vec3(x=8.0, y=8.0, z=8.0)),
                        maxs=goal.add(Vec3(x=8.0, y=8.0, z=8.0)),
                    );
                }
            }
            opponent spawn MoveToGoal(space=space, dist=dist, goal=goal, near=near);
            if opponent.pursuing {
                opponent.lost_sight = False;
                opponent.searching = True;
                opponent.search_left = 25.0;
            }
        }
    }
    opponent.stride(
        start, (1.0 - (opponent.animation_time - math.floor(opponent.animation_time))) * 0.1
    );
}

impl CombatTick.pursue(
    opponent: Opponent, target: Vec3, dist: float, space: StepSpace, near: AABB
) {
    world = self.world;
    if world is None {
        return;
    }
    if opponent.searching and opponent.search_left <= 0.0 {
        opponent spawn MoveToGoal(space=space, dist=dist, goal=target, near=near);
        opponent.searching = False;
        return;
    }
    lift = Vec3(z=opponent.last_seen_height);
    origin = opponent.pos.sub(Vec3(z=opponent.eye_height));
    fresh = False;
    if not opponent.lost_sight {
        opponent.lost_sight = True;
        opponent.pursuit_last_seen = True;
        opponent.pursue_next = False;
        opponent.pursue_temp = False;
        fresh = True;
    }
    if opponent.pursue_next {
        opponent.pursue_next = False;
        opponent.searching = True;
        opponent.search_left = 25.0;
        marker: TrailMark | None = None;
        if opponent.pursue_temp {
            opponent.pursue_temp = False;
            opponent.last_seen = opponent.saved_goal.add(lift);
            fresh = True;
        } elif opponent.pursuit_last_seen {
            opponent.pursuit_last_seen = False;
            marker = first_crumb(world, opponent.trail_stamp, opponent.pos, self.collision);
        } else {
            marker = next_crumb(world, opponent.trail_stamp);
        }
        if marker is not None {
            opponent.last_seen = marker.pos.add(Vec3());
            opponent.trail_stamp = marker.stamp;
            opponent.ideal_yaw = marker.yaw;
            opponent.turn_to = marker.yaw;
            fresh = True;
        }
    }
    goal = opponent.last_seen.sub(lift);
    reach = origin.sub(goal).length();
    if reach <= dist {
        opponent.pursue_next = True;
        dist = reach;
    }
    if fresh {
        rule = opponent.rule;
        view = self.collision.for_body(
            opponent.eye_height,
            0.0,
            Vec3(x=-rule.width, y=-rule.width, z=rule.hull_bottom),
            Vec3(x=rule.width, y=rule.width, z=rule.hull_top),
        )
            if opponent.own_hull
            else self.collision.for_body(opponent.eye_height);
        center = min(
            view.trace(origin, goal).fraction, body_sweep(self.field, opponent, origin, goal)
        );
        if center < 1.0 {
            toward = goal.sub(origin);
            reach = toward.length();
            partway = reach * ((center + 1.0) / 2.0);
            opponent.ideal_yaw = vectoyaw(toward);
            opponent.turn_to = opponent.ideal_yaw;
            yaw = math.radians(opponent.ideal_yaw);
            forward = Vec3(x=math.cos(yaw), y=math.sin(yaw));
            right = Vec3(x=math.sin(yaw), y=-math.cos(yaw));
            left_target = origin.add(forward.scale(partway)).sub(right.scale(16.0));
            left = min(
                view.trace(origin, left_target).fraction,
                body_sweep(self.field, opponent, origin, left_target),
            );
            right_target = origin.add(forward.scale(partway)).add(right.scale(16.0));
            rightward = min(
                view.trace(origin, right_target).fraction,
                body_sweep(self.field, opponent, origin, right_target),
            );
            center = reach * center / partway if partway > 0.0 else 1.0;
            detour: Vec3 | None = None;
            if left >= center and left > rightward {
                detour = left_target
                    if left >= 1.0
                    else origin.add(forward.scale(partway * left * 0.5)).sub(right.scale(16.0));
            } elif rightward >= center and rightward > left {
                detour = right_target
                    if rightward >= 1.0
                    else origin.add(forward.scale(partway * rightward * 0.5)).add(
                        right.scale(16.0)
                    );
            }
            if detour is not None {
                opponent.saved_goal = goal;
                opponent.pursue_temp = True;
                goal = detour;
                opponent.last_seen = detour.add(lift);
                opponent.ideal_yaw = vectoyaw(goal.sub(origin));
                opponent.turn_to = opponent.ideal_yaw;
            }
        }
    }
    space.seek_z = goal.z;
    space.seek_client = False;
    opponent spawn MoveToGoal(space=space, dist=dist, goal=goal, near=near);
}

impl CombatTick.carry(opponent: Opponent, view: CollisionMap) {
    movement = opponent.rule.movement;
    self.bumped = None;
    self.bump_speed = 0.0;
    if movement == "none" {
        opponent.velocity = Vec3();
        return;
    }
    knocked = opponent.velocity.length() > 0.000001;
    carried = opponent.stride_time > 0.0;
    if movement == "walk" {
        opponent.support_wait -= self.dt;
        if knocked
            or (not opponent.grounded and (carried or opponent.rest_serial < 0))
            or (not carried and opponent.support_wait <= 0.0 and rest_disturbed(opponent, view))
        {
            opponent.settle();
            before = opponent.pos.add(Vec3());
            opponent spawn MovePlayer(
                collision=view,
                water_depth=opponent.water_depth,
                current=opponent.water_current,
                dt=self.dt,
                profile=self.walk_profile,
            );
            opponent.support_wait = 0.05;
            opponent.rest_serial = -1;
            if not knocked
                and opponent.velocity.length() <= 0.000001
                and opponent.pos.x == before.x
                and opponent.pos.y == before.y
                and opponent.pos.z == before.z
            {
                opponent.rest_serial = view.revision.serial;
                opponent.rest_pos = opponent.pos.add(Vec3());
            }
            self.stop_at_bodies(opponent, before, view);
            return;
        }
        opponent.advance(self.dt);
        return;
    }
    if movement == "swim" and opponent.water_depth < 2 {
        opponent.settle();
        before = opponent.pos.add(Vec3());
        opponent spawn MovePlayer(collision=view, dt=self.dt);
        self.stop_at_bodies(opponent, before, view);
        return;
    }
    opponent.grounded = False;
    if not knocked or self.dt <= 0.0 or self.dt > 0.05 {
        opponent.advance(self.dt);
        return;
    }
    opponent.settle();
    rise = abs(opponent.velocity.z);
    if rise > 0.0 {
        rub = 2.0 if movement == "fly" else float(opponent.water_depth);
        opponent.velocity.z *= max(0.0, rise - self.dt * max(rise, 100.0) * rub) / rise;
    }
    level = math.sqrt(
        opponent.velocity.x * opponent.velocity.x + opponent.velocity.y * opponent.velocity.y
    );
    if level > 0.0 {
        kept = max(0.0, level - self.dt * max(level, 100.0) * 6.0) / level;
        opponent.velocity.x *= kept;
        opponent.velocity.y *= kept;
    }
    if opponent.velocity.length() <= 0.000001 {
        opponent.velocity = Vec3();
        return;
    }
    before = opponent.pos.add(Vec3());
    moved = slide(view, opponent.pos.sub(Vec3(z=opponent.eye_height)), opponent.velocity, self.dt);
    opponent.velocity = moved.velocity;
    opponent.pos = moved.pos.add(Vec3(z=opponent.eye_height));
    self.stop_at_bodies(opponent, before, view);
}

impl CombatTick.stop_at_bodies(opponent: Opponent, before: Vec3, view: CollisionMap) {
    lift = Vec3(z=opponent.eye_height);
    start = before.sub(lift);
    finish = opponent.pos.sub(lift);
    hit = body_stop(self.field, opponent, start, finish);
    box = hit.box;
    if hit.fraction >= 1.0 or box is None {
        return;
    }
    rule = opponent.rule;
    mins = Vec3(x=-rule.width, y=-rule.width, z=rule.hull_bottom);
    maxs = Vec3(x=rule.width, y=rule.width, z=rule.hull_top);
    normal = sweep_normal(start, finish, mins, maxs, box);
    self.bumped = hit.other;
    self.bump_speed = opponent.velocity.length();
    contact = touching_face(start.lerp(finish, hit.fraction), normal, mins, maxs, box);
    rest = finish.sub(contact);
    rest = rest.sub(normal.scale(rest.dot(normal)));
    if rest.length() > 0.000001 {
        along = view.trace(contact, contact.add(rest)).end;
        contact = contact.lerp(along, body_stop(self.field, opponent, contact, along).fraction);
    }
    opponent.pos = contact.add(lift);
    into = opponent.velocity.dot(normal);
    if into < 0.0 {
        opponent.velocity = opponent.velocity.sub(normal.scale(into));
    }
    opponent.rest_serial = -1;
}

impl CombatTick.tend(medic: Opponent) -> Opponent | None {
    for patient in [medic ->:Mends:->][?:Opponent] {
        if patient.health <= 0 and not patient.gibbed and patient.visual.visible {
            return patient;
        }
        medic del --> patient;
    }
    world = self.world;
    medic.tend_wait -= self.dt;
    if world is None or medic.tend_wait > 0.0 or medic.attack_clock >= 0.0 {
        return None;
    }
    medic.tend_wait = 0.5;
    search = world spawn FindPatient(medic=medic, collision=self.collision);
    found = search.best;
    if found is not None {
        medic +>:Mends:+> found;
    }
    return found;
}

impl CombatTick.clear_shot(shooter: Opponent, target: Player, profile: AttackProfile) -> bool {
    world = self.world;
    if profile.kind == "melee" or world is None {
        return True;
    }
    query = world spawn Aim(
        start=shooter.pos, finish=target.pos, height=self.collision.eye_height, ignore=shooter
    );
    return query.target is None or query.target is target;
}

impl CombatTick.run_start(enemy: Opponent, foe: Player) {
    if enemy.attack_wait <= 0.0 {
        self.trigger_start(enemy, foe, "run");
    }
}

impl CombatTick.trigger_start(enemy: Opponent, foe: Player, trigger: str) {
    if enemy.attack_clock >= 0.0
        or enemy.readied >= 0
        or not enemy.pursuing
        or foe.health <= 0
        or enemy.character is not None
    {
        return;
    }
    height = foe.eye_height if isinstance(foe, Opponent) else self.collision.eye_height;
    distance = foe.pos.sub(enemy.pos).length();
    rise = (foe.pos.z - height) - (enemy.pos.z - enemy.eye_height);
    ensure_profiles(enemy);
    for i in range(len(enemy.profiles)) {
        profile = enemy.profiles[i];
        if profile.trigger != trigger
            or enemy.skill < profile.min_skill
            or distance < profile.min_range
            or distance > profile.max_range
            or (profile.max_rise >= 0.0 and abs(rise) > profile.max_rise)
        {
            continue;
        }
        if profile.trigger_chance < 1.0 and monster_random(enemy) >= profile.trigger_chance {
            continue;
        }
        begin_attack(enemy, i, foe.pos);
        return;
    }
}

impl CombatTick.select_foe(bot: Opponent) -> Player {
    mind = bot.character;
    memory = bot.bot_state;
    hurt = bot.health < memory.last_health;
    memory.last_health = bot.health;
    current = bot.foe;
    kept: Player | None = None;
    if current is not None
        and current.health > 0
        and not (isinstance(current, Opponent) and current.dormant)
    {
        if bot.alert > 0.0 or memory.battle != "" or self.sees(bot, current) {
            kept = current;
        }
    }
    candidates: list[Player] = [];
    if self.player.health > 0 {
        candidates.append(self.player);
    }
    if self.world is not None {
        for other in [self.world ->:HasOpponent:->][?:Opponent] {
            if other is not bot and other.arena and other.health > 0 and not other.dormant {
                candidates.append(other);
            }
        }
    }
    reach = 900.0 + mind.alertness * 4000.0 if mind is not None else 1500.0;
    best: Player | None = None;
    best_distance = kept.pos.sub(bot.pos).length() if kept is not None else 100000.0;
    for candidate in candidates {
        if candidate is kept {
            continue;
        }
        distance = candidate.pos.sub(bot.pos).length();
        if distance >= best_distance or distance > reach {
            continue;
        }
        if mind is not None {
            firing = candidate.attack_flash > 0.0
                if isinstance(candidate, Opponent)
                else self.state.flash > 0.0;
            view = enemy_view(distance, kept is None and (hurt or firing));
            toward = candidate.pos.sub(bot.pos);
            bearing = math.atan2(toward.y, toward.x);
            off = abs(math.atan2(math.sin(bearing - bot.yaw), math.cos(bearing - bot.yaw)));
            if off > math.radians(view) * 0.5 {
                continue;
            }
        }
        if not self.sees(bot, candidate) {
            continue;
        }
        best = candidate;
        best_distance = distance;
    }
    if best is not None {
        bot.foe = best;
        return best;
    }
    bot.foe = kept;
    return kept if kept is not None else self.player;
}

impl CombatTick.other_bodies(bot: Opponent) -> list[Vec3] {
    bodies = [
        other.pos.sub(Vec3(z=other.eye_height))
        for other in self.nearby(bot.pos)
        if other is not bot and other.arena and other.health > 0
    ];
    if self.player.health > 0 {
        bodies.append(self.player.pos.sub(Vec3(z=self.collision.eye_height)));
    }
    return bodies;
}

impl CombatTick.sees(bot: Opponent, other: Player) -> bool {
    height = other.eye_height if isinstance(other, Opponent) else self.collision.eye_height;
    return entity_visible(self.collision, bot.pos, other.pos.sub(Vec3(z=height)));
}

impl CombatTick.pose_body(bot: Opponent, rig: PlayerRig, wish: Vec3) {
    switching = "";
    if bot.character is not None and bot.health > 0 {
        if bot.weapon_change < 0.2 {
            switching = "drop";
        } elif bot.weapon_change < WEAPON_SWITCH_TIME {
            switching = "raise";
        }
    }
    hurt = rig.hurt;
    rig.hurt = False;
    pose = rig spawn PoseRig(
        dt=self.dt,
        grounded=bot.grounded,
        velocity=bot.velocity,
        wish=wish,
        yaw=bot.yaw,
        pitch=bot.pitch,
        water_depth=bot.water_depth,
        crouched=bot.crouched,
        alive=bot.health > 0,
        health=bot.health,
        hurt=hurt,
        switching=switching,
        ready=bot.weapon_wait <= 0.0,
        shots=rig.shots,
        haste=empowered(bot, "haste"),
        gesture=bot.bot_state.gesture,
    );
    bot.bot_state.gesture = False;
    for cue in pose.sounds {
        request_sound(bot, rig_sound(rig, cue));
    }
}

impl CombatTick.begin with World entry {
    self.world = here;
    if not self.state.navmesh_checked {
        self.state.navmesh_checked = True;
        meshes = [here ->:HasNavMesh:->][?:NavMesh];
        if meshes {
            self.state.navmesh = meshes[0];
        }
    }
    self.navmesh = self.state.navmesh;
    for enemy in [here ->:HasOpponent:->][?:Opponent] {
        if enemy.health <= 0 or enemy.dormant or enemy.alert <= 0.0 {
            if enemy.route_search is not None {
                enemy.route_search.cancelled = True;
                enemy.route_search = None;
            }
            if enemy.dormant or (enemy.health <= 0 and not solid_actor(enemy)) {
                continue;
            }
        }
        self.field.file(enemy);
    }
    self.field.player = self.player;
    self.field.player_height = self.collision.eye_height;
    self.field.player_drop = self.collision.top_drop;
    self.field.liquids = self.liquids;
    self.state.route_credit = min(1.0, self.state.route_credit + max(0.0, self.dt) * 8.0);
    self.state.navigation.network.refresh(self.collision);
    if self.active {
        self.state.navigation.advance();
    }
    here spawn ParticleTick(dt=self.dt);
    here spawn CorpseTick(dt=self.dt);
    self.state.cooldown = max(0.0, self.state.cooldown - self.dt);
    self.state.noise = max(0.0, self.state.noise - self.dt);
    self.state.sight_wait = max(0.0, self.state.sight_wait - self.dt);
    self.state.flash = max(0.0, self.state.flash - self.dt);
    self.state.hit_flash = max(0.0, self.state.hit_flash - self.dt);
    if self.active {
        visit [here ->:HasOpponent:->];
    }
}

impl CombatTick.think with Opponent entry {
    if here.rule.script {
        return;
    }
    if here.rule.inert {
        if here.pending_explosion and self.world is not None {
            death_explosion(self.world, here, self.player, self.collision, self.state);
        }
        return;
    }
    ensure_profiles(here);
    if here.rule.decoration {
        if here.activation.pending > 0 {
            here.activation.pending = 0;
            here.visual.visible = False;
        }
        if here.idle_animation {
            here.animation_time += self.dt * 4.0;
            index = int(here.animation_time) % len(here.idle_animation);
            here.visual.first = here.idle_animation[index];
            here.visual.second = here.idle_animation[(index + 1) % len(here.idle_animation)];
            here.visual.blend = here.animation_time - float(int(here.animation_time));
        }
        return;
    }
    if here.health > 0 and here.activation.pending > 0 {
        here.activation.pending = 0;
        if here.dormant and here.spawn_wait < 0.0 {
            here.spawn_wait = 0.1;
        }
        here.last_seen = self.player.pos;
        here.last_seen_height = self.collision.eye_height;
        here.alert = 8.0;
        here.decision_wait = 0.0;
    }
    if here.dormant {
        if here.spawn_wait < 0.0 {
            return;
        }
        here.spawn_wait = max(0.0, here.spawn_wait - self.dt);
        if here.spawn_wait > 0.0 {
            return;
        }
        here.dormant = False;
        here.pos = here.pos.add(Vec3(z=1.0));
        here.visual.visible = here.health > 0;
        separation = here.pos.sub(self.player.pos);
        if abs(separation.x) < 32.0 and abs(separation.y) < 32.0 and abs(separation.z) < 56.0 {
            self.player spawn Damage(amount=100000, bypass_armor=True, bypass_protection=True);
        }
    }
    body_key = monster_body_key(here);
    if here.crouched and here.character is not None {
        body_key += ":duck";
        if body_key not in self.bodies {
            self.bodies[body_key] = self.collision.for_body(
                here.eye_height, self.bot_profile.duck_top_drop
            );
        }
    }
    if body_key not in self.bodies {
        self.bodies[body_key] = monster_collision(self.collision, here);
    }
    self.body_collision = self.bodies[body_key];
    body_collision = self.bodies[body_key];
    if here.pending_explosion and self.world is not None {
        death_explosion(self.world, here, self.player, self.collision, self.state);
    }
    if here.health <= 0 {
        dropped = here.weapon_visual;
        if dropped is not None {
            dropped.visible = False;
        }
        corpse = here.visual;
        if isinstance(corpse, PlayerRig) {
            if corpse.alive and self.world is not None and not in_void(here) {
                toss_items(self.world, here, here.shown_weapon, self.collision, here.eye_height);
            }
            self.pose_body(here, corpse, Vec3());
        }
        gibs = here.gib_rule;
        if here.pending_gibs >= 0 and gibs is not None and self.world is not None {
            throw_gibs(
                self.world,
                here,
                gibs,
                here.pos.sub(Vec3(z=here.eye_height)),
                here.pending_gibs,
                here.shot_random,
                here.velocity,
            );
        }
        here.pending_gibs = -1;
        for item in ([here ->:Drops:->][?:Pickup] if drop_due(here) else []) {
            body = here.pos.sub(Vec3(z=here.eye_height));
            floor = self.collision.trace_point(body, body.sub(Vec3(z=128.0)));
            landing = body.lerp(body.sub(Vec3(z=128.0)), floor.fraction);
            item.pos = landing.add(Vec3(z=15.0 if here.game == "q2" else 0.0));
            item.active = True;
            item.released = True;
            item.visual.visible = True;
            area = area_of(here);
            if area is not None {
                move_to_area(item, area);
            }
            here del --> item;
        }
        falling = death_sequence(here);
        played = self.dt * 10.0;
        if falling is not None and not here.gibbed and self.world is not None {
            played = death_events(
                self.world, here, falling, played, self.collision, self.player, self.state
            );
        }
        if striding(here) {
            death_stride(here, self.collision, played * 0.1, self.field);
            here.advance(self.dt);
        }
        here.animation_time += played;
        if here.death_animation {
            index = min(int(here.animation_time), len(here.death_animation) - 1);
            here.visual.first = here.death_animation[index];
            here.visual.second = here.death_animation[min(
                index + 1, len(here.death_animation) - 1
            )];
            here.visual.blend = here.animation_time - float(int(here.animation_time));
        }
        if (here.rule.movement == "fly" or here.arena) and not here.grounded {
            here spawn MovePlayer(
                collision=body_collision,
                wish=Vec3(),
                water_depth=here.water_depth,
                current=here.water_current,
                dt=self.dt,
                profile=self.bot_profile if here.arena else self.walk_profile,
            );
        }
        if here.rule.explodes
            and not here.gibbed
            and here.death_animation
            and here.animation_time >= float(len(here.death_animation)) - 1.0
        {
            burst(here, 0);
        }
        successor = here.successor;
        if successor is not None
            and successor.dormant
            and successor.spawn_wait < 0.0
            and here.animation_time >= float(len(here.death_animation)) - 1.0
        {
            successor.spawn_wait = 0.8;
            successor.pos = here.pos.add(Vec3());
            successor.home = here.pos.add(Vec3());
            toward = self.player.pos.sub(here.pos);
            toward.z = 0.0;
            successor.velocity = toward.normalized().scale(400.0).add(Vec3(z=200.0));
            successor.yaw = math.atan2(toward.y, toward.x);
            successor.last_seen = self.player.pos;
            successor.last_seen_height = self.collision.eye_height;
            successor.alert = 8.0;
        }
        if not here.arena {
            return;
        }
        here.respawn_wait = max(0.0, here.respawn_wait - self.dt);
        if here.respawn_wait > 0.0 {
            return;
        }
        destination = here.home;
        spawn_yaw = here.yaw;
        if self.world is not None {
            avoid = [self.player.pos];
            for other in [self.world ->:HasOpponent:->][?:Opponent] {
                if other is not here and other.health > 0 {
                    avoid.append(other.pos);
                }
            }
            here.shot_random = (here.shot_random * 48271) % 2147483647;
            choice = self.world spawn ChooseSpawn(avoid=avoid, seed=here.shot_random);
            spot = choice.pick();
            if spot is not None {
                destination = spot.pos.add(Vec3(z=here.eye_height + 1.0));
                spawn_yaw = spot.yaw;
            }
        }
        if isinstance(corpse, PlayerRig) and self.world is not None {
            gibs = here.gib_rule;
            leave_corpse(
                self.world,
                here,
                corpse,
                here.remains,
                gibs,
                speaker_for(here, gibs.sound) if gibs is not None else None,
                here.eye_height,
            );
        }
        here.health = here.max_health + 25;
        here.armor = 0;
        here.inventory = Inventory();
        if here.character is not None {
            arm_bot(here);
        }
        here.gibbed = False;
        here.remains = 0;
        here.foe = None;
        here.alert = 0.0;
        here.yaw = spawn_yaw;
        here.pitch = 0.0;
        here.crouched = False;
        here.bot_state = BotState();
        here.pose_name = "";
        here.pos = destination;
        if self.world is not None {
            spawn_effect(self.world, destination.sub(Vec3(z=here.eye_height)));
            self.world spawn KillBox(
                mover=here,
                origin=destination.sub(Vec3(z=here.eye_height)),
                game="q3",
                bystander=self.player,
                bystander_height=self.collision.eye_height,
                tally=self.state,
            );
        }
        here.route = [];
        here.route_areas = [];
        here.route_wait = 0.0;
        here.velocity = Vec3();
        here.visual.visible = True;
        if isinstance(corpse, PlayerRig) {
            reset_rig(corpse, math.degrees(spawn_yaw));
        }
        here.attack_wait = 1.0;
        here.attack_profile = -1;
        here.leaping = False;
        here.pain_down = False;
        here.pain_wait = 0.0;
    }
    foe: Player = self.player;
    if here.arena {
        if here.foe_wait < 0.0 {
            here.foe_wait = max(0.0, here.decision_wait);
        }
        here.foe_wait -= self.dt;
        current = here.foe;
        if here.foe_wait <= 0.0 or (current is not None and current.health <= 0) {
            here.foe_wait = 0.1;
            foe = self.select_foe(here);
        } elif current is not None {
            foe = current;
        }
    } elif here.foe is not None {
        rival = here.foe;
        if rival.health > 0 and not (isinstance(rival, Opponent) and rival.dormant) {
            foe = rival;
        } else {
            here.foe = None;
            if here.resume_hunt {
                here.last_seen = self.player.pos.add(Vec3());
                here.last_seen_height = self.collision.eye_height;
                here.alert = 8.0;
            } else {
                here.alert = 0.0;
            }
            here.resume_hunt = False;
        }
    }
    patient: Opponent | None = None;
    if here.rule.medic and here.health > 0 {
        patient = self.tend(here);
        if patient is not None {
            foe = patient;
            here.alert = max(here.alert, 3.0);
        }
    }
    bereft = foe.health <= 0
        and foe is not patient
        and not here.arena
        and not (here.alert > 0.0 and brutal_toward(here, foe));
    if bereft and (here.alert > 0.0 or here.readied >= 0) {
        here.alert = 0.0;
        here.pursuing = False;
        here.sighted = False;
        here.readied = -1;
        here.steering = Vec3();
    }
    if here.alert > 0.0 and not here.holding {
        here.patrol_goal = None;
    }
    foe_height = foe.eye_height if isinstance(foe, Opponent) else self.collision.eye_height;
    delta = foe.pos.sub(here.pos);
    distance = delta.length();
    pain_stagger(here, self.collision, self.dt, foe, self.field);
    here.pain_wait = max(0.0, here.pain_wait - self.dt);
    here.duck_wait = max(0.0, here.duck_wait - self.dt);
    if here.pain_wait <= 0.0 and here.pain_down {
        here.pain_down = False;
        here.pain_variant = 0;
    }
    here.pain_cooldown = max(0.0, here.pain_cooldown - self.dt);
    here.pain_rested = 0.0 if here.pain_cooldown > 0.0 else min(1000.0, here.pain_rested + self.dt);
    here.attack_wait = max(0.0, here.attack_wait - self.dt);
    here.attack_flash = max(0.0, here.attack_flash - self.dt);
    here.alert = max(0.0, here.alert - self.dt);
    here.route_wait = max(0.0, here.route_wait - self.dt);
    here.search_left = max(0.0, here.search_left - self.dt);
    if here.alert <= 0.0 and here.rule.idle_sound {
        here.idle_wait -= self.dt;
        if here.idle_wait <= 0.0 {
            if here.idle_wait > -1.0 {
                request_sound(here, here.rule.idle_sound);
            }
            here.shot_random = (here.shot_random * 48271) % 2147483647;
            here.idle_wait = 15.0 * (1.0 + float(here.shot_random) / 2147483647.0);
        }
    }
    here.decision_wait -= self.dt;
    if here.decision_wait <= 0.0 and self.decisions < 8 {
        self.decisions += 1;
        here.decision_wait = 0.1;
        here.pursuing = False;
        was_alert = here.alert > 0.0;
        if distance < 1500.0 {
            sight = self.collision.trace_point(here.pos, foe.pos);
            here.pursuing = not sight.start_solid
                and sight.fraction == 1.0
                and not here.rule.passive
                and not bereft;
            if here.pursuing and not was_alert and not here.arena {
                here.pursuing = notices(here, foe.pos, distance, self.state.noise > 0.0);
            }
            if not here.pursuing and not was_alert and not here.arena and not here.ambush {
                if here.game == "q2"
                    and self.state.noise > 0.0
                    and distance < 1000.0
                    and here.heard
                {
                    here.last_seen = foe.pos;
                    here.last_seen_height = foe_height;
                    here.alert = 8.0;
                }
                sighter = self.state.sighter;
                if sighter is not None and self.state.sight_wait > 0.0 and sighter is not here {
                    gap = sighter.pos.sub(here.pos).length();
                    glimpse = self.collision.trace_point(here.pos, sighter.pos);
                    if not glimpse.start_solid
                        and glimpse.fraction == 1.0
                        and notices(here, sighter.pos, gap, False)
                    {
                        here.last_seen = foe.pos;
                        here.last_seen_height = foe_height;
                        here.alert = 8.0;
                    }
                }
            }
            if here.pursuing
                and not was_alert
                and empowered(foe, "invisibility")
                and not (here.arena and foe is self.player and self.state.flash > 0.0)
            {
                here.pursuing = False;
            }
            if here.pursuing {
                here.last_seen = foe.pos;
                here.last_seen_height = foe_height;
                here.alert = 8.0;
                if here.game == "q2" and foe is self.player and self.world is not None {
                    here.trail_stamp = trail_clock(self.world);
                }
                if not was_alert and not here.sighted {
                    if here.game == "q1" and not here.arena and not skips_attack_waits(here) {
                        here.attack_wait = max(here.attack_wait, 1.0);
                    }
                    other_sight = bool(here.rule.sight_alternate)
                        and float((here.shot_random * 69621) % 2147483647) / 2147483647.0 >= 0.5;
                    request_sound(
                        here, here.rule.sight_alternate if other_sight else here.rule.sight_sound
                    );
                    if not here.arena {
                        self.state.sighter = here;
                        self.state.sight_wait = 0.1;
                        self.trigger_start(here, foe, "sight");
                    }
                }
                here.sighted = True;
            }
            if here.pursuing
                and not here.holding
                and here.character is None
                and here.attack_wait <= 0.0
                and here.pain_wait <= 0.0
                and here.duck_wait <= 0.0
                and here.attack_clock < 0.0
                and here.readied < 0
                and not here.leaping
            {
                selected = choose_attack(here, distance, self.state.turns);
                if foe.health <= 0 and patient is None and foe.death_overkill > 0 {
                    selected = corpse_attack(here);
                }
                if patient is not None {
                    selected = -1;
                    for i in range(len(here.profiles)) {
                        if here.profiles[i].kind == "revive"
                            and distance <= here.profiles[i].max_range
                        {
                            selected = i;
                        }
                    }
                    if selected >= 0 {
                        ready_attack(here, selected, foe.pos);
                        selected = -1;
                    }
                }
                if selected >= 0
                    and attack_roll(here, distance, here.profiles[selected].kind == "melee")
                    and self.clear_shot(here, foe, here.profiles[selected])
                {
                    ready_attack(here, selected, foe.pos);
                } elif here.rule.slides {
                    if here.game == "q1" {
                        here.sliding = selected >= 0
                            and distance < 500.0
                            and self.clear_shot(here, foe, here.profiles[selected]);
                    } else {
                        here.sliding = monster_random(here) < 0.3;
                    }
                }
            }
        }
        if here.alert <= 0.0 and not here.pursuing {
            here.sighted = False;
        }
        if here.game == "q2"
            and not here.arena
            and here.alert > 0.0
            and here.sighted
            and not here.pursuing
            and foe.health > 0
        {
            here.alert = 8.0;
        }
        if here.game == "q1"
            and not here.arena
            and here.alert > 0.0
            and not here.pursuing
            and foe.health > 0
        {
            here.last_seen = foe.pos.add(Vec3());
            here.last_seen_height = foe_height;
            here.alert = 8.0;
        }
        if not striding(here) {
            if not here.fighting {
                here.steering = Vec3();
            }
            destination = here.arena_goal if here.arena_goal is not None else here.last_seen;
            goal_height = here.eye_height if here.arena_goal is not None else here.last_seen_height;
            if here.grounded
                and here.alert > 0.0
                and here.attack_clock < 0.0
                and here.rule.movement == "walk"
            {
                origin = here.pos.sub(Vec3(z=here.eye_height));
                target = destination.sub(Vec3(z=goal_height));
                if here.route_search is not None {
                    if here.route_search.finish.sub(target).length() > 48.0 {
                        here.route_search.cancelled = True;
                        here.route_search = None;
                    } elif here.route_search.done {
                        here.route = here.route_search.result;
                        here.route_launches = here.route_search.launches;
                        here.route_areas = [];
                        here.route_search = None;
                        here.navigation_needed = False;
                    }
                }
                if here.route_target.sub(target).length() > 48.0 {
                    here.route = [];
                    here.route_areas = [];
                    if here.arena and self.navmesh is not None {
                        here.route_wait = 0.0;
                    }
                }
                while here.route
                    and len(here.route_areas) != len(here.route)
                    and waypoint_reached(here.route[0], origin, False)
                {
                    if here.route_launches and here.route_launches[0].z > 0.0 {
                        here.velocity = here.route_launches[0];
                        here.grounded = False;
                    }
                    here.route.pop(0);
                    if here.route_launches {
                        here.route_launches.pop(0);
                    }
                    if not here.grounded {
                        break;
                    }
                }
                wants_route = not here.route
                    and here.route_search is None
                    and (here.arena_goal is not None or not here.pursuing or here.navigation_needed)
                    and here.route_wait <= 0.0;
                mesh = self.navmesh;
                if wants_route and here.arena and mesh is not None {
                    plan = plan_route(
                        mesh,
                        origin,
                        target,
                        flags=here.bot_state.travel_flags,
                        goal_area=here.bot_state.goal_area,
                        avoid=here.bot_state.avoid_reach,
                        now=here.bot_state.clock,
                        spots=here.bot_state.avoid_spots,
                    );
                    here.route_wait = 0.25 if plan.found else 1.0;
                    if plan.pending {
                        here.route_wait = 0.05;
                    }
                    here.route_target = target;
                    if not plan.found and not plan.pending and here.arena_goal is not None {
                        here.roam_goal = None;
                        here.arena_goal = None;
                        here.arena_goal_wait = 0.0;
                        here.route_wait = 0.1;
                        here.bot_state.move_failed = True;
                    }
                    if plan.found {
                        here.bot_state.route = plan;
                        here.route = plan.points;
                        here.route_launches = plan.launches;
                        here.route_areas = plan.areas;
                        here.navigation_needed = False;
                    }
                } elif wants_route
                    and len(self.state.navigation.jobs) < 8
                    and self.state.route_credit >= 1.0
                {
                    self.state.route_credit -= 1.0;
                    here.route_wait = 1.0;
                    here.route_target = target;
                    here.route_areas = [];
                    if here.route_search is None {
                        here.route_search = RouteSearch(
                            start=origin,
                            finish=target,
                            collision=body_collision,
                            network=self.state.navigation.network,
                            allow_jumps=here.arena,
                        );
                        self.state.navigation.jobs.append(here.route_search);
                    }
                }
                if here.route {
                    destination = here.route[0].add(Vec3(z=here.eye_height));
                }
            }
            goal = destination.sub(here.pos);
            closing = here.pursuing and here.arena_goal is None and len(here.route) <= 1;
            stop = BOT_STANDOFF if closing else (0.0 if here.route else 12.0);
            if here.alert > 0.0
                and not (here.arena and self.navmesh is not None)
                and not here.fighting
                and here.pain_wait <= 0.0
                and here.attack_flash <= 0.0
                and not here.leaping
                and here.rule.movement != "none"
                and goal.length() > stop
            {
                direction = Vec3(x=goal.x, y=goal.y).normalized();
                if self.world is not None {
                    for neighbor in self.nearby(here.pos) {
                        if neighbor == here or neighbor.health <= 0 or neighbor.dormant {
                            continue;
                        }
                        away = here.pos.sub(neighbor.pos);
                        if abs(away.z) < 56.0 {
                            away.z = 0.0;
                            spacing = away.length();
                            if spacing > 0.001 and spacing < 56.0 {
                                direction = direction.add(
                                    away.scale((56.0 - spacing) / (56.0 * spacing))
                                );
                            }
                        }
                    }
                    direction = direction.normalized();
                }
                trusted_leg = bool(here.route) and len(here.route_areas) == len(here.route);
                best = -1.0;
                for angle in (
                    [0.0] if trusted_leg else [0.0, 0.785398, -0.785398, 1.570796, -1.570796]
                ) {
                    candidate = Vec3(
                        x=direction.x * math.cos(angle) - direction.y * math.sin(angle),
                        y=direction.x * math.sin(angle) + direction.y * math.cos(angle),
                    );
                    probe = Trace();
                    if here.grounded and here.rule.movement == "walk" and not trusted_leg {
                        origin = here.pos.sub(Vec3(z=here.eye_height));
                        reachable = walk_edge(
                            body_collision,
                            origin,
                            origin.add(candidate.scale(48.0)),
                            match_height=False,
                        );
                        if reachable is None {
                            if angle == 0.0 and len(here.route_areas) != len(here.route) {
                                here.route = [];
                                here.route_launches = [];
                                here.navigation_needed = True;
                            }
                            continue;
                        }
                    } else {
                        origin = here.pos.sub(Vec3(z=here.eye_height));
                        probe = body_collision.trace(origin, origin.add(candidate.scale(48.0)));
                    }
                    score = probe.fraction + 0.15 * math.cos(angle);
                    if not probe.start_solid and probe.fraction > 0.3 and score > best {
                        best = score;
                        here.steering = candidate;
                        if probe.fraction == 1.0 {
                            break;
                        }
                    }
                }
            }
        }
    }
    mesh = self.navmesh;
    here.bot_state.travel = TravelResult();
    if here.arena
        and mesh is not None
        and not here.fighting
        and here.route
        and len(here.route_areas) == len(here.route)
        and len(here.bot_state.route.points) == len(here.route)
        and here.attack_clock < 0.0
    {
        memory = here.bot_state;
        travel = here spawn FollowRoute(
            mesh=mesh,
            collision=body_collision,
            route=memory.route,
            eye_height=here.eye_height,
            clock=memory.clock,
            view_yaw=memory.yaw,
            view_pitch=memory.pitch,
            dt=self.dt,
            bodies=self.other_bodies(here),
            dice=memory.dice,
            avoid=memory.avoid_reach,
            ducked=here.crouched,
            liquids=self.liquids,
        );
        if travel.result.crouch {
            here.crouched = True;
        }
        memory.travel = travel.result;
        launch = travel.launch;
        if launch is not None {
            here.velocity = launch;
            here.grounded = False;
        }
        if travel.result.failure {
            here.route = [];
            here.route_areas = [];
            here.route_launches = [];
            memory.move_failed = True;
        } else {
            if travel.result.jump and here.grounded {
                here.velocity.z = TRAVEL_JUMP_SPEED;
                here.grounded = False;
            }
            heading = travel.result.direction;
            here.steering = heading.normalized()
                if here.water_depth >= 2
                else Vec3(x=heading.x, y=heading.y).normalized();
        }
    }
    detour = here.bot_state.detour;
    if here.arena and detour is not None and not here.fighting {
        here.steering = detour;
        here.bot_state.travel.speed = 400.0;
    }
    if self.world is not None and here.character is None {
        advance_attack(
            self.world, here, foe, self.collision, self.dt, self.player, self.state, self.field
        );
    }
    if striding(here) {
        if here.attack_clock >= 0.0 or here.readied >= 0 {
            here.sliding = False;
        }
        if here.alert <= 0.0 {
            here.hunted = None;
            here.sliding = False;
            here.lost_sight = False;
            here.searching = False;
        } elif here.hunted is not foe and here.patrol_goal is None {
            aim = foe.pos if here.pursuing else here.last_seen;
            here.ideal_yaw = vectoyaw(aim.sub(here.pos));
            here.hunted = foe;
        }
        here.steering = self.stride_heading(here);
    }
    here.walk_speed = here.rule.speed;
    if here.crouched and here.character is not None {
        here.walk_speed *= 0.25;
    }
    if here.character is not None {
        here.walk_speed *= here.bot_state.travel.speed_scale();
    }
    wish = Vec3()
        if here.pain_wait > 0.0
            or here.duck_wait > 0.0
            or (here.attack_flash > 0.0 and here.character is None)
            or here.readied >= 0
            or here.leaping
            or (
                here.arena
                and not here.grounded
                and here.water_depth < 2
                and here.velocity.z > 100.0
                and not here.bot_state.travel.air_control
            )
        else here.steering;
    facing = here.patrol_goal;
    if facing is None and here.alert > 0.0 {
        facing = here.last_seen;
    }
    if here.readied >= 0 {
        facing = foe.pos;
    }
    if facing is not None
        and not here.fighting
        and here.character is None
        and here.pain_wait <= 0.0
        and not (striding(here) and wish.length() > 0.0)
    {
        goal = facing.sub(here.pos);
        if abs(goal.x) > 0.000001 or abs(goal.y) > 0.000001 {
            here.yaw = change_yaw(
                here.yaw, math.atan2(goal.y, goal.x), here.rule.yaw_speed * self.dt * 10.0
            );
        }
    }
    if here.readied >= 0 {
        if here.readied >= len(here.profiles) {
            here.readied = -1;
        } elif here.pain_wait <= 0.0
            and here.duck_wait <= 0.0
            and here.attack_clock < 0.0
            and facing_ideal(here, foe.pos)
        {
            held_attack = here.readied;
            here.readied = -1;
            begin_attack(here, held_attack, foe.pos);
        }
    }
    if striding(here) {
        self.carry(here, body_collision);
    } elif here.rule.movement == "none" {
        here.velocity = Vec3();
    } else {
        here.support_wait -= self.dt;
        moving = here.velocity.length() > 0.000001 or wish.length() > 0.0;
        if moving
            or (not here.grounded and here.rest_serial < 0)
            or (here.support_wait <= 0.0 and rest_disturbed(here, body_collision))
        {
            before = here.pos.add(Vec3());
            here spawn MovePlayer(
                collision=body_collision,
                wish=wish,
                water_depth=here.water_depth,
                swim_wish=wish,
                current=here.water_current,
                dt=self.dt,
                profile=self.bot_profile if here.character is not None else self.walk_profile,
            );
            here.support_wait = 0.05;
            here.rest_serial = -1;
            if not moving
                and here.velocity.length() <= 0.000001
                and here.pos.x == before.x
                and here.pos.y == before.y
                and here.pos.z == before.z
            {
                here.rest_serial = body_collision.revision.serial;
                here.rest_pos = here.pos.add(Vec3());
            }
            if self.player.health > 0
                and not here.leaping
                and actor_overlap(
                    self.player.pos.sub(Vec3(z=self.collision.eye_height)),
                    self.collision.top_drop,
                    here,
                )
                    is not None
                and box_overlap(
                    self.player.pos.sub(Vec3(z=self.collision.eye_height)),
                    self.collision.top_drop,
                    before.sub(Vec3(z=here.eye_height)),
                    here.rule.width,
                    here.rule.hull_bottom,
                    here.rule.hull_top,
                )
                    is None
            {
                here.pos = Vec3(x=before.x, y=before.y, z=here.pos.z);
                here.velocity.x = 0.0;
                here.velocity.y = 0.0;
            }
        }
    }
    if here.leaping {
        if here.grounded {
            here.leaping = False;
        } elif max(here.velocity.length(), self.bump_speed)
            > current_profile(here).leap_contact_speed
            and foe.health > 0
        {
            contact = foe.pos.sub(here.pos);
            if self.bumped is foe
                or (
                    abs(contact.x) < here.rule.width + 16.0
                    and abs(contact.y) < here.rule.width + 16.0
                    and abs(contact.z) < 56.0
                )
            {
                profile = current_profile(here);
                amount = event_damage(here, profile, 0);
                dealt = strike(foe, amount, here, source=here.pos, tally=self.state, kick=0);
                if dealt > 0 {
                    push = Vec3(x=contact.x, y=contact.y).normalized();
                    foe.velocity = foe.velocity.add(push.scale(float(amount) * 8.0));
                }
                here.leaping = False;
            }
        }
    }
    rig = here.visual;
    if isinstance(rig, PlayerRig) {
        self.pose_body(here, rig, wish);
        return;
    }
    pose_name = "attack"
        if here.attack_flash > 0.0
        else ("run" if wish.length() > 0.0 or here.readied >= 0 else "stand");
    if here.pain_wait > 0.0 {
        pose_name = "pain";
    }
    if here.duck_wait > 0.0 and here.duck_animation {
        pose_name = "duck";
    }
    if pose_name == "run" and here.alert <= 0.0 and here.walk_animation {
        pose_name = "walk";
        if here.pose_name != "walk" {
            choose_walk(here);
        }
    }
    frames = here.animation if pose_name == "run" else here.idle_animation;
    if pose_name == "walk" {
        frames = walk_frames(here);
    }
    if pose_name == "run" and here.sliding and here.rule.slide_step > 0.0 and here.walk_animation {
        frames = here.walk_animation;
    }
    if pose_name == "attack" {
        frames = profile_frames(here, here.attack_profile);
    }
    if pose_name == "pain" {
        frames = here.pain_animation;
        if here.pain_down and here.knockdown_animation {
            frames = here.knockdown_animation;
        } elif here.pain_variant > 0
            and here.pain_variant - 1 < len(here.pain_animations)
            and here.pain_animations[here.pain_variant - 1]
        {
            frames = here.pain_animations[here.pain_variant - 1];
        }
    }
    if pose_name == "duck" {
        frames = here.duck_animation;
    }
    if not frames {
        frames = here.animation;
    }
    entered = False;
    came_from = here.pose_name;
    frame_before = int(here.animation_time);
    if pose_name != here.pose_name {
        here.animation_time = 0.0;
        here.pose_name = pose_name;
        entered = True;
    }
    if frames {
        if pose_name == "attack" and here.attack_clock >= 0.0 {
            here.animation_time = attack_pose_time(here);
        } elif pose_name == "pain" {
            here.animation_time = pain_pose_time(here);
        } elif pose_name == "duck" {
            here.animation_time = duck_pose_time(here);
        } else {
            shown = int(here.animation_time) % len(frames);
            here.animation_time += self.dt * 10.0;
            gait = walk_gait(here) if pose_name == "walk" else here.rule.run;
            if pose_name in ["walk", "run"]
                and gait.branch == shown
                and int(here.animation_time) % len(frames) != shown
                and monster_random(here) < gait.branch_chance
            {
                here.animation_time -= float(gait.branch + 1 - gait.branch_to);
            }
            entered = entered or (shown != 0 and int(here.animation_time) % len(frames) == 0);
        }
        index = int(here.animation_time) % len(frames);
        if pose_name in ["attack", "pain", "duck"] {
            index = min(int(here.animation_time), len(frames) - 1);
        }
        here.visual.first = frames[index];
        here.visual.second = frames[min(index + 1, len(frames) - 1)]
            if pose_name in ["attack", "pain", "duck"]
            else frames[(index + 1) % len(frames)];
        here.visual.blend = here.animation_time - float(int(here.animation_time));
    }
    if striding(here) and pose_name in ["walk", "run"] {
        if not frames {
            here.animation_time += self.dt * 10.0;
        }
        if came_from != pose_name {
            here.step_due = True;
            if came_from == "attack" {
                here.hunted = None;
            }
            here.animation_time += max(
                0.0, min(1.0 - here.decision_wait * 10.0, 0.999 - 2.0 * self.dt * 10.0)
            );
        } elif here.step_due or int(here.animation_time) != frame_before {
            here.step_due = False;
            self.stride_frame(here, foe, patient, body_collision);
        }
    } else {
        here.step_due = False;
    }
    if entered and pose_name == "run" {
        self.run_start(here, foe);
    }
    held = here.weapon_visual;
    if held is not None {
        held.first = here.visual.first;
        held.second = here.visual.second;
        held.blend = here.visual.blend;
        held.visible = here.visual.visible;
    }
}
