def row_of_areas -> Bsp;

def test_door(entity: int) -> Door;

test "FloodAreaConnections numbers the areas open portals join" {
    world = World();
    chart = AreaMap(first=1);
    for index in range(4) {
        chart.areas.append(MapArea(index=index));
    }
    world +>:HasAreaMap:+> chart;
    near = AreaPortal(style=1);
    far = AreaPortal(style=2);
    chart.areas[1] +>:Joins:+> near;
    chart.areas[2] +>:Joins:+> near;
    chart.areas[2] +>:Joins:+> far;
    chart.areas[3] +>:Joins:+> far;
    assert area_map_of(world) is chart;
    chart spawn FloodAreaConnections();
    assert [area.floodnum for area in chart.areas] == [0, 1, 2, 3];
    assert chart.connected(2, 2) and not chart.connected(1, 2) and not chart.connected(1, 3);
    near.open = True;
    chart spawn FloodAreaConnections();
    assert chart.revision == 2;
    assert chart.connected(1, 2) and chart.connected(2, 1) and not chart.connected(1, 3);
    far.open = True;
    chart spawn FloodAreaConnections();
    assert chart.connected(1, 3) and [area.floodnum for area in chart.areas] == [0, 1, 1, 1];
    assert chart.connected(0, 0) and not chart.connected(0, 1) and not chart.connected(1, 9);
    assert not chart.connected(-1, -1);
    near.open = False;
    chart spawn FloodAreaConnections();
    chart.look(1, True);
    assert [area.sealed for area in chart.areas] == [True, False, True, True];
    chart.look(3, True);
    assert [area.sealed for area in chart.areas] == [True, True, False, False];
    chart.look(0, True);
    assert not [area for area in chart.areas if area.sealed];
    chart.look(3, False);
    assert not [area for area in chart.areas if area.sealed];
}

test "a door keeps its portal open while it is not shut and relays toggle theirs" {
    bsp = row_of_areas();
    bsp.entities = [
        MapEntity(fields={"classname": "func_door", "target": "gate", "model": "*1"}),
        MapEntity(fields={"classname": "func_areaportal", "targetname": "gate", "style": "1"}),
        MapEntity(fields={"classname": "func_areaportal", "targetname": "hatch", "style": "2"}),
    ];
    world = World();
    door = test_door(0);
    world +>:HasDoor:+> door;
    charted = chart_areas(world, bsp, []);
    assert charted is not None;
    chart: AreaMap = charted;
    assert len(chart.areas) == 4;
    load_area_portals(world, bsp, chart);
    portals = [world ->:HasAreaPortal:->][?:AreaPortal];
    assert len(portals) == 2;
    assert chart.revision == 1 and not chart.connected(1, 2);
    world spawn AreaPortalTick();
    assert open_portals(world) == set() and chart.revision == 1;
    door.state = "opening";
    world spawn AreaPortalTick();
    assert open_portals(world) == set([1]);
    assert chart.revision == 2 and chart.connected(1, 2) and not chart.connected(1, 3);
    world spawn AreaPortalTick();
    assert chart.revision == 2;
    door.state = "closed";
    world spawn AreaPortalTick();
    assert open_portals(world) == set() and not chart.connected(1, 2);
    hatch = [portal for portal in portals if portal.style == 2][0];
    hatch.activation spawn Fire(emit=False);
    world spawn AreaPortalTick();
    assert open_portals(world) == set([2]) and chart.connected(2, 3) and not chart.connected(1, 3);
    hatch.activation spawn Fire(emit=False);
    world spawn AreaPortalTick();
    assert open_portals(world) == set() and not chart.connected(2, 3);
    assert chart_areas(World(), Bsp(game="q2"), []) is None;
    assert chart_areas(World(), Bsp(game="q1"), []) is None;
}

def two_area_level(world: World) -> Level;

test "a Q3 door between two areas is their portal, and shut it culls what lies beyond" {
    world = World();
    level = two_area_level(world);
    door = test_door(0);
    world +>:HasDoor:+> door;
    charted = chart_areas(world, level.bsp, level.areas);
    assert charted is not None;
    chart: AreaMap = charted;
    assert chart.first == 0 and len(chart.areas) == 2;
    assert [zone.index for zone in [level.areas[2] ->:Within:->][?:MapArea]] == [1];
    probe = BspAreaProbe(head=level.splits[0]);
    assert [
        zone.index
        for zone in probe.touching(Vec3(x=-9.0, y=15.0), Vec3(x=9.0, y=81.0, z=97.0))
    ] == [0, 1];
    assert [
        zone.index
        for zone in probe.touching(Vec3(x=4.0, y=-50.0), Vec3(x=9.0, y=50.0, z=8.0))
    ] == [0];
    load_area_portals(world, level.bsp, chart, probe);
    level.area_map = chart;
    portals = [world ->:HasAreaPortal:->][?:AreaPortal];
    assert len(portals) == 1
        and len([portals[0] <-:Joins:<-]) == 2
        and len([portals[0] <-:OpensPortal:<-]) == 1;
    monster = Actor(pos=Vec3(x=-64.0, y=32.0));
    move_to_area(monster, level.areas[1]);
    attach_model(monster, ModelResource(name="far", model=AnimatedModel(), skins=[]));
    eye = Vec3(x=32.0);
    assert level.visible(world, eye, True) == [10];
    assert len((world spawn GatherModels()).draws) == 0;
    assert not chart.connected(0, 1);
    assert level.visible(world, Vec3(x=-32.0, y=32.0), True) == [11, 12];
    assert len((world spawn GatherModels()).draws) == 1;
    assert level.visible(world, eye, False) == [10, 11, 12];
    assert len((world spawn GatherModels()).draws) == 1;
    assert level.visible(world, eye, True) == [10];
    kept = level.visible(world, eye, True);
    door.state = "opening";
    world spawn AreaPortalTick();
    assert chart.connected(0, 1);
    opened = level.visible(world, eye, True);
    assert opened == [10, 11, 12] and opened is not kept;
    assert len((world spawn GatherModels()).draws) == 1;
    assert level.visible(world, eye, True) is opened;
    door.state = "closed";
    world spawn AreaPortalTick();
    assert level.visible(world, eye, True) == [10];
    assert len((world spawn GatherModels()).draws) == 0;
}

test "a relay-toggled portal is kept in saves and floods again on restore" {
    bsp = row_of_areas();
    bsp.entities = [
        MapEntity(fields={"classname": "func_areaportal", "targetname": "gate", "style": "1"}),
        MapEntity(fields={"classname": "func_areaportal", "targetname": "hatch", "style": "2"}),
    ];
    world = World();
    level = Level(bsp=bsp);
    level.name = "test";
    charted = chart_areas(world, bsp, []);
    assert charted is not None;
    chart: AreaMap = charted;
    load_area_portals(world, bsp, chart);
    level.area_map = chart;
    portals = [world ->:HasAreaPortal:->][?:AreaPortal];
    hatch = [portal for portal in portals if portal.style == 2][0];
    hatch.activation spawn Fire(emit=False);
    world spawn AreaPortalTick();
    assert hatch.toggled and chart.connected(2, 3) and not chart.connected(1, 2);
    player = Player();
    data = snapshot(world, level, player, CombatState());
    assert [line for line in data.splitlines() if line.startswith("PORTAL ")] == [
        "PORTAL 0.0",
        "PORTAL 1.0",
    ];
    hatch.toggled = False;
    world spawn AreaPortalTick();
    assert not chart.connected(2, 3);
    flooded = chart.revision;
    restore(world, level, player, CombatState(), data);
    assert hatch.toggled and hatch.open and open_portals(world) == set([2]);
    assert chart.connected(2, 3) and not chart.connected(1, 2) and chart.revision == flooded + 1;
    older = "\n".join([line for line in data.splitlines() if not line.startswith("PORTAL ")])
        + "\n";
    hatch.toggled = False;
    restore(world, level, player, CombatState(), older);
    assert not hatch.toggled and not chart.connected(2, 3);
    damaged = data.replace("PORTAL 1.0", "PORTAL 2.0");
    failed = False;
    try {
        restore(world, level, player, CombatState(), damaged);
    } except ValueError {
        failed = True;
    }
    assert failed;
}
