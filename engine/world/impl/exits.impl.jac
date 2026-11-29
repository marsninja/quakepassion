impl ExitTick.begin with World entry {
    if self.dt > 0.0 and self.touching {
        visit [here ->:HasExit:->];
    }
}

impl ExitTick.check with LevelExit entry {
    if self.dt <= 0.0 or not self.touching or self.request {
        return;
    }
    here.cooldown = max(0.0, here.cooldown - self.dt);
    if here.cooldown > 0.0 or not here.activation.enabled {
        return;
    }
    active = here.activation.pending > 0;
    here.activation.pending = 0;
    touched = False;
    if here.contact {
        hit = here.volume.trace(self.start, self.finish);
        touched = hit.start_solid or hit.fraction < 1.0;
    }
    if active or touched {
        self.request = here.destination;
        self.intermission = here.intermission;
        here.cooldown = 1.0;
    }
    if touched {
        fired = here.activation spawn Fire(inventory=self.inventory);
        self.message = fired.message;
        self.cues.extend(fired.cues);
    }
}

impl exit_cinematic(request: str) -> str {
    name = request.split("$")[0];
    if "+" in name {
        prefix = name.split("+")[0];
        if prefix.startswith("*") {
            prefix = prefix[1:];
        }
        if prefix.endswith(".cin") and "/" not in prefix and "\\" not in prefix {
            return prefix;
        }
    }
    return "";
}

impl exit_map(request: str) -> str {
    name = request.split("$")[0];
    if "+" in name {
        name = name.split("+")[-1];
    }
    if name.startswith("*") {
        name = name[1:];
    }
    if name.endswith(".pcx") and "/" not in name and "\\" not in name {
        return name;
    }
    if not name or "/" in name or "\\" in name or "." in name {
        raise ValueError("Invalid destination map");
    }
    return name;
}

impl exit_spawn(request: str) -> str {
    parts = request.split("$");
    if len(parts) > 2 {
        raise ValueError("Invalid destination spawnpoint");
    }
    return parts[1] if len(parts) == 2 else "";
}

impl load_exits(world: World, bsp: Bsp) -> CollisionMap {
    volumes = CollisionMap();
    if bsp.game == "q1" {
        volumes = build_collision(bsp, triggers=True);
    }
    for index in range(len(bsp.entities)) {
        fields = bsp.entities[index].fields;
        kind = fields.get("classname", "");
        contact = bsp.game == "q1" and kind == "trigger_changelevel";
        if not contact and not (bsp.game == "q2" and kind == "target_changelevel") {
            continue;
        }
        destination = fields.get("map", "");
        if not destination {
            note_chain(world, index, "exit without a map");
            continue;
        }
        try {
            exit_map(destination);
            exit_spawn(destination);
        } except ValueError {
            note_chain(world, index, "exit with an invalid map " + destination);
            continue;
        }
        signal = Signal(entities=[index]);
        portal = LevelExit(
            destination=destination,
            activation=signal,
            contact=contact,
            intermission=not (contact and atoi(fields.get("spawnflags", "0")) & 1 != 0),
        );
        if contact {
            model = fields.get("model", "");
            if model.startswith("*") {
                portal.volume = trigger_volume(volumes, int(model[1:]));
            }
            if not portal.volume.hulls {
                note_chain(world, index, "exit without a trigger volume");
                continue;
            }
        }
        world +>:HasSignal:+> signal;
        world +>:HasExit:+> portal;
    }
    return volumes;
}
