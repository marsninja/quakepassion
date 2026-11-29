impl row_place(area: int) -> Place {
    x = float(area) * 128.0;
    return Place(
        area=area,
        box=AABB(mins=Vec3(x=x - 48.0, y=-48.0, z=20.0), maxs=Vec3(x=x + 48.0, y=48.0, z=32.0)),
        center=Vec3(x=x, z=24.0),
        floor=0.0,
    );
}

impl row_graph(count: int) -> LevelGraph {
    atlas = LevelGraph(name="row", game="q1");
    places: list[Place] = [];
    for area in range(1, count + 1) {
        place = row_place(area);
        atlas +>:Holds:+> place;
        places.append(place);
    }
    places[0].start = True;
    places[-1].way_out = True;
    for index in range(len(places) - 1) {
        walk_both(places[index], places[index + 1]);
    }
    return atlas;
}

impl place_of(atlas: LevelGraph, area: int) -> Place {
    for place in [atlas ->:Holds:->][?:Place] {
        if place.area == area {
            return place;
        }
    }
    raise ValueError("No place " + str(area));
}

impl walk_to(a: Place, b: Place, must: bool = True) {
    a +>:Move(kind=TRAVEL_WALK, to=b.area, must=must, start=a.center, finish=b.center):+> b;
}

impl walk_both(a: Place, b: Place) {
    walk_to(a, b);
    walk_to(b, a);
}

impl fall_to(a: Place, b: Place) {
    a +>:Move(
        kind=TRAVEL_WALKOFFLEDGE, to=b.area, must=False, start=a.center, finish=b.center, fall=True
    ):+> b;
}

impl side_place(atlas: LevelGraph, area: int, beside: Place) -> Place {
    place = Place(
        area=area,
        box=AABB(
            mins=Vec3(x=beside.center.x - 48.0, y=80.0, z=20.0),
            maxs=Vec3(x=beside.center.x + 48.0, y=176.0, z=32.0),
        ),
        center=Vec3(x=beside.center.x, y=128.0, z=24.0),
        floor=0.0,
    );
    atlas +>:Holds:+> place;
    walk_both(beside, place);
    return place;
}

impl add_gate(atlas: LevelGraph, model: int, needs: list[str], barred: list[Place]) -> Gate {
    gate = Gate(model=model, kind="door", needs=needs, box=barred[0].box);
    atlas +>:Guards:+> gate;
    for place in barred {
        gate +>:Bars:+> place;
    }
    return gate;
}

impl add_opener(
    atlas: LevelGraph,
    kind: str,
    token: str,
    places: list[Place],
    what: str = "",
    point: Vec3 | None = None,
) -> Opener {
    at = point if point is not None else places[0].center;
    opener = Opener(kind=kind, token=token, point=at, what=what);
    atlas +>:Offers:+> opener;
    for place in places {
        opener +>:DoneFrom:+> place;
    }
    return opener;
}

impl add_thing(
    atlas: LevelGraph, classname: str, place: Place, game: str = "q1", spawnflags: int = 0
) -> Thing {
    thing = Thing(classname=classname, game=game, point=place.center, spawnflags=spawnflags);
    atlas +>:Contains:+> thing;
    thing +>:StandsIn:+> place;
    return thing;
}
