impl toss_crandom(world: World) -> float {
    roll = ((world.item_serial + 1) * 1103515245 + 12345) % 2147483647;
    return float(roll) / 2147483647.0 * 2.0 - 1.0;
}

impl drop_kind(rule: PickupRule) -> str {
    return rule.powerup if rule.kind == "powerup" else rule.kind;
}

impl place_drop(world: World, drop: ItemDrop, origin: Vec3, yaw: float, area: Area | None) -> Pickup
    | None {
    models = [drop ->:DropsAs:->][?:ModelResource];
    if not models {
        return None;
    }
    item = Pickup(rule=drop.rule, pos=origin, yaw=yaw, dropped=True, lifetime=DROP_LIFETIME);
    item.visual = attach_model(item, models[0]);
    for extra in models[1:] {
        item.visual +>:UsesModel:+> extra;
    }
    item.visual.spin = drop.spin;
    item.visual.bob = drop.bob;
    if area is not None {
        move_to_area(item, area);
    }
    world +>:HasPickup:+> item;
    world.item_serial += 1;
    return item;
}

impl drop_item(
    world: World,
    actor: Player,
    drop: ItemDrop,
    yaw: float,
    collision: CollisionMap,
    area: Area,
    eye_height: float,
) -> Pickup | None {
    velocity = Vec3(
        x=math.cos(yaw) * 150.0, y=math.sin(yaw) * 150.0, z=200.0 + toss_crandom(world) * 50.0
    );
    item = place_drop(world, drop, actor.pos.sub(Vec3(z=eye_height)), yaw, area);
    if item is None {
        return None;
    }
    flight = Flight(velocity=velocity);
    world +>:HasFlight:+> flight;
    flight +>:Carries:+> item;
    return item;
}

impl dropped_items(world: World) -> list[Pickup] {
    return [item for item in [world ->:HasPickup:->][?:Pickup] if item.dropped];
}

impl flight_of(item: Pickup) -> Flight | None {
    carriers = [item <-:Carries:<-][?:Flight];
    return carriers[0] if carriers else None;
}

impl restore_drop(
    world: World,
    kind: str,
    origin: Vec3,
    yaw: float,
    area: Area | None,
    lifetime: float,
    duration: float,
    velocity: Vec3 | None = None,
) -> Pickup | None {
    for drop in [world ->:HasItemDrop:->][?:ItemDrop] {
        if drop.kind != kind {
            continue;
        }
        item = place_drop(world, drop, origin, yaw, area);
        if item is None {
            return None;
        }
        item.lifetime = lifetime;
        item.duration = duration;
        if velocity is not None {
            flight = Flight(velocity=velocity);
            world +>:HasFlight:+> flight;
            flight +>:Carries:+> item;
        }
        return item;
    }
    return None;
}

impl TossTick.sweep(start: Vec3, finish: Vec3) -> Trace {
    if self.game != "q3" {
        return self.collision.trace_point(start, finish);
    }
    view = self.clipped;
    if view is None {
        view = self.collision.for_body(0.0, 0.0, Vec3(), Vec3());
        self.clipped = view;
    }
    return view.trace(start, finish);
}

impl TossTick.begin with World entry {
    self.world = here;
    if self.dt > 0.0 {
        visit [here ->:HasFlight:->];
    }
}

impl TossTick.fly with Flight entry {
    world = self.world;
    items = [here ->:Carries:->][?:Pickup];
    if world is None {
        return;
    }
    if not items or not items[0].active {
        self.settle(world, here);
        return;
    }
    item = items[0];
    here.velocity.z -= 800.0 * self.dt;
    bottom = item.pos.sub(Vec3(z=ITEM_RADIUS));
    finish = bottom.add(here.velocity.scale(self.dt));
    trace = self.sweep(bottom, finish);
    if trace.start_solid {
        self.settle(world, here);
        return;
    }
    item.pos = bottom.lerp(finish, trace.fraction).add(Vec3(z=ITEM_RADIUS));
    world.item_serial += 1;
    if trace.fraction >= 1.0 {
        return;
    }
    if trace.normal.z > 0.0 {
        item.pos = item.pos.add(Vec3(z=here.rest_lift));
        self.settle(world, here);
        return;
    }
    item.pos = item.pos.add(trace.normal);
    here.velocity = Vec3();
}

impl TossTick.settle(world: World, flight: Flight) {
    end_flight(world, flight);
}

impl end_flight(world: World, flight: Flight) {
    for link in [edge flight ->:Carries:->] {
        del link;
    }
    world del --> flight;
}

impl let_fall(world: World, item: Pickup, velocity: Vec3 | None = None) {
    flight = Flight(velocity=velocity if velocity is not None else Vec3(), rest_lift=0.0);
    world +>:HasFlight:+> flight;
    flight +>:Carries:+> item;
}

impl in_flight(item: Pickup) -> bool {
    return bool([item <-:Carries:<-]);
}

impl toss_items(
    world: World, actor: Player, weapon: str, collision: CollisionMap, eye_height: float
) -> list[Pickup] {
    dropped: list[Pickup] = [];
    drops = [world ->:HasItemDrop:->][?:ItemDrop];
    areas = [actor ->:In:->][?:Area];
    if not drops or not areas {
        return dropped;
    }
    table: dict[str, ItemDrop] = {};
    for drop in drops {
        table[drop.kind] = drop;
    }
    key = "weapon_" + weapon;
    if weapon not in ["", "gauntlet", "machinegun"] and key in table {
        rule = table[key].rule;
        if not rule.ammo or quantity(actor.inventory, rule.ammo) > 0 {
            item = drop_item(world, actor, table[key], actor.yaw, collision, areas[0], eye_height);
            if item is not None {
                dropped.append(item);
            }
        }
    }
    angle = 45.0;
    for power in [actor ->:Empowered:->][?:Powerup] {
        if power.kind not in DROPPED_POWERUPS or power.remaining <= 0.0 or power.kind not in table {
            continue;
        }
        item = drop_item(
            world,
            actor,
            table[power.kind],
            actor.yaw + math.radians(angle),
            collision,
            areas[0],
            eye_height,
        );
        if item is not None {
            item.duration = max(1.0, float(int(power.remaining)));
            dropped.append(item);
        }
        angle += 45.0;
        power.remaining = 0.0;
    }
    return dropped;
}
