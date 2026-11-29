impl shub_thrash(frame: int) -> int {
    if frame < 45 {
        return frame % 15 + 1;
    }
    return min(20, frame - 29);
}

impl entity_point(entity: MapEntity) -> Vec3 {
    parts = entity.fields.get("origin", "0 0 0").split();
    if len(parts) != 3 {
        raise ValueError("Invalid finale origin");
    }
    return Vec3(x=float(parts[0]), y=float(parts[1]), z=float(parts[2]));
}

impl intermission_camera(bsp: Bsp, pick: int = 0) -> IntermissionView {
    spots = [
        entity
        for entity in bsp.entities
        if entity.fields.get("classname", "") in ["info_intermission", "info_player_intermission"]
    ];
    view = IntermissionView();
    if not spots and bsp.game == "q2" {
        spots = [
            entity
            for entity in bsp.entities
            if entity.fields.get("classname", "") == "info_player_start"
        ][:1];
        pick = 0;
    }
    if not spots {
        return view;
    }
    entity = spots[pick % len(spots)];
    key = "mangle" if entity.fields.get("classname", "") == "info_intermission" else "angles";
    angles = entity.fields.get(key, "0 " + entity.fields.get("angle", "0") + " 0").split();
    if len(angles) != 3 {
        raise ValueError("Invalid intermission angles");
    }
    view.found = True;
    view.origin = entity_point(entity);
    view.pitch = -float(angles[0]) * math.pi / 180.0;
    view.yaw = float(angles[1]) * math.pi / 180.0;
    return view;
}

impl episode_text(game: str, map_name: str, destination: str) -> str {
    if game == "q1" and destination == "start" and map_name in EPISODE_TEXTS {
        return EPISODE_TEXTS[map_name];
    }
    return "";
}

impl load_finale(world: World, bsp: Bsp) {
    if bsp.game != "q1" {
        return;
    }
    for index in range(len(bsp.entities)) {
        fields = bsp.entities[index].fields;
        if fields.get("classname", "") != "misc_teleporttrain" {
            continue;
        }
        target = fields.get("target", "");
        first: TrackPoint | None = None;
        for point in [world ->:HasTrack:->][?:TrackPoint] {
            if point.name == target {
                first = point;
                break;
            }
        }
        if first is None {
            continue;
        }
        speed = atof(fields.get("speed", "0"));
        if speed <= 0.0 {
            speed = 100.0;
        }
        train = TeleportTrain(
            entity=index,
            current=first,
            speed=speed,
            pos=first.origin.add(Vec3()),
            running=not fields.get("targetname", ""),
            activation=Signal(entities=[index]),
        );
        world +>:HasTeleportTrain:+> train;
        world +>:HasSignal:+> train.activation;
    }
    for entity in bsp.entities {
        if entity.fields.get("classname", "") == "monster_oldone" {
            world +>:HasFinale:+> Finale();
            break;
        }
    }
}

impl teleport_train_at(world: World, entity: int) -> TeleportTrain | None {
    for train in [world ->:HasTeleportTrain:->][?:TeleportTrain] {
        if train.entity == entity {
            return train;
        }
    }
    return None;
}

impl inside_boss(boss: Opponent, point: Vec3) -> bool {
    origin = boss.pos.sub(Vec3(z=boss.eye_height));
    return abs(point.x - origin.x) <= boss.rule.width
        and abs(point.y - origin.y) <= boss.rule.width * 0.8
        and point.z >= origin.z - 24.0
        and point.z <= origin.z + 256.0;
}

impl TeleportTrainTick.begin with World entry {
    if self.dt > 0.0 {
        visit [here ->:HasTeleportTrain:->];
    }
}

impl TeleportTrainTick.advance with TeleportTrain entry {
    if here.activation.pending > 0 {
        here.activation.pending = 0;
        here.running = True;
    }
    if not here.running {
        return;
    }
    remaining = here.speed * self.dt;
    if remaining <= 0.0 {
        return;
    }
    here.yaw += self.dt * 3.5;
    stalled: list[TrackPoint] = [];
    while remaining > 0.0 {
        if here.destination is None {
            options = [here.current ->:TrackNext:->][?:TrackPoint];
            if not options {
                return;
            }
            here.destination = options[0];
        }
        destination = here.destination;
        if destination is None {
            return;
        }
        delta = destination.origin.sub(here.pos);
        distance = delta.length();
        if distance == 0.0 {
            if destination in stalled {
                return;
            }
            stalled.append(destination);
        } else {
            stalled = [];
        }
        if distance > remaining {
            here.pos = here.pos.add(delta.scale(remaining / distance));
            return;
        }
        here.pos = destination.origin.add(Vec3());
        here.current = destination;
        here.destination = None;
        remaining = max(0.0, remaining - distance);
    }
}

impl shub_light(world: World, letter: str) {
    for styles in [world ->:HasLightStyles:->][?:LightStyles] {
        if styles.patterns.get(0, "m") != letter {
            styles.patterns[0] = letter;
            styles.refresh();
        }
    }
}

impl settle_finale(world: World, boss: Opponent) {
    gone = boss.boss_phase >= 3;
    for figure in [boss ->:LeftStanding:->][?:Fixture] {
        figure.visual.visible = gone;
    }
    if gone {
        boss.visual.visible = False;
    }
    if boss.boss_phase != 2 {
        shub_light(world, "m");
    }
}

impl FinaleTick.begin with World entry {
    if self.dt <= 0.0 {
        return;
    }
    self.world = here;
    here spawn TeleportTrainTick(dt=self.dt);
    visit [here ->:HasOpponent:->];
}

impl FinaleTick.idle(boss: Opponent) {
    if not boss.idle_animation {
        return;
    }
    boss.animation_time += self.dt * 10.0;
    index = int(boss.animation_time) % len(boss.idle_animation);
    boss.visual.first = boss.idle_animation[index];
    boss.visual.second = boss.idle_animation[(index + 1) % len(boss.idle_animation)];
    boss.visual.blend = boss.animation_time - float(int(boss.animation_time));
}

impl FinaleTick.burst(world: World, boss: Opponent) {
    if boss.rule.pain_sounds {
        request_sound(boss, boss.rule.pain_sounds[0]);
    }
    rule = boss.gib_rule;
    models = [boss ->:GibsInto:->][?:ModelResource];
    if rule is not None and models {
        dice = GibDice(seed=max(1, boss.shot_random % 2147483647));
        origin = boss.pos.sub(Vec3(z=boss.eye_height));
        for height in [16.0, 112.0] {
            for across in range(5) {
                for along in range(5) {
                    roll = dice.roll();
                    pick = 0 if roll < 0.3 else (1 if roll < 0.6 else 2);
                    launch_gib(
                        world,
                        boss,
                        models[min(pick, len(models) - 1)],
                        rule,
                        origin.add(
                            Vec3(
                                x=float(across) * 32.0 - 64.0,
                                y=float(along) * 32.0 - 64.0,
                                z=height,
                            ),
                        ),
                        999,
                        dice,
                    );
                }
            }
        }
    }
    boss.boss_phase = 3;
    boss.boss_time = 0.0;
    boss.health = 0;
    for finale in [world ->:HasFinale:->][?:Finale] {
        finale.text = SHUB_TEXT;
    }
    settle_finale(world, boss);
    self.completed = True;
}

impl FinaleTick.boss with Opponent entry {
    world = self.world;
    if here.rule.script != "shub" or world is None {
        return;
    }
    if here.boss_phase == 0 {
        self.idle(here);
        return;
    }
    if here.boss_phase >= 3 {
        self.completed = True;
        return;
    }
    before = here.boss_time;
    here.boss_time += self.dt;
    if here.boss_phase == 1 {
        self.idle(here);
        if before < SHUB_SPLASH_AT and here.boss_time >= SHUB_SPLASH_AT {
            teleport_splash(world, here.pos.sub(Vec3(z=here.eye_height)).sub(Vec3(y=100.0)));
            request_sound(here, "sound/misc/r_tele1.wav");
        }
        if here.boss_time < SHUB_THRASH_AT {
            return;
        }
        here.boss_phase = 2;
        here.boss_time -= SHUB_THRASH_AT;
        request_sound(here, here.rule.death_sound);
    }
    frame = int(here.boss_time * 10.0 + 0.000001);
    state = shub_thrash(frame);
    if state >= 20 {
        self.burst(world, here);
        return;
    }
    frames = here.death_animation;
    if frames {
        here.visual.first = frames[(state - 1) % len(frames)];
        here.visual.second = frames[(shub_thrash(frame + 1) - 1) % len(frames)];
        here.visual.blend = here.boss_time * 10.0 - float(frame);
    }
    shub_light(world, SHUB_THRASH_LIGHT[state - 1]);
}

impl telefrag(world: World, player: Player, point: Vec3, eye_height: float) -> bool {
    struck = False;
    for boss in [world ->:HasOpponent:->][?:Opponent] {
        if boss.rule.script != "shub" or boss.boss_phase != 0 or boss.dormant {
            continue;
        }
        if inside_boss(boss, point) {
            boss.boss_phase = 1;
            boss.boss_time = 0.0;
            boss.activation spawn Fire();
            struck = True;
        }
    }
    if struck {
        for finale in [world ->:HasFinale:->][?:Finale] {
            finale.camera = True;
        }
    }
    return struck;
}
