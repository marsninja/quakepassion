impl show_brush(brush: BrushObject, active: bool, bsp: Bsp, collision: CollisionMap) {
    brush.active = active;
    for i in range(len(brush.faces)) {
        bsp.faces[brush.faces[i]].hidden = not active or brush.hidden[i];
    }
    for h in brush.hulls {
        if active {
            collision.set_disabled(h, False);
        } else {
            collision.set_disabled(h, True);
        }
    }
}

impl load_brushes(world: World, bsp: Bsp, collision: CollisionMap) {
    if bsp.game not in ["q1", "q2", "passion"] {
        return;
    }
    for index in range(len(bsp.entities)) {
        fields = bsp.entities[index].fields;
        kind = fields.get("classname", "");
        flags = atoi(fields.get("spawnflags", "0"));
        game = fields.get("asset_game", "q1") if bsp.game == "passion" else bsp.game;
        if kind != "func_wall" and (kind != "func_explosive" or game != "q2") {
            continue;
        }
        plain = kind == "func_wall" and (game == "q1" or flags & 7 == 0);
        if plain and not fields.get("targetname", "") {
            continue;
        }
        reference = fields.get("model", "");
        if not reference.startswith("*") {
            continue;
        }
        model = int(reference[1:]);
        if model <= 0 or model >= len(bsp.models) {
            raise ValueError("Invalid interactive brush model");
        }
        record = bsp.models[model];
        brush = BrushObject(
            model=model,
            kind=kind,
            center=model_bounds(bsp, model, mover_origin(fields)).center(),
            active=(plain or flags & 4 != 0) if kind == "func_wall" else flags & 1 == 0,
            toggle=kind == "func_wall" and not plain and flags & 6 != 0,
            usable=not plain or game == "q1",
            alternate=plain and game == "q1",
            spawn_only=kind == "func_explosive" and flags & 1 != 0,
            shootable=kind == "func_explosive"
                and (flags & 1 != 0 or not fields.get("targetname", "")),
            health=atoi(fields.get("health", "100")) or 100,
            damage=max(0, atoi(fields.get("dmg", "0"))),
            activation=Signal(entities=[index]),
            faces=list(range(record.first_face, record.first_face + record.face_count)),
        );
        brush.hidden = [bsp.faces[face].hidden for face in brush.faces];
        brush.hulls = [h for h in range(len(collision.models)) if collision.models[h] == model];
        show_brush(brush, brush.active, bsp, collision);
        world +>:HasBrush:+> brush;
        world +>:HasSignal:+> brush.activation;
    }
}

impl destroy_brush(
    world: World,
    brush: BrushObject,
    bsp: Bsp,
    collision: CollisionMap,
    player: Player,
    state: CombatState,
    credit: bool,
) {
    if brush.destroyed {
        return;
    }
    brush.destroyed = True;
    brush.health = 0;
    show_brush(brush, False, bsp, collision);
    if brush.damage > 0 {
        actors: list[Player] = [player];
        actors.extend([
            enemy
            for enemy in [world ->:HasOpponent:->][?:Opponent]
            if not enemy.dormant
        ]);
        for actor in actors {
            if actor.health <= 0 {
                continue;
            }
            center = actor.pos.sub(Vec3(z=collision.eye_height - 4.0));
            distance = center.sub(brush.center).length();
            if distance > float(brush.damage) + 40.0 {
                continue;
            }
            sight = collision.trace_point(brush.center, center);
            if sight.start_solid or sight.fraction < 1.0 {
                continue;
            }
            amount = int(max(0.0, float(brush.damage) - 0.5 * distance));
            if actor is player and credit {
                amount = int(float(amount) * 0.5);
            }
            if isinstance(actor, Opponent) {
                damage_opponent(
                    actor, amount, player.inventory if credit else None, state if credit else None
                );
            } else {
                actor spawn Damage(amount=amount);
            }
        }
    }
    if brush.damage > 0 {
        for other in [world ->:HasBrush:->][?:BrushObject] {
            if other.destroyed or not other.active or not other.shootable {
                continue;
            }
            distance = other.center.sub(brush.center).length();
            if distance > float(brush.damage) + 40.0 {
                continue;
            }
            sight = collision.trace(brush.center, other.center, exclude=other.hulls, point=True);
            if sight.start_solid or sight.fraction < 1.0 {
                continue;
            }
            other.health = max(
                0, other.health - int(max(0.0, float(brush.damage) - 0.5 * distance))
            );
            if other.health == 0 {
                destroy_brush(world, other, bsp, collision, player, state, credit);
            }
        }
    }
    brush.activation spawn Fire(inventory=player.inventory if credit else None);
}

impl BrushTick.begin with World entry {
    self.world = here;
    visit [here ->:HasBrush:->];
}

impl BrushTick.use with BrushObject entry {
    world = self.world;
    if here.activation.killed and not here.destroyed {
        here.destroyed = True;
        show_brush(here, False, self.bsp, self.collision);
    }
    if world is None or here.destroyed or not here.usable {
        here.activation.pending = 0;
        return;
    }
    requests = here.activation.pending;
    here.activation.pending = 0;
    for i in range(requests) {
        if here.destroyed or not here.usable {
            break;
        }
        if here.alternate {
            for face in here.faces {
                self.bsp.faces[face].frame = 1 - self.bsp.faces[face].frame;
            }
            continue;
        }
        if here.kind == "func_wall" or here.spawn_only {
            show_brush(here, not here.active, self.bsp, self.collision);
            if not here.toggle {
                here.usable = False;
            }
            if here.active {
                origin = self.player.pos.sub(Vec3(z=self.collision.eye_height));
                for h in here.hulls {
                    local = origin.sub(self.collision.offsets[h]);
                    hit = self.collision.hulls[h] spawn Sweep(start=local, finish=local);
                    if hit.result.start_solid {
                        self.player spawn Damage(
                            amount=100000, bypass_armor=True, bypass_protection=True
                        );
                        break;
                    }
                }
            }
        } else {
            destroy_brush(world, here, self.bsp, self.collision, self.player, self.state, False);
        }
    }
}

impl ShootBrush.begin with World entry {
    self.world = here;
    visit [here ->:HasBrush:->];
}

impl ShootBrush.hit with BrushObject entry {
    world = self.world;
    if world is None
        or here.model != self.model
        or not here.active
        or here.destroyed
        or not here.shootable
    {
        return;
    }
    here.health = max(0, here.health - max(0, self.amount));
    if here.health == 0 {
        destroy_brush(world, here, self.bsp, self.collision, self.player, self.state, True);
    }
}

impl BlastBrush.begin with World entry {
    self.world = here;
    visit [here ->:HasBrush:->];
}

impl BlastBrush.hit with BrushObject entry {
    world = self.world;
    if world is None or not here.active or here.destroyed or not here.shootable {
        return;
    }
    distance = here.center.sub(self.origin).length();
    if distance >= self.radius {
        return;
    }
    trace = self.collision.trace(self.origin, here.center, exclude=here.hulls, point=True);
    if trace.start_solid or trace.fraction < 1.0 {
        return;
    }
    if self.energy_burst {
        owner_sight = self.collision.trace(
            self.player.pos, here.center, exclude=here.hulls, point=True
        );
        if owner_sight.start_solid or owner_sight.fraction < 1.0 {
            return;
        }
    }
    strength = blast_strength(self.bsp.game, self.amount, self.radius, distance, self.energy_burst);
    here.health = max(0, here.health - int(strength));
    if here.health == 0 {
        destroy_brush(world, here, self.bsp, self.collision, self.player, self.state, True);
    }
}
