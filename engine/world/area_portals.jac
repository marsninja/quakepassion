edge HasAreaPortal: World --> AreaPortal {}

edge OpensPortal: Door --> AreaPortal {
    has start_open: bool = False;
}

def chart_areas(world: World, bsp: Bsp, leaves: list[BspArea]) -> AreaMap | None;
def load_area_portals(
    world: World, bsp: Bsp, chart: AreaMap | None = None, probe: dyn AreaProbe | None = None
);
def:priv load_entity_portals(world: World, bsp: Bsp, chart: AreaMap | None);
def:priv load_door_portals(world: World, bsp: Bsp, chart: AreaMap, probe: dyn AreaProbe);

walker AreaPortalTick {
    has opened: list[int] = [],
        changed: bool = False;

    can begin with World entry;

    can settle with AreaPortal entry;

    can reflood with AreaMap entry;
}

def open_portals(world: World) -> set[int];
