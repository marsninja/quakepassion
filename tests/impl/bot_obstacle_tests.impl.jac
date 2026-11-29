impl door_strip -> Aas {
    walks = [(i, i + 1, TRAVEL_WALK) for i in range(1, 8)] + [
        (i + 1, i, TRAVEL_WALK)
        for i in range(1, 8)
    ];
    aas = strip_aas(8, walks);
    aas.areas[5].contents = AREACONTENTS_MOVER | (1 << 24);
    return aas;
}

impl door_map(health: str = "0") -> Bsp {
    return Bsp(
        game="q3",
        models=[
            Model(head=0, first_face=0, face_count=0),
            Model(
                head=0,
                first_face=0,
                face_count=0,
                mins=Vec3(x=300.0, y=-32.0, z=0.0),
                maxs=Vec3(x=316.0, y=32.0, z=96.0),
            ),
            Model(
                head=0,
                first_face=0,
                face_count=0,
                mins=Vec3(x=120.0, y=-16.0, z=20.0),
                maxs=Vec3(x=128.0, y=16.0, z=60.0),
            ),
        ],
        entities=[
            MapEntity(fields={"classname": "worldspawn"}),
            MapEntity(fields={"classname": "func_door", "model": "*1", "targetname": "gate"}),
            MapEntity(
                fields={"classname": "target_relay", "targetname": "relay", "target": "gate"}
            ),
            MapEntity(
                fields={
                    "classname": "func_button",
                    "model": "*2",
                    "target": "relay",
                    "angle": "180",
                    "health": health,
                },
            ),
        ],
    );
}

impl door_world(world: World) -> Door {
    box = AABB(mins=Vec3(), maxs=Vec3());
    door = Door(
        model=1, trigger=box, travel=Vec3(z=96.0), speed=100.0, hold_time=2.0, automatic=False
    );
    door.activation = Signal(entities=[1]);
    button = Door(
        model=2, trigger=box, travel=Vec3(x=-4.0), speed=40.0, hold_time=1.0, kind="button"
    );
    button.activation = Signal(entities=[3]);
    relay = Signal(entities=[2], relay=True);
    button.activation +>:Targets:+> relay;
    relay +>:Targets:+> door.activation;
    world +>:HasDoor:+> door;
    world +>:HasDoor:+> button;
    return door;
}

impl find_activator(
    world: World, bsp: Bsp, mesh: NavMesh, top: ActivateGoal | None = None
) -> FindActivator {
    return world spawn FindActivator(
        model=1,
        bsp=bsp,
        collision=CollisionMap(),
        mesh=mesh,
        origin=Vec3(x=64.0),
        eye=Vec3(x=64.0, z=26.0),
        area=1,
        flags=TFL_DEFAULT,
        now=100.0,
        top=top,
    );
}

impl spot_goal -> BotGoal {
    return BotGoal(origin=Vec3(), area=1);
}

impl mover_ahead -> CollisionMap {
    collision = floor_collision();
    collision.models.append(0);
    collision.add_box(
        Vec3(x=2.0, y=-64.0, z=-64.0), Vec3(x=40.0, y=64.0, z=128.0), Vec3(), Vec3(), Vec3()
    );
    collision.models.append(9);
    collision.reindex();
    return collision;
}

impl lone_bot(world: World) -> Opponent {
    bot = Opponent(
        arena=True,
        health=100,
        pos=Vec3(x=64.0, z=26.0),
        eye_height=26.0,
        grounded=True,
        character=tester(),
    );
    arm_bot(bot);
    world +>:HasOpponent:+> bot;
    contest = ArenaMatch();
    world +>:HasMatch:+> contest;
    contest +>:Competes(name="Tester"):+> bot;
    return bot;
}

impl detour_of(bot: Opponent) -> Vec3 {
    step = bot.bot_state.detour;
    if step is None {
        raise ValueError("no detour");
    }
    return step;
}
