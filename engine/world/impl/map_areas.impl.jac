impl AreaMap.area(index: int) -> MapArea | None {
    if index < self.first or index >= len(self.areas) {
        return None;
    }
    return self.areas[index];
}

impl AreaMap.connected(first: int, second: int) -> bool {
    if first == second {
        return first >= 0;
    }
    one = self.area(first);
    other = self.area(second);
    return one is not None and other is not None and one.floodnum == other.floodnum;
}

impl AreaMap.look(index: int, culling: bool) {
    seen = self.area(index) if culling else None;
    flood = seen.floodnum if seen is not None else -1;
    if flood == self.view_flood {
        return;
    }
    self.view_flood = flood;
    for area in self.areas {
        area.sealed = flood >= 0 and area.floodnum != flood;
    }
}

impl FloodArea.flood with MapArea entry {
    if here.floodvalid == self.floodvalid {
        return;
    }
    here.floodnum = self.floodnum;
    here.floodvalid = self.floodvalid;
    visit [here ->:Joins:->];
}

impl FloodArea.cross with AreaPortal entry {
    if here.open {
        visit [here <-:Joins:<-];
    }
}

impl FloodAreaConnections.renumber with AreaMap entry {
    here.floodvalid += 1;
    here.revision += 1;
    for area in here.areas[here.first:] {
        if area.floodvalid != here.floodvalid {
            self.floodnum += 1;
            area spawn FloodArea(floodnum=self.floodnum, floodvalid=here.floodvalid);
        }
    }
    here.view_flood = -1;
    for area in here.areas {
        area.sealed = False;
    }
}

impl area_map_of(world: World) -> AreaMap | None {
    maps = [world ->:HasAreaMap:->][?:AreaMap];
    return maps[0] if maps else None;
}
