impl Activate.targets with TouchTrigger entry {
    visit [here ->:Activates:->];
}

impl Activate.signal with Signal entry {
    fired = here spawn Fire(
        emit=False, inventory=self.player.inventory if self.player is not None else None
    );
    if fired.message {
        self.message = fired.message;
    }
    self.cues.extend(fired.cues);
}

impl Activate.request with Door entry {
    here.requested = True;
}

impl trigger_ready(trigger: TouchTrigger) -> bool {
    relay = trigger.signal;
    if relay is None {
        return trigger.enabled;
    }
    if relay.killed {
        trigger.enabled = False;
    }
    return trigger.enabled and relay.armed;
}

impl TriggerTick.start_world with World entry {
    self.world = here;
    if self.dt > 0.0 {
        self.bots = [bot for bot in [here ->:HasOpponent:->][?:Opponent] if bot.arena];
        visit [here ->:HasTrigger:->];
    }
}

impl TriggerTick.contact with TouchTrigger entry {
    if self.dt <= 0.0 or not trigger_ready(here) {
        return;
    }
    here.cooldown = max(0.0, here.cooldown - self.dt);
    if here.max_health > 0 and here.health <= 0 and here.cooldown <= 0.0 {
        here.health = here.max_health;
    }
    if not here.touchable or here.cooldown > 0.0 {
        return;
    }
    if self.touching and here.players {
        player = self.player;
        facing_ok = here.facing.length() <= 0.0
            or player is None
            or forward_from(player.yaw, 0.0).dot(here.facing) >= 0.0;
        hit = here.volume.trace(self.start, self.finish, top_drop=self.top_drop);
        if facing_ok and (hit.start_solid or hit.fraction < 1.0) {
            if here.skill >= 0 {
                self.skill = here.skill;
                return;
            }
            fire_trigger(here, player, self);
            return;
        }
    }
    world = self.world;
    if (here.monsters or (here.players and self.bots)) and world is not None {
        for enemy in (self.bots if not here.monsters else [world ->:HasOpponent:->][?:Opponent]) {
            if enemy.health <= 0 or enemy.dormant {
                continue;
            }
            origin = enemy.pos.sub(Vec3(z=enemy.eye_height));
            if here.volume.trace(origin, origin).start_solid {
                activated = here spawn Activate();
                self.cues.extend(activated.cues);
                here.activations += 1;
                here.cooldown = here.interval;
                if here.once {
                    here.enabled = False;
                }
                return;
            }
        }
    }
}

impl fire_trigger(trigger: TouchTrigger, player: Player | None, tally: TriggerTick | None = None) {
    activated = trigger spawn Activate(player=player);
    if tally is not None {
        if activated.message {
            tally.message = activated.message;
        }
        tally.cues.extend(activated.cues);
    }
    trigger.activations += 1;
    trigger.cooldown = trigger.interval;
    if trigger.once {
        trigger.enabled = False;
    }
}

impl ShootTrigger.begin with World entry {
    visit [here ->:HasTrigger:->];
}

impl ShootTrigger.hit with TouchTrigger entry {
    if here.max_health <= 0 or here.health <= 0 or not trigger_ready(here) {
        return;
    }
    amount = self.amount;
    if self.radius > 0.0 {
        if not here.volume.bounds {
            return;
        }
        box = here.volume.bounds[0];
        center = box.mins.lerp(box.maxs, 0.5);
        distance = center.sub(self.origin).length();
        if distance >= self.radius {
            return;
        }
        amount = int(float(self.amount) - distance * 0.5);
    } elif self.model != here.model {
        return;
    }
    if amount <= 0 {
        return;
    }
    here.health -= amount;
    if here.health > 0 {
        return;
    }
    here.health = 0;
    activated = here spawn Activate(player=self.player);
    if activated.message {
        self.message = activated.message;
    }
    self.cues.extend(activated.cues);
    here.activations += 1;
    here.cooldown = max(0.0, here.interval);
    collision = self.collision;
    if here.once and collision is not None {
        here.enabled = False;
        for index in here.hulls {
            collision.set_disabled(index, True);
        }
    }
}

impl load_triggers(world: World, bsp: Bsp, collision: CollisionMap | None = None) {
    volumes = build_collision(bsp, triggers=True)
        if bsp.game == "q1"
        else build_brush_collision(bsp, triggers=True);
    added = False;
    for index in range(len(bsp.entities)) {
        fields = bsp.entities[index].fields;
        kind = fields.get("classname", "");
        target = fields.get("target", "");
        secret = kind == "trigger_secret" and bsp.game in ["q1", "passion"];
        setskill = kind == "trigger_setskill" and bsp.game == "q1";
        if not secret
            and not setskill
            and kind not in ["trigger_once", "trigger_multiple", "trigger_onlyregistered"]
        {
            continue;
        }
        flags = atoi(fields.get("spawnflags", "0"));
        if bsp.game == "q3" and flags != 0 {
            continue;
        }
        name = fields.get("model", "");
        if not name.startswith("*") {
            continue;
        }
        model = int(name[1:]);
        relay: Signal | None = None;
        for signal in [world ->:HasSignal:->][?:Signal] {
            if signal.relay and index in signal.entities {
                relay = signal;
                break;
            }
        }
        if relay is None and not setskill {
            targets = resolve_targets(world, bsp, target) if target else [];
            relay = Signal(
                entities=[index],
                relay=True,
                once=kind == "trigger_once" or atof(fields.get("wait", "0")) < 0.0,
                message="" if kind == "trigger_onlyregistered" else fields.get("message", ""),
                cue=authored_cue(bsp.game, kind, fields),
                delay=atof(fields.get("delay", "0")) if bsp.game != "q3" else 0.0,
                armable=bsp.game == "q2" and flags & 4 != 0,
                armed=not (bsp.game == "q2" and flags & 4 != 0),
            );
            for destination in targets {
                relay +>:Targets:+> destination;
            }
            world +>:HasSignal:+> relay;
        }
        if relay is not None and not relay.enabled {
            continue;
        }
        volume = trigger_volume(volumes, model);
        if not volume.hulls {
            continue;
        }
        interval = atof(fields.get("wait", "0"));
        if interval == 0.0 {
            interval = 0.5 if bsp.game == "q3" else 0.2;
        }
        if bsp.game == "q3" {
            interval += atof(fields.get("random", "0"));
        }
        health = int(atof(fields.get("health", "0"))) if bsp.game in ["q1", "passion"] else 0;
        trigger = TouchTrigger(
            model=model,
            volume=volume,
            interval=max(0.0, interval),
            once=secret or kind in ["trigger_once", "trigger_onlyregistered"] or interval < 0.0,
            signal=relay,
            touchable=health == 0 and not (bsp.game == "q1" and flags & 1 != 0),
            health=health,
            max_health=health,
            skill=int(atof(fields.get("message", "1"))) if setskill else -1,
            monsters=bsp.game == "q2" and flags & 1 != 0,
            players=not (bsp.game == "q2" and flags & 2 != 0),
        );
        angle = atof(fields.get("angle", "0"));
        if bsp.game in ["q1", "q2"] and angle != 0.0 {
            trigger.facing = Vec3(z=1.0)
                if angle == -1.0
                else (Vec3(z=-1.0) if angle == -2.0 else forward_from(math.radians(angle), 0.0));
        }
        if health > 0 and collision is not None {
            for i in range(len(volumes.models)) {
                if volumes.models[i] == model {
                    collision.hulls.append(volumes.hulls[i]);
                    if collision.point_hulls {
                        collision.point_hulls.append(
                            volumes.point_hulls[i]
                                if i < len(volumes.point_hulls)
                                else volumes.hulls[i],
                        );
                    }
                    collision.offsets.append(volumes.offsets[i]);
                    collision.models.append(model);
                    if len(volumes.bounds) == len(volumes.hulls) {
                        collision.bounds.append(volumes.bounds[i]);
                    }
                    trigger.hulls.append(len(collision.hulls) - 1);
                    added = True;
                }
            }
        }
        if relay is not None {
            trigger +>:Activates:+> relay;
        }
        world +>:HasTrigger:+> trigger;
    }
    if added and collision is not None {
        collision.reindex();
    }
}

impl trigger_volume(volumes: CollisionMap, model: int) -> CollisionMap {
    volume = CollisionMap(eye_height=volumes.eye_height);
    for i in range(len(volumes.models)) {
        if volumes.models[i] == model {
            volume.hulls.append(volumes.hulls[i]);
            volume.offsets.append(volumes.offsets[i]);
            if len(volumes.bounds) == len(volumes.hulls) {
                volume.bounds.append(volumes.bounds[i]);
            }
        }
    }
    volume.reindex();
    return volume;
}

impl MonsterJumpTick.begin with World entry {
    self.movers = [
        actor
        for actor in [here ->:HasOpponent:->][?:Opponent]
        if actor.health > 0
            and not actor.dormant
            and not actor.rule.inert
            and actor.rule.movement == "walk"
            and actor.grounded
    ];
    if self.movers {
        self.origins = [actor.pos.sub(Vec3(z=actor.eye_height)) for actor in self.movers];
        visit [here ->:HasMonsterJump:->];
    }
}

impl MonsterJumpTick.launch with MonsterJump entry {
    box = here.reach;
    for i in range(len(self.movers)) {
        actor = self.movers[i];
        origin = self.origins[i];
        if not box.contains(origin)
            or not here.volume.trace(origin, origin, top_drop=0.0).start_solid
        {
            continue;
        }
        actor.velocity = Vec3(x=here.push.x, y=here.push.y, z=here.height);
        actor.grounded = False;
        self.launched += 1;
    }
}

impl load_monster_jumps(world: World, bsp: Bsp) {
    volumes: CollisionMap | None = None;
    for entity in bsp.entities {
        fields = entity.fields;
        if fields.get("classname", "") != "trigger_monsterjump"
            or not fields.get("model", "").startswith("*")
        {
            continue;
        }
        if volumes is None {
            volumes = build_collision(bsp, triggers=True)
                if bsp.game == "q1"
                else build_brush_collision(bsp, triggers=True);
        }
        volume = trigger_volume(volumes, int(fields["model"][1:]));
        if not volume.hulls {
            continue;
        }
        angle = atof(fields.get("angle", "0"));
        heading = Vec3() if angle < 0.0 else forward_from(math.radians(angle), 0.0);
        speed = atof(fields.get("speed", "0")) or 200.0;
        jump = MonsterJump(
            volume=volume,
            push=heading.scale(speed),
            height=atof(fields.get("height", "0")) or 200.0,
        );
        if volume.groups {
            jump.reach = volume.groups[0].bounds;
        }
        world +>:HasMonsterJump:+> jump;
    }
}
