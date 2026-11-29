impl objective_item_box(item: Pickup) -> AABB {
    return AABB(
        mins=item.pos.sub(Vec3(x=32.0, y=32.0, z=32.0)),
        maxs=item.pos.add(Vec3(x=32.0, y=32.0, z=80.0)),
    );
}

impl objective_volume_center(trigger: TouchTrigger) -> Vec3 | None {
    if not trigger.volume.bounds {
        return None;
    }
    box = trigger.volume.bounds[0];
    return box.mins.add(box.maxs).scale(0.5);
}

impl objective_door_open(door: Door) -> bool {
    if door.kind == "platform" {
        return door.state != "locked";
    }
    if door_starts_open(door) {
        return door.position <= 0.01;
    }
    return door.position >= 0.99 or door.state in ["opening", "open"];
}

impl objective_mover(world: World, model: int) -> Door | None {
    for leader in [world ->:HasDoor:->][?:Door] {
        if leader.model == model {
            return leader;
        }
        for part in [leader ->:DoorMember:->][?:Door] {
            if part.model == model {
                return leader;
            }
        }
    }
    return None;
}

impl objective_owner_actions(world: World, source: Signal, why: str) -> list[Objective] {
    found: list[Objective] = [];
    for trigger in [world ->:HasTrigger:->][?:TouchTrigger] {
        if trigger.signal is not source
            or not trigger.enabled
            or (trigger.once and trigger.activations > 0)
        {
            continue;
        }
        middle = objective_volume_center(trigger);
        if middle is None {
            continue;
        }
        if trigger.health > 0 {
            found.append(
                Objective(
                    kind="shoot",
                    point=middle,
                    aim=middle,
                    why=why,
                    signal=source,
                    aim_box=trigger.volume.bounds[0] if trigger.volume.bounds else None,
                ),
            );
        } elif trigger.players and trigger.touchable {
            box = trigger.volume.bounds[0];
            found.append(Objective(kind="touch", point=middle, why=why, signal=source, box=box));
        }
    }
    for part in door_parts(world) {
        if part.activation is not source
            or part.kind != "button"
            or part.position > 0.0
            or part.state != "closed"
        {
            continue;
        }
        box = part.bounds;
        middle = box.mins.add(box.maxs).scale(0.5).add(part.rest);
        kind = "shoot" if part.health > 0 else "press";
        reach = AABB(
            mins=box.mins.add(part.rest).sub(BODY_REACH_BELOW),
            maxs=box.maxs.add(part.rest).add(BODY_REACH_ABOVE),
        );
        found.append(
            Objective(
                kind=kind,
                point=middle,
                aim=middle,
                why=why,
                signal=source,
                door=part,
                box=reach if kind == "press" else None,
            ),
        );
    }
    for part in door_parts(world) {
        if part.activation is not source
            or part.kind != "door"
            or not part.fire_on_start
            or part.state != "closed"
        {
            continue;
        }
        if part.health > 0 {
            box = part.bounds;
            middle = box.mins.add(box.maxs).scale(0.5).add(part.rest);
            found.append(
                Objective(
                    kind="shoot",
                    point=middle,
                    aim=middle,
                    why=why,
                    signal=source,
                    door=part,
                    aim_box=AABB(mins=box.mins.add(part.rest), maxs=box.maxs.add(part.rest)),
                ),
            );
        } elif part.automatic {
            middle = part.trigger.mins.add(part.trigger.maxs).scale(0.5);
            found.append(
                Objective(
                    kind="touch", point=middle, why=why, signal=source, door=part, box=part.trigger
                ),
            );
        }
    }
    for body in [world ->:HasOpponent:->][?:Opponent] {
        if body.activation is source and body.health > 0 {
            found.append(
                Objective(
                    kind="kill", point=body.pos, aim=body.pos, why=why, body=body, signal=source
                ),
            );
        }
    }
    for item in [world ->:HasPickup:->][?:Pickup] {
        if item.activation is source and item.active {
            found.append(
                Objective(
                    kind="pickup",
                    point=item.pos,
                    why=why,
                    item=item,
                    signal=source,
                    box=objective_item_box(item),
                ),
            );
        }
    }
    return found;
}

impl FindActions.trace with Signal entry {
    if here in self.seen or len(self.seen) > 64 {
        return;
    }
    self.seen.append(here);
    first = len(self.found);
    for trigger in [here <-:Activates:<-][?:TouchTrigger] {
        source = trigger.signal;
        if source is not None {
            self.found.extend(objective_owner_actions(self.world, source, self.why));
        }
    }
    behind: list[Signal] = [];
    for source in [here <-:Targets:<-][?:Signal] {
        self.found.extend(objective_owner_actions(self.world, source, self.why));
        behind.append(source);
    }
    if here.remaining > 0 {
        for objective in self.found[first:] {
            if objective.counter is None {
                objective.counter = here;
            }
        }
    }
    visit behind;
}

impl objective_key_items(world: World, key: str, why: str) -> list[Objective] {
    found: list[Objective] = [];
    for item in [world ->:HasPickup:->][?:Pickup] {
        if item.active and item.rule.kind == key {
            found.append(
                Objective(
                    kind="pickup", point=item.pos, why=why, item=item, box=objective_item_box(item)
                ),
            );
        }
    }
    return found;
}

impl objective_secret(world: World, model: int) -> Train | None {
    for train in [world ->:HasTrain:->][?:Train] {
        if train.model == model and train.kind == "secret" {
            return train;
        }
    }
    return None;
}

impl objective_secret_open(train: Train) -> bool {
    return train.motion.sub(secret_open_motion(train)).length() < 2.0;
}

impl secret_objectives(world: World, train: Train, model: int) -> list[Objective] {
    if train.motion.length() > 1.0 {
        return [];
    }
    why = "secret door " + str(model);
    middle = train.bounds.mins.add(train.bounds.maxs).scale(0.5);
    found: list[Objective] = [];
    if train.shootable {
        found.append(
            Objective(
                kind="shoot", point=middle, aim=middle, why=why, train=train, aim_box=train.bounds
            ),
        );
    }
    search = train.activation spawn FindActions(world=world, why=why);
    for action in search.found {
        action.train = train;
        found.append(action);
    }
    return found;
}

impl train_objectives(world: World, train: Train) -> list[Objective] {
    if train.running or train.started {
        return [];
    }
    search = train.activation spawn FindActions(world=world, why="train " + str(train.model));
    for action in search.found {
        action.mover = train.model;
    }
    return search.found;
}

impl mover_objectives(
    world: World, model: int, player: Player, resting: bool = False
) -> list[Objective] {
    leader = objective_mover(world, model);
    if leader is None {
        secret = objective_secret(world, model);
        found_secret = secret_objectives(world, secret, model) if secret is not None else [];
        for action in found_secret {
            action.mover = model;
        }
        return found_secret;
    }
    if leader.kind == "button" {
        return [];
    }
    found_all = mover_objectives_of(world, leader, model, player, resting);
    for action in found_all {
        action.mover = model;
    }
    return found_all;
}

impl mover_objectives_of(
    world: World, leader: Door, model: int, player: Player, resting: bool
) -> list[Objective] {
    why = "mover " + str(model);
    if resting and door_starts_open(leader) {
        if leader.position >= 0.99 {
            return [];
        }
    } elif objective_door_open(leader) {
        return [];
    }
    if leader.keys and not leader.unlocked {
        missing = [key for key in leader.keys if quantity(player.inventory, key) <= 0];
        if not missing {
            return [];
        }
        found: list[Objective] = [];
        for key in missing {
            found.extend(objective_key_items(world, key, why + " needs " + key));
        }
        return found;
    }
    if leader.health > 0 {
        box = leader.bounds;
        middle = box.mins.add(box.maxs).scale(0.5).add(leader.rest);
        return [
            Objective(
                kind="shoot",
                point=middle,
                aim=middle,
                why=why,
                door=leader,
                aim_box=AABB(mins=box.mins.add(leader.rest), maxs=box.maxs.add(leader.rest)),
            ),
        ];
    }
    if leader.automatic and leader.kind != "platform" {
        return [];
    }
    if leader.kind == "platform" and leader.state != "locked" {
        return [];
    }
    search = leader.activation spawn FindActions(world=world, why=why);
    for action in search.found {
        if action.door is None {
            action.door = leader;
        }
    }
    return search.found;
}

impl mover_blocked(world: World, model: int, player: Player) -> bool {
    leader = objective_mover(world, model);
    if leader is None {
        secret = objective_secret(world, model);
        return secret is not None and not objective_secret_open(secret);
    }
    if leader.kind == "button" {
        return False;
    }
    if objective_door_open(leader) {
        return False;
    }
    if leader.keys and not leader.unlocked {
        return len([key for key in leader.keys if quantity(player.inventory, key) <= 0]) > 0;
    }
    if leader.health > 0 {
        return True;
    }
    if leader.kind == "platform" {
        return leader.state == "locked";
    }
    return not leader.automatic;
}

impl exit_objectives(world: World, portal: LevelExit) -> list[Objective] {
    search = portal.activation spawn FindActions(world=world, why="exit to " + portal.destination);
    return search.found;
}
