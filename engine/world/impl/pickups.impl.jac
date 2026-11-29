impl RaiseCapacity.begin with Inventory entry {
    slots = [slot for slot in [here ->:InventorySlot:->][?:ItemStack] if slot.kind == self.kind];
    if not slots {
        slot = ItemStack(kind=self.kind, capacity=self.capacity);
        here +>:InventorySlot:+> slot;
        return;
    }
    for slot in slots {
        slot.capacity = max(slot.capacity, self.capacity);
    }
}

impl ItemTeam.pick(members: list[Pickup]) -> Pickup | None {
    if not members {
        return None;
    }
    self.seed = (self.seed * 48271) % 2147483647;
    return members[self.seed % len(members)];
}

impl start_item_team(team: ItemTeam) -> Pickup | None {
    members = [team ->:TeamMember:->][?:Pickup];
    chosen = team.pick(members);
    for item in members {
        item.benched = item is not chosen;
        if item.benched {
            item.active = False;
            item.remaining = 0.0;
            item.visual.visible = False;
        }
    }
    return chosen;
}

impl respawn_wait(item: Pickup) -> float {
    if item.jitter <= 0.0 {
        return item.respawn;
    }
    item.seed = (item.seed * 48271) % 2147483647;
    spread = (float(item.seed) / 2147483647.0 * 2.0 - 1.0) * item.jitter;
    return max(1.0, item.respawn + spread);
}

impl item_view(collision: CollisionMap, game: str) -> CollisionMap {
    if game == "q1" {
        return collision.for_body(0.0);
    }
    return collision.for_body(
        0.0, 0.0, Vec3(x=-15.0, y=-15.0, z=-15.0), Vec3(x=15.0, y=15.0, z=15.0), "solid"
    );
}

impl item_lift(game: str, rule: PickupRule) -> Vec3 {
    if game == "q1" {
        return Vec3(x=-16.0 - rule.mins.x, y=-16.0 - rule.mins.y, z=-24.0 - rule.mins.z);
    }
    return Vec3();
}

impl drop_to_floor(item: Pickup, view: CollisionMap, game: str, suspended: bool) -> Landing {
    lift = item_lift(game, item.rule);
    if game == "q1" {
        item.pos = item.pos.add(Vec3(z=6.0));
    }
    if game == "q3" and suspended {
        return Landing();
    }
    reach = 256.0 if game == "q1" else (128.0 if game == "q2" else 4096.0);
    origin = item.pos.sub(lift);
    bottom = origin.sub(Vec3(z=reach));
    if game == "q1" {
        fall = view.trace(origin, bottom, escape=True);
        if fall.fraction >= 1.0 or fall.all_solid {
            return Landing(kept=False);
        }
        item.pos = fall.end.add(lift);
        return Landing();
    }
    trace = view.trace(origin, bottom);
    if trace.start_solid {
        return Landing(kept=False);
    }
    item.pos = trace.end.add(lift);
    return Landing(falls=game == "q2" and trace.fraction >= 1.0);
}

impl remove_pickup(world: World, item: Pickup) {
    item.active = False;
    item.visual.visible = False;
    world del ->:HasPickup:-> item;
    for link in [edge item ->:In:->] {
        del link;
    }
    world.item_serial += 1;
}

impl touch_reach(game: str, rule: PickupRule, body_mins: Vec3, body_maxs: Vec3) -> AABB {
    if game == "q3" {
        return AABB(mins=Vec3(x=-50.0, y=-36.0, z=-36.0), maxs=Vec3(x=44.0, y=36.0, z=36.0));
    }
    low = Vec3(x=-16.0, y=-16.0, z=-16.0);
    high = Vec3(x=16.0, y=16.0, z=16.0);
    if game == "q1" {
        low = rule.mins.sub(Vec3(x=15.0, y=15.0));
        high = rule.mins.add(Vec3(x=47.0, y=47.0, z=56.0));
    }
    pad = Vec3(x=1.0, y=1.0, z=1.0);
    return AABB(mins=low.sub(body_maxs).sub(pad), maxs=high.sub(body_mins).add(pad));
}

impl pickup_contact(start: Vec3, finish: Vec3, reach: AABB) -> bool {
    a = [start.x, start.y, start.z];
    b = [finish.x, finish.y, finish.z];
    mins = [reach.mins.x, reach.mins.y, reach.mins.z];
    maxs = [reach.maxs.x, reach.maxs.y, reach.maxs.z];
    enter = 0.0;
    leave = 1.0;
    for axis in range(3) {
        delta = b[axis] - a[axis];
        if abs(delta) < 0.000001 {
            if a[axis] < mins[axis] or a[axis] > maxs[axis] {
                return False;
            }
        } else {
            first = (mins[axis] - a[axis]) / delta;
            second = (maxs[axis] - a[axis]) / delta;
            enter = max(enter, min(first, second));
            leave = min(leave, max(first, second));
            if enter > leave {
                return False;
            }
        }
    }
    return True;
}

impl PickupTick.touches(item: Pickup) -> bool {
    reach = touch_reach(
        self.game, item.rule, self.body_mins, self.body_maxs.sub(Vec3(z=self.top_drop))
    );
    return pickup_contact(
        self.start, self.finish, AABB(mins=item.pos.add(reach.mins), maxs=item.pos.add(reach.maxs))
    );
}

impl PickupTick.begin with World entry {
    self.world = here;
    if self.dt > 0.0 {
        if self.selected_only {
            visit self.targets;
        } else {
            visit [here ->:HasPickup:->];
        }
    }
}

impl PickupTick.collect with Pickup entry {
    if self.kinds and here.rule.kind not in self.kinds {
        return;
    }
    if here.activation.killed {
        here.active = False;
        here.waiting_for_use = True;
        here.visual.visible = False;
        return;
    }
    if here.activation.pending > 0 {
        here.activation.pending = 0;
        if here.activate_on_use {
            here.active = True;
            here.waiting_for_use = False;
            here.visual.visible = True;
            here.remaining = 0.0;
            here.activate_on_use = here.reusable_use;
        }
    }
    if here.waiting_for_use and not self.forced {
        return;
    }
    if here.dropped and self.advance_time {
        here.lifetime -= self.dt;
        world = self.world;
        if here.lifetime <= 0.0 and world is not None {
            remove_pickup(world, here);
            return;
        }
    }
    if not here.active and not self.forced {
        if not self.advance_time or here.benched {
            return;
        }
        if here.respawn <= 0.0 {
            return;
        }
        here.remaining = max(0.0, here.remaining - self.dt);
        if here.remaining > 0.0 {
            return;
        }
        teams = [here ->:InTeam:->][?:ItemTeam];
        if teams {
            chosen = teams[0].pick([teams[0] ->:TeamMember:->][?:Pickup]);
            if chosen is not None and chosen is not here {
                here.benched = True;
                chosen.benched = False;
                chosen.active = True;
                chosen.remaining = 0.0;
                chosen.visual.visible = True;
                return;
            }
        }
        here.active = True;
        here.visual.visible = True;
        if here.rule.respawn_sound {
            self.sounds.append(here.rule.respawn_sound);
        }
    }
    if not self.forced
        and (
            not self.touching
            or here.untouchable
            or self.player.health <= 0
            or not self.touches(here)
        )
    {
        return;
    }
    accepted = 0;
    rule = here.rule;
    if rule.kind == "powerup" {
        grant = self.player spawn GrantPowerup(
            kind=rule.powerup,
            duration=here.duration if here.duration > 0.0 else rule.duration,
            additive=rule.additive,
        );
        accepted = 1 if grant.granted is not None else 0;
    } elif rule.kind.startswith("holdable_") {
        if not any([quantity(self.player.inventory, kind) > 0 for kind in stored_kinds("q3")]) {
            change = self.player.inventory spawn AdjustInventory(
                kind=rule.kind, amount=1, capacity=1
            );
            accepted = change.accepted;
        }
    } elif rule.max_health_bonus > 0 {
        self.player.max_health += rule.max_health_bonus;
        if rule.kind == "adrenaline" and self.player.health < self.player.max_health {
            self.player.health = self.player.max_health;
        }
        accepted = 1;
    } elif rule.capacities or rule.grants {
        for kind in rule.capacities {
            self.player.inventory spawn RaiseCapacity(kind=kind, capacity=rule.capacities[kind]);
        }
        for kind in rule.grants {
            self.player.inventory spawn AdjustInventory(
                kind=kind, amount=rule.grants[kind], capacity=rule.capacities.get(kind, 200)
            );
        }
        accepted = 1;
    } elif rule.bitmask > 0 {
        old = quantity(self.player.inventory, rule.kind);
        self.player.inventory spawn AdjustInventory(
            kind=rule.kind, amount=(old | rule.bitmask) - old, capacity=rule.capacity
        );
        accepted = 1;
    } elif rule.kind == "health" {
        cap = rule.capacity
            if self.player.max_health >= 100
            else rule.capacity * self.player.max_health // 100;
        heal = self.player spawn Heal(amount=rule.amount, cap=cap);
        accepted = heal.restored;
        if rule.rot and heal.restored > 0 {
            rot = effect(self.player, "megahealth");
            if rot is None {
                rot = Powerup(kind="megahealth", remaining=-1.0);
                self.player +>:Empowered:+> rot;
            }
            rot.clock = -4.0;
        }
    } elif rule.kind == "armor" {
        old = self.player.armor;
        if rule.armor_mode == "shard" {
            self.player.armor = min(rule.capacity, old + rule.amount)
                if rule.capacity > 0
                else old + rule.amount;
            if self.player.armor_ratio <= 0.0 {
                self.player.armor_ratio = rule.armor_ratio;
                self.player.armor_capacity = max(self.player.armor_capacity, rule.amount);
            }
            accepted = self.player.armor - old;
        } elif rule.armor_mode == "add" {
            self.player.armor = min(rule.capacity, old + rule.amount);
            self.player.armor_capacity = rule.capacity;
            self.player.armor_ratio = rule.armor_ratio;
            accepted = self.player.armor - old;
        } elif rule.armor_mode == "salvage" {
            if old == 0 or rule.armor_ratio > self.player.armor_ratio {
                salvage = int(float(old) * self.player.armor_ratio / rule.armor_ratio);
                self.player.armor = min(rule.capacity, rule.amount + salvage);
                self.player.armor_capacity = rule.capacity;
                self.player.armor_ratio = rule.armor_ratio;
                accepted = 1;
            } elif self.player.armor_ratio > 0.0 {
                salvage = int(float(rule.amount) * rule.armor_ratio / self.player.armor_ratio);
                self.player.armor = min(self.player.armor_capacity, old + salvage);
                accepted = self.player.armor - old;
            }
        } elif rule.amount * rule.armor_ratio > self.player.armor * self.player.armor_ratio {
            self.player.armor = rule.amount;
            self.player.armor_capacity = rule.capacity;
            self.player.armor_ratio = rule.armor_ratio;
            accepted = 1;
        }
    } else {
        owned = quantity(self.player.inventory, rule.kind);
        change = self.player.inventory spawn AdjustInventory(
            kind=rule.kind, amount=rule.amount, capacity=rule.capacity
        );
        accepted = change.accepted;
        if rule.ammo and rule.ammo_amount > 0 {
            amount = rule.ammo_amount;
            if rule.topup {
                amount = max(1, rule.ammo_amount - quantity(self.player.inventory, rule.ammo));
                accepted = 1;
            }
            ammo = self.player.inventory spawn AdjustInventory(
                kind=rule.ammo, amount=amount, capacity=rule.ammo_capacity
            );
            accepted += ammo.accepted;
        }
        if accepted > 0 and rule.kind.startswith("weapon_") {
            self.weapons.append(rule.kind[7:]);
            if owned == 0 {
                self.fresh_weapons.append(rule.kind[7:]);
            }
        }
    }
    if accepted > 0 {
        here.active = False;
        here.remaining = respawn_wait(here);
        here.visual.visible = False;
        world = self.world;
        if here.dropped and world is not None {
            remove_pickup(world, here);
        }
        self.collected += 1;
        if rule.sound {
            self.sounds.append(rule.sound);
        }
        if rule.message {
            self.messages.append(rule.message);
        } elif rule.label {
            self.messages.append("You got the " + rule.label);
        }
        self.picked.append(rule);
        here.activation spawn Fire(inventory=self.player.inventory);
    }
}

impl load_pickup_signals(world: World, bsp: Bsp) {
    for index in range(len(bsp.entities)) {
        fields = bsp.entities[index].fields;
        kind = fields.get("classname", "");
        if kind.startswith("item_")
            or kind.startswith("key_")
            or kind.startswith("ammo_")
            or kind.startswith("weapon_")
            or (bsp.game == "q2" and kind == "target_spawner")
        {
            world +>:HasSignal:+> Signal(entities=[index]);
        }
    }
}
