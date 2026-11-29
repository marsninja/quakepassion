node AreaMap {
    has first: int = 1,
        areas: list[MapArea] = [],
        floodvalid: int = 0,
        revision: int = 0,
        view_flood: int = -1;
    def area(index: int) -> MapArea | None;
    def connected(first: int, second: int) -> bool;
    def look(index: int, culling: bool);
}

edge HasAreaMap: World --> AreaMap {}

node MapArea {
    has index: int,
        floodnum: int = 0,
        floodvalid: int = 0,
        sealed: bool = False;
}

edge Within: Area --> MapArea {}

node AreaPortal {
    has style: int = 0,
        toggled: bool = False,
        open: bool = False,
        activation: Signal = Signal();
}

edge Joins: MapArea --> AreaPortal {}

walker FloodArea {
    has floodnum: int,
        floodvalid: int;

    can flood with MapArea entry;

    can cross with AreaPortal entry;
}

walker FloodAreaConnections {
    has floodnum: int = 0;

    can renumber with AreaMap entry;
}

obj AreaProbe {
    def touching(mins: Vec3, maxs: Vec3) -> list[MapArea] abst;
}

def area_map_of(world: World) -> AreaMap | None;
