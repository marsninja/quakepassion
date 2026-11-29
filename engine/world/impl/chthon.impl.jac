impl boss_frames(phase: int) -> int {
    if phase == BOSS_RISE {
        return 17;
    }
    if phase == BOSS_MISSILE {
        return 23;
    }
    if phase == BOSS_IDLE {
        return 31;
    }
    return 10;
}

impl boss_next(phase: int) -> int {
    if phase == BOSS_SHOCKC {
        return BOSS_DEATH;
    }
    if phase == BOSS_DEATH {
        return BOSS_GONE;
    }
    if phase == BOSS_IDLE {
        return BOSS_IDLE;
    }
    return BOSS_MISSILE;
}

impl load_lightning(world: World, bsp: Bsp) {
    if bsp.game != "q1" {
        return;
    }
    for index in range(len(bsp.entities)) {
        fields = bsp.entities[index].fields;
        if fields.get("classname", "") == "event_lightning" {
            parts = fields.get("origin", "0 0 0").split();
            origin = Vec3();
            if len(parts) == 3 {
                origin = Vec3(x=float(parts[0]), y=float(parts[1]), z=float(parts[2]));
            }
            speaker = Speaker(path="sound/misc/power.wav", origin=origin);
            world +>:HasSpeaker:+> speaker;
            event = LightningEvent(activation=Signal(entities=[index]), speaker=speaker);
            world +>:HasLightning:+> event;
            world +>:HasSignal:+> event.activation;
        }
    }
}

impl connect_electrodes(world: World, bsp: Bsp) {
    for event in [world ->:HasLightning:->][?:LightningEvent] {
        for door in [world ->:HasDoor:->][?:Door] {
            for index in door.activation.entities {
                if bsp.entities[index].fields.get("target", "") == "lightning" {
                    event +>:Electrode:+> door;
                    break;
                }
            }
        }
    }
}

impl electrode_point(door: Door) -> Vec3 {
    point = door.bounds.center().add(door.rest);
    point.z = door.bounds.mins.z + door.rest.z + door.travel.z * door.position - 16.0;
    return point;
}

impl boss_pose(enemy: Opponent) {
    phases = ["", "rise", "attack", "shocka", "shockb", "shockc", "death", "", "walk"];
    if enemy.boss_phase <= BOSS_DORMANT or enemy.boss_phase == BOSS_GONE {
        return;
    }
    prefix = phases[enemy.boss_phase];
    index = int(enemy.boss_time * 10.0);
    if enemy.boss_phase == BOSS_SHOCKB {
        index %= 6;
    }
    for resource in [enemy.visual ->:UsesModel:->][?:ModelResource] {
        frames = resource.model.surfaces[0].frames;
        selected = [
            i
            for i in range(len(frames))
            if frames[i].name.startswith(prefix) and frames[i].name[len(prefix):].isdigit()
        ];
        if selected {
            index = min(index, len(selected) - 1);
            enemy.visual.first = selected[index];
            enemy.visual.second = selected[min(index + 1, len(selected) - 1)];
            enemy.visual.blend = enemy.boss_time * 10.0 - float(int(enemy.boss_time * 10.0));
        }
    }
}

impl ChthonTick.begin with World entry {
    if self.dt <= 0.0 {
        return;
    }
    self.world = here;
    visit [here ->:HasLightning:->];
    visit [here ->:HasOpponent:->];
}

impl ChthonTick.lightning with LightningEvent entry {
    doors = [here ->:Electrode:->][?:Door];
    requested = here.activation.pending > 0;
    here.activation.pending = 0;
    if len(doors) != 2 or not here.activation.enabled {
        return;
    }
    if here.remaining > 0.0 {
        here.remaining = max(0.0, here.remaining - self.dt);
        here.beat = max(0.0, here.beat - self.dt);
        for door in doors {
            if here.remaining == 0.0 {
                door.state = "closing";
            } else {
                door.remaining = max(door.remaining, here.remaining + self.dt);
            }
        }
        if here.remaining > 0.0 and here.beat <= 0.0 {
            self.bolt(here, doors);
        }
    }
    if not requested
        or here.remaining >= 1.0
        or doors[0].state != doors[1].state
        or doors[0].state not in ["closed", "open"]
    {
        return;
    }
    here.remaining = 1.0;
    for door in doors {
        door.remaining = max(door.remaining, 1.0 + self.dt);
    }
    speaker = here.speaker;
    if speaker is not None {
        speaker.requests += 1;
    }
    self.bolt(here, doors);
    if doors[0].state != "open" or self.world is None {
        return;
    }
    for boss in [self.world ->:HasOpponent:->][?:Opponent] {
        if boss.rule.script != "chthon" or boss.dormant or boss.health <= 0 {
            continue;
        }
        request_sound(boss, "sound/boss1/pain.wav");
        boss.health -= 1;
        if boss.health >= 2 {
            self.enter(boss, BOSS_SHOCKA);
        } elif boss.health == 1 {
            self.enter(boss, BOSS_SHOCKB);
        } else {
            self.enter(boss, BOSS_SHOCKC);
        }
    }
}

impl ChthonTick.bolt(event: LightningEvent, doors: list[Door]) {
    event.beat = 0.1;
    world = self.world;
    if world is None {
        return;
    }
    start = electrode_point(doors[0]);
    finish = electrode_point(doors[1]);
    finish = finish.sub(finish.sub(start).normalized().scale(100.0));
    beam_trail(world, start, finish, "q1_lightning3");
}

impl ChthonTick.boss with Opponent entry {
    if here.rule.script != "chthon" or self.world is None {
        return;
    }
    if here.boss_phase == BOSS_DORMANT {
        if here.activation.pending <= 0 {
            return;
        }
        here.activation.pending = 0;
        here.dormant = False;
        here.visual.visible = True;
        here.health = 1 if here.skill == 0 else 3;
        here.max_health = here.health;
        explode(self.world, here.pos.sub(Vec3(z=self.eye_height)), "q1_lavasplash");
        self.enter(here, BOSS_RISE);
    }
    remaining = self.dt;
    while remaining > 0.0 and here.boss_phase != BOSS_GONE and here.boss_phase != BOSS_DORMANT {
        reached = float(int(here.boss_time * 10.0 + 0.000001) + 1) * 0.1;
        step = reached - here.boss_time;
        if step > remaining + 0.000001 {
            here.boss_time += remaining;
            break;
        }
        remaining = max(0.0, remaining - step);
        here.boss_time = reached;
        frame = int(reached * 10.0 + 0.5);
        if frame >= boss_frames(here.boss_phase) {
            self.enter(here, boss_next(here.boss_phase));
        } else {
            self.frame(here, frame);
        }
    }
    boss_pose(here);
}

impl ChthonTick.enter(boss: Opponent, phase: int) {
    boss.boss_phase = phase;
    boss.boss_time = 0.0;
    self.frame(boss, 0);
}

impl ChthonTick.frame(boss: Opponent, index: int) {
    phase = boss.boss_phase;
    world = self.world;
    if phase == BOSS_RISE {
        if index == 0 {
            request_sound(boss, "sound/boss1/out1.wav");
        } elif index == 1 {
            request_sound(boss, "sound/boss1/sight1.wav");
        }
    } elif phase == BOSS_MISSILE {
        if index == 8 {
            self.missile(boss, Vec3(x=100.0, y=100.0, z=200.0));
        } elif index == 19 {
            self.missile(boss, Vec3(x=100.0, y=-100.0, z=200.0));
        } else {
            self.face(boss);
        }
    } elif phase == BOSS_IDLE {
        if index == 0 and self.player.health > 0 {
            self.enter(boss, BOSS_MISSILE);
        } else {
            self.face(boss);
        }
    } elif phase == BOSS_DEATH {
        if index == 0 {
            request_sound(boss, "sound/boss1/death.wav");
        } elif index == 8 {
            request_sound(boss, "sound/boss1/out1.wav");
            if world is not None {
                explode(world, boss.pos.sub(Vec3(z=self.eye_height)), "q1_lavasplash");
            }
        } elif index == 9 {
            boss.boss_phase = BOSS_GONE;
            boss.visual.visible = False;
            self.state.kills += 1;
            boss.activation spawn Fire(inventory=self.player.inventory);
        }
    }
}

impl ChthonTick.face(boss: Opponent) {
    toward = self.player.pos.sub(boss.pos);
    if abs(toward.x) < 0.000001 and abs(toward.y) < 0.000001 {
        return;
    }
    boss.yaw = change_yaw(boss.yaw, math.atan2(toward.y, toward.x), boss.rule.yaw_speed);
}

impl ChthonTick.missile(boss: Opponent, offset: Vec3) {
    world = self.world;
    if world is None {
        return;
    }
    origin = boss.pos.sub(Vec3(z=boss.eye_height));
    enemy = self.player.pos.sub(Vec3(z=self.eye_height));
    toward = enemy.sub(origin);
    yaw = math.atan2(toward.y, toward.x);
    flat = math.sqrt(toward.x * toward.x + toward.y * toward.y);
    pitch = math.atan2(toward.z, flat);
    forward = Vec3(
        x=math.cos(pitch) * math.cos(yaw), y=math.cos(pitch) * math.sin(yaw), z=-math.sin(pitch)
    );
    right = Vec3(x=math.sin(yaw), y=-math.cos(yaw));
    start = origin.add(forward.scale(offset.x)).add(right.scale(offset.y)).add(Vec3(z=offset.z));
    aim = enemy;
    if boss.skill > 1 {
        lead = enemy.sub(start).length() / 300.0;
        aim = enemy.add(Vec3(x=self.player.velocity.x, y=self.player.velocity.y).scale(lead));
    }
    boss.shot_random = (boss.shot_random * 48271) % 2147483647;
    world +>:HasProjectile:+> Projectile(
        pos=start,
        velocity=aim.sub(start).normalized().scale(300.0),
        damage=100 + int(float(boss.shot_random) / 2147483647.0 * 20.0),
        splash=120,
        radius=160.0,
        hostile=True,
        effect="q1_lavaball",
        owner=boss,
        remaining=6.0,
    );
    request_sound(boss, "sound/boss1/throw.wav");
    if self.player.health <= 0 {
        self.enter(boss, BOSS_IDLE);
    }
}
