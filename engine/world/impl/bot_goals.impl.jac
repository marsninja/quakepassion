impl BotItems.info_for(classname: str) -> ItemInfo | None {
    for info in self.infos {
        if info.classname == classname {
            return info;
        }
    }
    return None;
}

impl init_camp_spots(items: BotItems, mesh: NavMesh, entities: list[MapEntity]) -> int {
    count = 0;
    for entity in entities {
        fields = entity.fields;
        if fields.get("classname", "") != "info_camp" {
            continue;
        }
        parts = fields.get("origin", "0 0 0").split();
        if len(parts) != 3 {
            continue;
        }
        origin = Vec3(x=float(parts[0]), y=float(parts[1]), z=float(parts[2]));
        area = mesh.aas.area_at(origin);
        if area == 0 {
            continue;
        }
        items +>:HasCampSpot:+> CampSpot(
            origin=origin,
            area=area,
            name=fields.get("message", ""),
            range=atof(fields.get("range", "0")),
            weight=atof(fields.get("weight", "0")),
            hold=atof(fields.get("wait", "0")),
            random=atof(fields.get("random", "0")),
        );
        count += 1;
    }
    return count;
}

impl NearestCampSpot.survey with BotItems entry {
    visit [here ->:HasCampSpot:->];
}

impl NearestCampSpot.rate with CampSpot entry {
    t = area_travel_time(self.mesh, self.area, self.origin, here.area, TFL_DEFAULT);
    if t > 0 and t < self.best_time {
        self.best_time = t;
        self.best = here;
    }
}

impl bot_items(world: World) -> BotItems | None {
    found = [world ->:HasBotItems:->][?:BotItems];
    return found[0] if found else None;
}

impl GoalState.top -> BotGoal | None {
    return self.stack[len(self.stack) - 1] if self.stack else None;
}

impl GoalState.second -> BotGoal | None {
    return self.stack[len(self.stack) - 2] if len(self.stack) > 1 else None;
}

impl GoalState.push(goal: BotGoal) {
    self.stack.append(goal);
}

impl GoalState.pop {
    if self.stack {
        self.stack.pop();
    }
}

impl GoalState.empty {
    self.stack = [];
}

impl GoalState.avoid_time(number: int, now: float) -> float {
    until = self.avoid.get(number, 0.0);
    return until - now if until >= now else 0.0;
}

impl GoalState.add_avoid(number: int, seconds: float, now: float) {
    self.avoid[number] = now + seconds;
}

impl GoalState.reset_avoid {
    self.avoid = {};
}

impl item_avoid_time(item: LevelItem) -> float {
    if item.timeout > 0.0 {
        return AVOID_DROPPED_TIME;
    }
    respawn = item.info.respawntime if item.info.respawntime > 0.0 else AVOID_DEFAULT_TIME;
    return max(AVOID_MINIMUM_TIME, respawn);
}

impl item_goal(item: LevelItem) -> BotGoal {
    return BotGoal(
        origin=item.goal_origin,
        area=item.goal_area,
        mins=item.info.mins,
        maxs=item.info.maxs,
        number=item.number,
        flags=GFL_ITEM | (GFL_DROPPED if item.timeout > 0.0 else 0),
        item=item,
    );
}

impl resting_goal_area(mesh: NavMesh, collision: CollisionMap, origin: Vec3) -> tuple[int, Vec3] {
    floor = collision.trace(origin.add(Vec3(z=0.25)), origin.sub(Vec3(z=50.0)));
    spot = origin if floor.start_solid else floor.end;
    return (mesh.locate(spot), spot);
}

impl floating_item(collision: CollisionMap, info: ItemInfo, origin: Vec3) -> bool {
    lowest = origin.add(Vec3(z=info.mins.z));
    floor = collision.trace_point(lowest, lowest.sub(Vec3(z=32.0)));
    return not floor.start_solid and floor.fraction >= 1.0;
}

impl add_level_item(
    items: BotItems, pickup: Pickup, mesh: NavMesh, collision: CollisionMap, pad_area: int
) -> LevelItem | None {
    info = items.info_for(pickup.rule.classname);
    if info is None {
        return None;
    }
    item = LevelItem(
        number=items.next_number, info=info, pickup=pickup, origin=pickup.pos.add(Vec3())
    );
    items.next_number += 1;
    if pad_area > 0 {
        item.goal_area = pad_area;
        item.goal_origin = pickup.pos.add(Vec3());
    } else {
        found = resting_goal_area(mesh, collision, pickup.pos);
        item.goal_area = found[0];
        item.goal_origin = found[1];
    }
    items +>:HasLevelItem:+> item;
    return item;
}

impl UpdateLevelItems.update with BotItems entry {
    here.clock += self.dt;
    for item in [here ->:HasLevelItem:->][?:LevelItem] {
        self.known.append(item.pickup);
        if item.timeout > 0.0 and item.timeout < here.clock {
            here del ->:HasLevelItem:-> item;
            continue;
        }
        if not item.linked and item.pickup.active {
            item.linked = True;
        }
    }
    world = self.world;
    if world is None or world.item_serial == here.serial {
        return;
    }
    waiting = False;
    for pickup in [world ->:HasPickup:->][?:Pickup] {
        if not pickup.dropped or pickup in self.known {
            continue;
        }
        if in_flight(pickup) {
            waiting = True;
            continue;
        }
        item = add_level_item(here, pickup, self.mesh, self.collision, 0);
        if item is None {
            continue;
        }
        item.linked = True;
        item.timeout = here.clock + DROPPED_TIMEOUT;
        if item.goal_area > 0
            and self.mesh.aas.areas[item.goal_area].contents & AREACONTENTS_JUMPPAD_AREA
        {
            here del ->:HasLevelItem:-> item;
        }
    }
    if not waiting {
        here.serial = world.item_serial;
    }
}

impl ChooseItemGoal.survey with BotItems entry {
    self.exits = [self.mesh.areas[self.area] ->:Exits:->][?:Passage];
    ltg = self.ltg;
    if self.max_time > 0.0 and ltg is not None {
        self.ltg_time = area_travel_time(self.mesh, self.area, self.origin, ltg.area, self.flags);
    }
    visit [here ->:HasLevelItem:->];
}

impl ChooseItemGoal.rate with LevelItem entry {
    if not here.linked or here.goal_area == 0 {
        return;
    }
    number = self.numbers.get(here.info.classname, -1);
    if number < 0 {
        return;
    }
    weight = self.weights.undecided(self.inventory, number, self.dice);
    if here.timeout > 0.0 {
        weight += DROPPED_WEIGHT;
    }
    if weight <= 0.0 {
        return;
    }
    t = exits_travel_time(
        self.mesh, self.area, self.exits, self.origin, here.goal_area, self.flags
    );
    if t <= 0 or (self.max_time > 0.0 and float(t) >= self.max_time) {
        return;
    }
    if self.goals.avoid_time(here.number, self.now) - float(t) * 0.009 > 0.0 {
        return;
    }
    weight /= float(t) * TRAVELTIME_SCALE;
    if weight <= self.best_weight {
        return;
    }
    ltg = self.ltg;
    if self.max_time > 0.0 {
        back = 0;
        if ltg is not None and here.timeout <= 0.0 {
            back = area_travel_time(
                self.mesh, here.goal_area, here.goal_origin, ltg.area, self.flags
            );
        }
        if back > self.ltg_time {
            return;
        }
    }
    self.best_weight = weight;
    self.best = here;
}

impl choose_item_goal(
    items: BotItems,
    weights: WeightConfig,
    numbers: dict[str, int],
    inventory: list[int],
    dice: WeightDice,
    goals: GoalState,
    mesh: NavMesh,
    origin: Vec3,
    flags: int,
    max_time: float = 0.0,
    ltg: BotGoal | None = None,
) -> bool {
    area = mesh.locate(origin);
    if area == 0 or mesh.aas.areas[area].reach_count == 0 {
        area = goals.last_area;
    }
    goals.last_area = area;
    if area == 0 {
        return False;
    }
    choice = items spawn ChooseItemGoal(
        weights=weights,
        numbers=numbers,
        inventory=inventory,
        dice=dice,
        goals=goals,
        mesh=mesh,
        origin=origin,
        area=area,
        flags=flags,
        now=items.clock,
        max_time=max_time,
        ltg=ltg,
    );
    best = choice.best;
    if best is None {
        return False;
    }
    goals.add_avoid(best.number, item_avoid_time(best), items.clock);
    goals.push(item_goal(best));
    return True;
}

impl touching_goal(origin: Vec3, goal: BotGoal) -> bool {
    low = goal.origin.add(goal.mins).sub(Vec3(x=15.0, y=15.0, z=32.0));
    high = goal.origin.add(goal.maxs).add(Vec3(x=15.0, y=15.0, z=24.0));
    return origin.x >= low.x
        and origin.x <= high.x
        and origin.y >= low.y
        and origin.y <= high.y
        and origin.z >= low.z
        and origin.z <= high.z;
}

impl reached_goal(
    goal: BotGoal,
    goals: GoalState,
    origin: Vec3,
    eye: Vec3,
    area: int,
    swimming: bool,
    collision: CollisionMap,
    now: float,
    air_time: float = -1000.0,
) -> bool {
    if goal.flags & GFL_AIR {
        return touching_goal(origin, goal) or air_time > now - 1.0;
    }
    item = goal.item;
    if goal.flags & GFL_ITEM == 0 or item is None {
        return touching_goal(origin, goal);
    }
    if touching_goal(origin, goal) {
        if goal.flags & GFL_DROPPED == 0 {
            goals.add_avoid(goal.number, item_avoid_time(item), now);
        }
        return True;
    }
    middle = goal.origin.add(goal.mins);
    sight = collision.trace_point(eye, middle);
    if not sight.start_solid and sight.fraction >= 1.0 and not item.pickup.active {
        return True;
    }
    if area == goal.area
        and origin.x > goal.origin.x + goal.mins.x
        and origin.x < goal.origin.x + goal.maxs.x
        and origin.y > goal.origin.y + goal.mins.y
        and origin.y < goal.origin.y + goal.maxs.y
        and not swimming
    {
        return True;
    }
    return False;
}

impl air_goal(collision: CollisionMap, liquids: LiquidSpace, mesh: NavMesh, origin: Vec3) -> BotGoal
    | None {
    mins = Vec3(x=-15.0, y=-15.0, z=-2.0);
    maxs = Vec3(x=15.0, y=15.0, z=2.0);
    rise = collision.for_body(collision.eye_height, 0.0, mins, maxs).trace(
        origin, origin.add(Vec3(z=1000.0))
    );
    drop = liquids spawn TraceLiquid(start=rise.end, finish=origin, mins=mins, maxs=maxs);
    surface = drop.result;
    if surface.fraction <= 0.0 {
        return None;
    }
    area = mesh.locate(surface.end);
    if area == 0 {
        area = mesh.locate(surface.end.add(Vec3(z=10.0)));
    }
    if area == 0 {
        return None;
    }
    return BotGoal(
        origin=surface.end.sub(Vec3(z=2.0)),
        area=area,
        mins=Vec3(x=-15.0, y=-15.0, z=-1.0),
        maxs=Vec3(x=15.0, y=15.0, z=1.0),
        flags=GFL_AIR,
    );
}

impl jump_pad_area(
    collision: CollisionMap, info: ItemInfo, origin: Vec3, pads: list[tuple[Vec3, Vec3, int]]
) -> int {
    low = origin.add(info.mins).sub(Vec3(x=15.0, y=15.0, z=32.0));
    high = origin.add(info.maxs).add(Vec3(x=15.0, y=15.0, z=24.0));
    for pad in pads {
        position = pad[0].add(Vec3(z=0.125));
        velocity = pad[1].add(Vec3());
        steps = 0;
        while steps < 360 {
            velocity.z -= 800.0 / 120.0;
            after = position.add(velocity.scale(1.0 / 120.0));
            if after.x >= low.x
                and after.x <= high.x
                and after.y >= low.y
                and after.y <= high.y
                and after.z >= low.z
                and after.z <= high.z
            {
                return pad[2];
            }
            hit = collision.trace(position, after);
            if hit.start_solid or hit.fraction < 1.0 {
                break;
            }
            position = after;
            steps += 1;
        }
    }
    return 0;
}
