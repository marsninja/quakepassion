import os;
def drawn(level: Level, world: World, eye: Vec3) -> tuple[int, int];
def set_doors(world: World, doors: list[Door], open: bool);
def set_portals(world: World, portals: list[AreaPortal], doors: list[Door], open: bool);

with entry {
    chosen = os.getenv(
        "QP_PORTAL_MAPS",
        "q2:base1,q2:bunk1,q2:jail4,q2:ware1,q2:command,q3:q3dm0,q3:q3dm11,q3:q3dm12",
    );
    for entry_name in chosen.split(",") {
        game = entry_name.split(":")[0];
        name = entry_name.split(":")[1];
        world = World();
        level = load_level(world, game_directory(game), name, game);
        player = spawn_player(level);
        populate_pickups(world, level, game_directory(game));
        populate_opponents(world, level, game_directory(game));
        chart = level.area_map;
        assert chart is not None, name;
        portals = [world ->:HasAreaPortal:->][?:AreaPortal];
        doors: list[Door] = [];
        for portal in portals {
            for door in [portal <-:OpensPortal:<-][?:Door] {
                if door not in doors {
                    doors.append(door);
                }
            }
        }
        eye = player.pos;
        set_portals(world, portals, doors, True);
        pvs = drawn(level, world, eye);
        set_portals(world, portals, doors, False);
        shut = drawn(level, world, eye);
        print(
            "AREAS",
            game,
            name,
            "areas",
            len(chart.areas) - chart.first,
            "portals",
            len(portals),
            "doors",
            len(doors),
            "| start: faces",
            pvs[0],
            "->",
            shut[0],
            "models",
            pvs[1],
            "->",
            shut[1],
        );
        best_saving = -1;
        best = "";
        for door in doors {
            if door.entity < 0 or door.model <= 0 {
                continue;
            }
            centre = model_bounds(
                level.bsp, door.model, mover_origin(level.bsp.entities[door.entity].fields)
            ).center();
            for offset in [Vec3(x=96.0), Vec3(x=-96.0), Vec3(y=96.0), Vec3(y=-96.0)] {
                probe = centre.add(offset);
                leaf = level.bsp.leaves[level.locate(probe)];
                if leaf.cluster < 0 or chart.area(leaf.area) is None {
                    continue;
                }
                set_doors(world, [door], True);
                through = drawn(level, world, probe);
                set_doors(world, [door], False);
                closed = drawn(level, world, probe);
                if through[0] - closed[0] > best_saving {
                    best_saving = through[0] - closed[0];
                    best = "door *"
                        + str(door.model)
                        + " at "
                        + str(int(probe.x))
                        + " "
                        + str(int(probe.y))
                        + " "
                        + str(int(probe.z))
                        + ": faces open "
                        + str(through[0])
                        + " shut "
                        + str(closed[0])
                        + ", models open "
                        + str(through[1])
                        + " shut "
                        + str(closed[1]);
                }
            }
        }
        if best {
            print("AREAS", game, name, best);
        }
    }
    print("AREA PORTAL SMOKE PASSED");
}
