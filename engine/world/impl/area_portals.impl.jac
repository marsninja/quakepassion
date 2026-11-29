impl chart_areas(world: World, bsp: Bsp, leaves: list[BspArea]) -> AreaMap | None {
    if bsp.game not in ["q2", "q3", "passion"] {
        return None;
    }
    count = len(bsp.areas);
    for leaf in bsp.leaves {
        count = max(count, leaf.area + 1);
    }
    chart = AreaMap(first=0 if bsp.game == "q3" else 1);
    if count <= chart.first {
        return None;
    }
    for index in range(count) {
        chart.areas.append(MapArea(index=index));
    }
    world +>:HasAreaMap:+> chart;
    for index in range(min(len(leaves), len(bsp.leaves))) {
        area = chart.area(bsp.leaves[index].area);
        if area is not None {
            leaves[index] +>:Within:+> area;
        }
    }
    return chart;
}

impl load_area_portals(
    world: World, bsp: Bsp, chart: AreaMap | None = None, probe: dyn AreaProbe | None = None
) {
    if bsp.game in ["q2", "passion"] {
        load_entity_portals(world, bsp, chart);
    } elif bsp.game == "q3" and chart is not None and probe is not None {
        load_door_portals(world, bsp, chart, probe);
    }
    if chart is not None {
        chart spawn FloodAreaConnections();
    }
}

impl load_entity_portals(world: World, bsp: Bsp, chart: AreaMap | None) {
    doors = [world ->:HasDoor:->][?:Door];
    for index in range(len(bsp.entities)) {
        fields = bsp.entities[index].fields;
        if fields.get("classname", "") != "func_areaportal" {
            continue;
        }
        activation = Signal(entities=[index]);
        world +>:HasSignal:+> activation;
        portal = AreaPortal(style=atoi(fields.get("style", "0")), activation=activation);
        world +>:HasAreaPortal:+> portal;
        if chart is not None {
            for area in range(min(len(bsp.areas), len(chart.areas))) {
                for link in bsp.areas[area] {
                    if link.portal == portal.style {
                        chart.areas[area] +>:Joins:+> portal;
                    }
                }
            }
        }
        name = fields.get("targetname", "");
        if not name {
            continue;
        }
        for door in doors {
            if door.entity < 0 or door.entity >= len(bsp.entities) {
                continue;
            }
            spawned = bsp.entities[door.entity].fields;
            if spawned.get("target", "") == name {
                flags = int(spawned.get("spawnflags", "0"));
                door +>:OpensPortal:start_open=flags & 1 != 0:+> portal;
            }
        }
    }
}

impl load_door_portals(world: World, bsp: Bsp, chart: AreaMap, probe: dyn AreaProbe) {
    margin = Vec3(x=1.0, y=1.0, z=1.0);
    for leader in [world ->:HasDoor:->][?:Door] {
        parts = [leader];
        parts.extend([leader ->:DoorMember:->][?:Door]);
        for part in parts {
            if part.entity < 0
                or part.entity >= len(bsp.entities)
                or part.model <= 0
                or part.model >= len(bsp.models)
            {
                continue;
            }
            fields = bsp.entities[part.entity].fields;
            box = model_bounds(bsp, part.model, mover_origin(fields));
            touched = probe.touching(box.mins.sub(margin), box.maxs.add(margin));
            if len(touched) < 2 {
                continue;
            }
            portal = AreaPortal();
            world +>:HasAreaPortal:+> portal;
            touched[0] +>:Joins:+> portal;
            touched[-1] +>:Joins:+> portal;
            leader +>:OpensPortal:start_open=atoi(fields.get("spawnflags", "0")) & 1 != 0:+> portal;
        }
    }
}

impl AreaPortalTick.begin with World entry {
    visit [here ->:HasAreaPortal:->];
    visit [here ->:HasAreaMap:->];
}

impl AreaPortalTick.settle with AreaPortal entry {
    was = here.open;
    if here.activation.pending % 2 == 1 {
        here.toggled = not here.toggled;
    }
    here.activation.pending = 0;
    links = [edge here <-:OpensPortal:<-];
    doors = [here <-:OpensPortal:<-][?:Door];
    if doors {
        here.open = False;
        for i in range(min(len(links), len(doors))) {
            shut_state = "open" if links[i].start_open else "closed";
            if doors[i].state != shut_state {
                here.open = True;
            }
        }
    } else {
        here.open = here.toggled;
    }
    if here.open {
        self.opened.append(here.style);
    }
    if here.open != was {
        self.changed = True;
    }
}

impl AreaPortalTick.reflood with AreaMap entry {
    if self.changed {
        here spawn FloodAreaConnections();
    }
}

impl open_portals(world: World) -> set[int] {
    return set([
        portal.style
        for portal in [world ->:HasAreaPortal:->][?:AreaPortal]
        if portal.open
    ]);
}
