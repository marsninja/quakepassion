impl volume_center(volume: CollisionMap) -> Vec3 | None {
    if not volume.bounds {
        return None;
    }
    box = volume.bounds[0];
    return box.mins.add(box.maxs).scale(0.5);
}

impl trigger_reaching(world: World, goal: Signal) -> TouchTrigger | None {
    frontier = [goal];
    seen: list[Signal] = [goal];
    depth = 0;
    while frontier and depth < 12 {
        next_frontier: list[Signal] = [];
        for signal in frontier {
            for source in [signal <-:Targets:<-][?:Signal] {
                if source not in seen {
                    seen.append(source);
                    next_frontier.append(source);
                }
            }
        }
        frontier = next_frontier;
        depth += 1;
    }
    for trigger in [world ->:HasTrigger:->][?:TouchTrigger] {
        source = trigger.signal;
        if source is not None and source in seen and trigger.players and trigger.touchable {
            return trigger;
        }
    }
    return None;
}

impl settle(app: App, frames: int) -> list[float] {
    times: list[float] = [];
    for i in range(frames) {
        started = time.time();
        app.step();
        times.append((time.time() - started) * 1000.0);
    }
    return times;
}

impl follow(app: App, game: str, name: str, spot: str, which: int, frames: int) -> str {
    app.load_destination(game, name, spot);
    app.player.god_mode = True;
    app.skip_time = True;
    exits = [app.world ->:HasExit:->][?:LevelExit];
    target = exits[which];
    placed = False;
    facing = Vec3();
    if target.contact {
        center = volume_center(target.volume);
        if center is not None {
            app.player.pos = center.add(Vec3(z=app.level.collision.eye_height));
            placed = True;
        }
    } else {
        trigger = trigger_reaching(app.world, target.activation);
        if trigger is not None {
            center = volume_center(trigger.volume);
            if center is not None {
                facing = trigger.facing;
                stand = center;
                found = False;
                for back in [24.0, 48.0, 72.0, 96.0, 0.0] {
                    for rise in [0.0, 16.0, 32.0, -16.0] {
                        candidate = center.sub(facing.scale(back)).add(Vec3(z=rise));
                        if not found
                            and not app.level.collision.trace(candidate, candidate).start_solid
                        {
                            stand = candidate;
                            found = True;
                        }
                    }
                }
                app.player.pos = stand.add(Vec3(z=app.level.collision.eye_height));
                placed = True;
            }
        }
    }
    armed = "";
    if not target.contact {
        gate = trigger_reaching(app.world, target.activation);
        if gate is not None
            and gate.signal is not None
            and gate.signal.armable
            and not gate.signal.armed
        {
            for feeder in [gate.signal <-:Targets:<-][?:Signal] {
                for press in range(max(1, feeder.remaining)) {
                    feeder spawn Fire(emit=False, inventory=app.player.inventory);
                }
            }
            armed = "armed, ";
        }
    }
    walking = facing.length() > 0.5;
    if walking {
        app.player.yaw = math.atan2(facing.y, facing.x);
        app.player.pitch = 0.0;
    }
    if not placed {
        target.activation.pending = 1;
    }
    for i in range(frames) {
        app.scripted = Intent(fire=i % 2 == 1, move=Vec3(y=1.0) if walking and i < 180 else Vec3());
        app.step();
        if app.stats_screen {
            app.stats_wait = 0.0;
        }
        if app.level.name != name or app.campaign_complete {
            app.scripted = Intent();
            return armed
                + ("touched " if placed else "fired ")
                + ("the end" if app.campaign_complete else app.level.name);
        }
    }
    app.scripted = Intent();
    return ("touched " if placed else "fired ") + "nothing";
}
