impl BotCharacter.accuracy_for(weapon: str) -> float {
    return self.accuracy[weapon] if weapon in self.accuracy else self.aim_accuracy;
}

impl BotCharacter.skill_for(weapon: str) -> float {
    return self.leading[weapon] if weapon in self.leading else self.aim_skill;
}

impl bot_skill(skill: int) -> float {
    return float(max(1, min(5, skill + 1)));
}

impl bot_handicap(skill: float) -> int {
    if skill < 2.0 {
        return 50;
    }
    if skill < 3.0 {
        return 70;
    }
    if skill < 4.0 {
        return 90;
    }
    return 100;
}

impl ActivateGoal.enable_areas(mesh: NavMesh, enable: bool) {
    if self.areas_disabled != enable {
        return;
    }
    for area in self.areas {
        mesh.enable_area(area, enable);
    }
    self.areas_disabled = not enable;
}

impl ActivateState.top -> ActivateGoal | None {
    return self.stack[len(self.stack) - 1] if self.stack else None;
}

impl ActivateState.pop(mesh: NavMesh, now: float) -> bool {
    if not self.stack {
        return False;
    }
    done = self.stack.pop();
    done.enable_areas(mesh, True);
    self.used[done.entity] = now;
    return True;
}

impl ActivateState.push(goal: ActivateGoal) -> bool {
    if len(self.stack) >= MAX_ACTIVATESTACK {
        return False;
    }
    self.stack.append(goal);
    return True;
}

impl ActivateState.clear(mesh: NavMesh, now: float) {
    while self.pop(mesh, now) {}
}

impl ActivateState.going_to(entity: int, now: float) -> bool {
    for waiting in self.stack {
        if waiting.time >= now and waiting.entity == entity {
            return True;
        }
    }
    return self.used.get(entity, -1000.0) > now - 2.0;
}

impl entity_visible(collision: CollisionMap, eye: Vec3, origin: Vec3) -> bool {
    for rise in [4.0, -20.0, 36.0] {
        sight = collision.trace_point(eye, origin.add(Vec3(z=rise)));
        if not sight.start_solid and sight.fraction >= 1.0 {
            return True;
        }
    }
    return False;
}

impl enemy_view(distance: float, alarmed: bool) -> float {
    if alarmed {
        return 360.0;
    }
    near = min(distance * distance, 810.0 * 810.0);
    return 90.0 + near / (810.0 * 9.0);
}

impl bot_aggression(inventory: list[int], weapon: int) -> float {
    if inventory[INVENTORY_QUAD] > 0 and (weapon != 1 or inventory[ENEMY_HORIZONTAL_DIST] < 80) {
        return 70.0;
    }
    if inventory[ENEMY_HEIGHT] > 200 {
        return 0.0;
    }
    if inventory[INVENTORY_HEALTH] < 60 {
        return 0.0;
    }
    if inventory[INVENTORY_HEALTH] < 80 and inventory[INVENTORY_ARMOR] < 40 {
        return 0.0;
    }
    for choice in [
        (INVENTORY_BFG10K, INVENTORY_BFGAMMO, 7, 100.0),
        (INVENTORY_RAILGUN, INVENTORY_SLUGS, 5, 95.0),
        (INVENTORY_LIGHTNING, INVENTORY_LIGHTNINGAMMO, 50, 90.0),
        (INVENTORY_ROCKETLAUNCHER, INVENTORY_ROCKETS, 5, 90.0),
        (INVENTORY_PLASMAGUN, INVENTORY_CELLS, 40, 85.0),
        (INVENTORY_GRENADELAUNCHER, INVENTORY_GRENADES, 10, 80.0),
        (INVENTORY_SHOTGUN, INVENTORY_SHELLS, 10, 50.0),
    ] {
        if inventory[choice[0]] > 0 and inventory[choice[1]] > choice[2] {
            return choice[3];
        }
    }
    return 0.0;
}

impl wants_to_retreat(inventory: list[int], weapon: int) -> bool {
    return bot_aggression(inventory, weapon) < 50.0;
}

impl wants_to_chase(inventory: list[int], weapon: int) -> bool {
    return bot_aggression(inventory, weapon) > 50.0;
}

impl can_rocket_jump(bot: Actor, mind: BotCharacter) -> bool {
    inventory = bot.inventory;
    if quantity(inventory, "weapon_rocketlauncher") <= 0 or quantity(inventory, "rockets") < 3 {
        return False;
    }
    if empowered(bot, "quad") or bot.health < 60 {
        return False;
    }
    if bot.health < 90 and bot.armor < 40 {
        return False;
    }
    return mind.weapon_jumping >= 0.5;
}

impl bot_travel_flags(
    bot: Actor, mind: BotCharacter, liquid: int, rocket_jumps: bool = True
) -> int {
    flags = TFL_DEFAULT;
    if liquid in [2, 3] {
        flags |= TFL_LAVA | TFL_SLIME;
    }
    if rocket_jumps and can_rocket_jump(bot, mind) {
        flags |= TFL_ROCKETJUMP;
    }
    return flags;
}
