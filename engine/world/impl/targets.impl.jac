impl TargetEvent.random -> float {
    self.random_state = (self.random_state * 48271) % 2147483647;
    return float(self.random_state) / 2147483647.0 * 2.0 - 1.0;
}

impl help_for(world: World) -> HelpComputer {
    found = [world ->:HasHelp:->][?:HelpComputer];
    if found {
        return found[0];
    }
    computer = HelpComputer();
    world +>:HasHelp:+> computer;
    return computer;
}

impl carry_help(source: World, destination: World) {
    found = [source ->:HasHelp:->][?:HelpComputer];
    if not found {
        return;
    }
    last = found[0];
    computer = help_for(destination);
    computer.primary = last.primary;
    computer.secondary = last.secondary;
    computer.changed = last.changed;
    computer.unread = last.unread;
}

impl help_field(text: str) -> str {
    if not text {
        return "-";
    }
    return ",".join([str(ord(letter)) for letter in text]);
}

impl help_text(field: str) -> str {
    if field == "-" {
        return "";
    }
    letters: list[str] = [];
    for code in field.split(",") {
        value = int(code);
        if value < 1 or value > 1114111 {
            raise ValueError("Invalid saved help message");
        }
        letters.append(chr(value));
    }
    return "".join(letters);
}

impl TargetTick.begin with World entry {
    if self.dt > 0.0 {
        self.world = here;
        visit [here ->:HasTarget:->];
        visit [here ->:HasHelp:->];
    }
}

impl TargetTick.remind with HelpComputer entry {
    if here.unread <= 0 or here.unread > 3 {
        return;
    }
    frame = math.floor(self.clock * 10.0 + 0.0001);
    if frame != math.floor((self.clock - self.dt) * 10.0 + 0.0001) and frame % 64 == 0 {
        here.unread += 1;
        self.cues.append("sound/misc/pc_up.wav");
    }
}

impl TargetTick.kill_inside(box: TargetEvent, world: World) {
    actors: list[Player] = [self.player];
    actors.extend([
        enemy
        for enemy in [world ->:HasOpponent:->][?:Opponent]
        if enemy.health > 0 and not enemy.dormant
    ]);
    for actor in actors {
        height = actor.eye_height if isinstance(actor, Opponent) else self.collision.eye_height;
        origin = actor.pos.sub(Vec3(z=height));
        inside = origin.x + 16.0 > box.mins.x
            and origin.x - 16.0 < box.maxs.x
            and origin.y + 16.0 > box.mins.y
            and origin.y - 16.0 < box.maxs.y
            and origin.z + 32.0 > box.mins.z
            and origin.z - 24.0 < box.maxs.z;
        if not inside or actor.health <= 0 {
            continue;
        }
        if isinstance(actor, Opponent) {
            damage_opponent(actor, 100000, bypass_armor=True, means="telefrag", tally=self.state);
        } else {
            actor spawn Damage(
                amount=100000, bypass_armor=True, bypass_protection=True, means="telefrag"
            );
        }
    }
}

impl TargetTick.act with TargetEvent entry {
    world = self.world;
    if world is None or here.activation.killed {
        return;
    }
    uses = here.activation.pending;
    here.activation.pending = 0;
    speaker = here.speaker;
    for i in range(uses) {
        if here.kind in ["laser", "light"] {
            here.on = not here.on;
            continue;
        }
        if here.kind == "earthquake" {
            here.remaining = float(here.count);
            here.clock = 0.0;
        }
        if here.kind == "remove_powerups" {
            for power in [self.player ->:Empowered:->][?:Powerup] {
                if power.kind != "vitality" {
                    self.player del --> power;
                }
            }
        }
        if here.kind == "give" {
            gifts = [
                pickup
                for pickup in [world ->:HasPickup:->][?:Pickup]
                if any([index in pickup.activation.entities for index in here.gifts])
            ];
            if gifts {
                handed = world spawn PickupTick(
                    player=self.player,
                    start=self.player.pos,
                    finish=self.player.pos,
                    dt=0.01,
                    advance_time=False,
                    targets=gifts,
                    selected_only=True,
                    forced=True,
                );
                self.cues.extend(handed.sounds);
                for gift in gifts {
                    gift.waiting_for_use = True;
                    gift.active = False;
                    gift.visual.visible = False;
                }
            }
        }
        if here.kind == "killbox" {
            self.kill_inside(here, world);
        }
        if here.kind == "print" and here.message {
            self.message = here.message;
        }
        if here.kind == "help" {
            computer = help_for(world);
            if here.primary {
                computer.primary = here.message;
            } else {
                computer.secondary = here.message;
            }
            computer.changed += 1;
            computer.unread = 1;
        }
        if here.kind == "explosion" {
            blast_actors(
                world,
                here.origin,
                here.damage,
                float(here.damage + 40),
                True,
                self.player,
                self.collision,
                self.state,
            );
            self.state.impacts.append(
                WeaponImpact(origin=here.origin, splash=here.damage, radius=float(here.damage + 40))
            );
            explode(world, here.origin, blast_kind(self.state.game, "q2_rocket"));
        }
        if here.kind == "temp_entity" {
            for j in range(6 if here.count == 22 else 2) {
                impact_spray(world, here.origin, Vec3(z=1.0));
            }
        }
        if here.kind == "splash" {
            for j in range(max(1, here.count // 8)) {
                impact_spray(world, here.origin, here.direction);
            }
            if here.damage > 0 {
                blast_actors(
                    world,
                    here.origin,
                    here.damage,
                    float(here.damage + 40),
                    True,
                    self.player,
                    self.collision,
                    self.state,
                );
            }
        }
        if speaker is not None and here.kind != "earthquake" {
            speaker.requests += 1;
        }
    }
    if here.kind == "earthquake" and here.remaining > 0.0 {
        self.quake(here);
    }
    if here.kind == "laser" and here.on {
        self.laser(here, world);
    }
}

impl TargetTick.quake(event: TargetEvent) {
    event.remaining = max(0.0, event.remaining - self.dt);
    speaker = event.speaker;
    if speaker is not None {
        speaker.playing = event.remaining > 0.0;
    }
    event.clock -= self.dt;
    if event.clock > 0.0 {
        return;
    }
    event.clock = 0.1;
    if self.player.grounded and self.player.health > 0 {
        self.player.velocity = self.player.velocity.add(
            Vec3(
                x=event.random() * 150.0, y=event.random() * 150.0, z=event.speed * (100.0 / 200.0)
            ),
        );
        self.player.grounded = False;
    }
}

impl TargetTick.laser(event: TargetEvent, world: World) {
    event.clock -= self.dt;
    if event.clock > 0.0 {
        return;
    }
    event.clock = 0.1;
    finish = event.origin.add(event.direction.scale(2048.0));
    wall = self.collision.trace_point(event.origin, finish);
    reach = wall.fraction;
    victim: Player | None = None;
    hit = actor_fraction(
        event.origin, finish, self.player.pos, self.collision.eye_height, self.collision.top_drop
    );
    if self.player.health > 0 and hit < reach {
        reach = hit;
        victim = self.player;
    }
    for enemy in [world ->:HasOpponent:->][?:Opponent] {
        if enemy.health <= 0 or enemy.dormant {
            continue;
        }
        touch = opponent_fraction(event.origin, finish, enemy);
        if touch < reach {
            reach = touch;
            victim = enemy;
        }
    }
    beam_trail(world, event.origin, event.origin.lerp(finish, reach), event.color, event.diameter);
    target = victim;
    if target is not None and event.damage > 0 {
        if isinstance(target, Opponent) {
            damage_opponent(target, event.damage);
        } else {
            target spawn Damage(amount=event.damage, source=event.origin);
        }
    }
}

impl target_origin(fields: dict[str, str]) -> Vec3 {
    parts = fields.get("origin", "0 0 0").split();
    if len(parts) != 3 {
        raise ValueError("Invalid target origin");
    }
    return Vec3(x=float(parts[0]), y=float(parts[1]), z=float(parts[2]));
}

impl load_targets(world: World, bsp: Bsp) {
    if bsp.game not in ["q1", "q2", "q3", "passion"] {
        return;
    }
    origins: dict[str, Vec3] = {};
    for entity in bsp.entities {
        name = entity.fields.get("targetname", "");
        if name and "origin" in entity.fields {
            origins[name] = target_origin(entity.fields);
        }
    }
    for index in range(len(bsp.entities)) {
        fields = bsp.entities[index].fields;
        kind = fields.get("classname", "");
        game = fields.get("asset_game", "q1") if bsp.game == "passion" else bsp.game;
        q2_kinds = [
            "target_explosion",
            "target_splash",
            "target_earthquake",
            "target_laser",
            "target_help",
            "target_temp_entity",
        ];
        q3_kinds = ["target_remove_powerups", "target_print", "target_give"];
        if game == "q2" and kind == "func_killbox" {
            reference = fields.get("model", "");
            if reference.startswith("*")
                and reference[1:].isdigit()
                and int(reference[1:]) < len(bsp.models)
            {
                record = bsp.models[int(reference[1:])];
                box = TargetEvent(
                    kind="killbox",
                    mins=record.mins,
                    maxs=record.maxs,
                    activation=Signal(entities=[index]),
                );
                world +>:HasTarget:+> box;
                world +>:HasSignal:+> box.activation;
            }
            continue;
        }
        if game == "q1" or kind not in (q2_kinds if game == "q2" else q3_kinds) {
            continue;
        }
        flags = atoi(fields.get("spawnflags", "0"));
        event = TargetEvent(
            kind=kind[7:],
            origin=target_origin(fields),
            direction=move_direction(fields),
            damage=int(atof(fields.get("dmg", "0"))),
            count=int(atof(fields.get("count", "0"))),
            speed=atof(fields.get("speed", "0")) or 200.0,
            message=fields.get("message", ""),
            primary=flags & 1 != 0,
            random_state=1 + index * 7919,
            activation=Signal(entities=[index]),
        );
        if event.kind == "give" {
            target = fields.get("target", "");
            event.gifts = [
                other
                for other in range(len(bsp.entities))
                if target and bsp.entities[other].fields.get("targetname", "") == target
            ];
        }
        sound = "";
        looping = False;
        if event.kind == "explosion" {
            sound = "sound/weapons/rocklx1a.wav";
        } elif event.kind == "temp_entity" {
            event.count = atoi(fields.get("style", "0"));
            if event.count == 22 {
                sound = "sound/misc/bigtele.wav";
            }
        } elif event.kind == "splash" {
            event.count = event.count or 32;
        } elif event.kind == "earthquake" {
            event.count = event.count or 5;
            sound = "sound/world/quake.wav";
            looping = True;
        } elif event.kind == "laser" {
            event.on = flags & 1 != 0;
            event.damage = event.damage or 1;
            event.color = "laser_red";
            for pair in [
                (4, "laser_green"),
                (8, "laser_blue"),
                (16, "laser_yellow"),
                (32, "laser_orange"),
            ] {
                if flags & pair[0] {
                    event.color = pair[1];
                }
            }
            event.diameter = 16.0 if flags & 64 != 0 else 4.0;
            target = fields.get("target", "");
            if target and target in origins {
                event.direction = origins[target].sub(event.origin).normalized();
            }
        }
        if sound {
            speaker = Speaker(path=sound, origin=event.origin, looping=looping);
            world +>:HasSpeaker:+> speaker;
            event.speaker = speaker;
        }
        world +>:HasTarget:+> event;
        world +>:HasSignal:+> event.activation;
    }
}
