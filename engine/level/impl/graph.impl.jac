impl Gate.lowers -> bool {
    return self.kind == "door"
        and self.motion.z < -16.0
        and -self.motion.z > abs(self.motion.x) + abs(self.motion.y);
}

impl graph_places(atlas: LevelGraph) -> list[Place] {
    return [atlas ->:Holds:->][?:Place];
}

impl places_by_area(atlas: LevelGraph) -> dict[int, Place] {
    found: dict[int, Place] = {};
    for place in graph_places(atlas) {
        found[place.area] = place;
    }
    return found;
}

impl graph_gates(atlas: LevelGraph) -> list[Gate] {
    return [atlas ->:Guards:->][?:Gate];
}

impl graph_openers(atlas: LevelGraph) -> list[Opener] {
    return [atlas ->:Offers:->][?:Opener];
}

impl graph_things(atlas: LevelGraph) -> list[Thing] {
    return [atlas ->:Contains:->][?:Thing];
}

impl graph_tokens(atlas: LevelGraph) -> list[str] {
    tokens: list[str] = [];
    for opener in graph_openers(atlas) {
        if opener.token not in tokens {
            tokens.append(opener.token);
        }
    }
    for gate in graph_gates(atlas) {
        for need in gate.needs {
            if need not in tokens {
                tokens.append(need);
            }
        }
    }
    return tokens;
}

impl thing_place(thing: Thing) -> Place | None {
    found = [thing ->:StandsIn:->][?:Place];
    return found[0] if found else None;
}

impl opener_places(opener: Opener) -> list[Place] {
    return [opener ->:DoneFrom:->][?:Place];
}

impl barred_places(gate: Gate) -> list[Place] {
    return [gate ->:Bars:->][?:Place];
}

impl graph_number(value: float) -> str {
    return str(round(value, 2));
}

impl graph_box(box: AABB) -> str {
    return " ".join([
        graph_number(value)
        for value in [box.mins.x, box.mins.y, box.mins.z, box.maxs.x, box.maxs.y, box.maxs.z]
    ]);
}

impl graph_flag(value: bool) -> str {
    return "1" if value else "0";
}

impl graph_text(atlas: LevelGraph) -> str {
    lines: list[str] = [
        "LEVELGRAPH "
            + str(GRAPH_VERSION)
            + " "
            + atlas.game
            + " "
            + atlas.name
            + " "
            + graph_number(atlas.start_yaw)
            + " "
            + graph_flag(atlas.arena),
    ];
    for note in atlas.notes {
        lines.append("N " + note.replace("\n", " "));
    }
    places = graph_places(atlas);
    for place in places {
        lines.append(
            "P "
                + str(place.area)
                + " "
                + graph_box(place.box)
                + " "
                + graph_number(place.floor)
                + " "
                + str(place.liquid)
                + " "
                + graph_number(place.surface)
                + " "
                + graph_number(place.roof)
                + " "
                + graph_flag(place.sky)
                + " "
                + graph_flag(place.deadly)
                + " "
                + str(place.mover)
                + " "
                + graph_flag(place.resting)
                + " "
                + graph_flag(place.way_out)
                + " "
                + graph_flag(place.start)
                + " "
                + str(place.stage)
                + " "
                + str(place.flags)
                + " "
                + str(place.contents)
                + " "
                + (",".join(place.exits) if place.exits else "-")
                + " "
                + (",".join(place.exit_needs) if place.exit_needs else "-"),
        );
    }
    for place in places {
        for move in [edge place ->:Move:->] {
            lines.append(
                "M "
                    + str(place.area)
                    + " "
                    + str(move.to)
                    + " "
                    + str(move.kind)
                    + " "
                    + graph_flag(move.must)
                    + " "
                    + str(move.model)
                    + " "
                    + " ".join([
                        graph_number(value)
                        for value in [
                            move.start.x,
                            move.start.y,
                            move.start.z,
                            move.finish.x,
                            move.finish.y,
                            move.finish.z,
                        ]
                    ])
                    + " "
                    + str(move.time)
                    + " "
                    + graph_flag(move.fall)
                    + " "
                    + str(move.gate),
            );
        }
    }
    for gate in graph_gates(atlas) {
        lines.append(
            "G "
                + str(gate.model)
                + " "
                + gate.kind
                + " "
                + (",".join(gate.needs) if gate.needs else "-")
                + " "
                + graph_box(gate.box)
                + " "
                + graph_number(gate.travel)
                + " "
                + (",".join([str(place.area) for place in barred_places(gate)]) or "-")
                + " "
                + graph_number(gate.motion.x)
                + " "
                + graph_number(gate.motion.y)
                + " "
                + graph_number(gate.motion.z),
        );
    }
    for opener in graph_openers(atlas) {
        lines.append(
            "O "
                + opener.kind
                + " "
                + opener.token
                + " "
                + graph_number(opener.point.x)
                + " "
                + graph_number(opener.point.y)
                + " "
                + graph_number(opener.point.z)
                + " "
                + (opener.what or "-")
                + " "
                + (",".join([str(place.area) for place in opener_places(opener)]) or "-")
                + " "
                + (",".join(opener.needs) if opener.needs else "-"),
        );
    }
    for thing in graph_things(atlas) {
        at = thing_place(thing);
        lines.append(
            "T "
                + thing.classname
                + " "
                + thing.game
                + " "
                + graph_number(thing.point.x)
                + " "
                + graph_number(thing.point.y)
                + " "
                + graph_number(thing.point.z)
                + " "
                + str(thing.spawnflags)
                + " "
                + graph_number(thing.yaw)
                + " "
                + (str(at.area) if at is not None else "-1"),
        );
    }
    return "\n".join(lines) + "\n";
}

impl graph_read_box(words: list[str], at: int) -> AABB {
    return AABB(
        mins=Vec3(x=float(words[at]), y=float(words[at + 1]), z=float(words[at + 2])),
        maxs=Vec3(x=float(words[at + 3]), y=float(words[at + 4]), z=float(words[at + 5])),
    );
}

impl graph_areas(word: str) -> list[int] {
    return [] if word == "-" else [int(part) for part in word.split(",")];
}

impl graph_from_text(text: str) -> LevelGraph | None {
    lines = text.split("\n");
    if not lines or not lines[0].startswith("LEVELGRAPH ") {
        return None;
    }
    head = lines[0].split(" ");
    if len(head) < 6 or int(head[1]) != GRAPH_VERSION {
        return None;
    }
    atlas = LevelGraph(game=head[2], name=head[3], start_yaw=float(head[4]), arena=head[5] == "1");
    by_area: dict[int, Place] = {};
    for line in lines[1:] {
        if not line {
            continue;
        }
        if line.startswith("N ") {
            atlas.notes.append(line[2:]);
            continue;
        }
        words = line.split(" ");
        tag = words[0];
        if tag == "P" {
            place = Place(
                area=int(words[1]),
                box=graph_read_box(words, 2),
                floor=float(words[8]),
                liquid=int(words[9]),
                surface=float(words[10]),
                roof=float(words[11]),
                sky=words[12] == "1",
                deadly=words[13] == "1",
                mover=int(words[14]),
                resting=words[15] == "1",
                way_out=words[16] == "1",
                start=words[17] == "1",
                stage=int(words[18]),
                flags=int(words[19]),
                contents=int(words[20]),
                exits=[] if len(words) < 22 or words[21] == "-" else words[21].split(","),
                exit_needs=[] if len(words) < 23 or words[22] == "-" else words[22].split(","),
            );
            place.center = place.box.mins.add(place.box.maxs).scale(0.5);
            by_area[place.area] = place;
            atlas +>:Holds:+> place;
        } elif tag == "M" {
            source = by_area.get(int(words[1]), None);
            target = by_area.get(int(words[2]), None);
            if source is not None and target is not None {
                source +>:Move(
                    kind=int(words[3]),
                    to=target.area,
                    must=words[4] == "1",
                    model=int(words[5]),
                    start=Vec3(x=float(words[6]), y=float(words[7]), z=float(words[8])),
                    finish=Vec3(x=float(words[9]), y=float(words[10]), z=float(words[11])),
                    time=int(words[12]),
                    fall=words[13] == "1",
                    gate=int(words[14]),
                ):+> target;
            }
        } elif tag == "G" {
            gate = Gate(
                model=int(words[1]),
                kind=words[2],
                needs=[] if words[3] == "-" else words[3].split(","),
                box=graph_read_box(words, 4),
                travel=float(words[10]),
                motion=Vec3(x=float(words[12]), y=float(words[13]), z=float(words[14])),
            );
            atlas +>:Guards:+> gate;
            for area in graph_areas(words[11]) {
                if area in by_area {
                    gate +>:Bars:+> by_area[area];
                }
            }
        } elif tag == "O" {
            opener = Opener(
                kind=words[1],
                token=words[2],
                point=Vec3(x=float(words[3]), y=float(words[4]), z=float(words[5])),
                what="" if words[6] == "-" else words[6],
                needs=[] if len(words) < 9 or words[8] == "-" else words[8].split(","),
            );
            atlas +>:Offers:+> opener;
            for area in graph_areas(words[7]) {
                if area in by_area {
                    opener +>:DoneFrom:+> by_area[area];
                }
            }
        } elif tag == "T" {
            thing = Thing(
                classname=words[1],
                game=words[2],
                point=Vec3(x=float(words[3]), y=float(words[4]), z=float(words[5])),
                spawnflags=int(words[6]),
                yaw=float(words[7]),
            );
            atlas +>:Contains:+> thing;
            area = int(words[8]);
            if area in by_area {
                thing +>:StandsIn:+> by_area[area];
            }
        }
    }
    return atlas;
}

impl write_graph(atlas: LevelGraph, path: str) {
    folder = os.path.dirname(path);
    if folder and not os.path.isdir(folder) {
        os.makedirs(folder);
    }
    with open(path + ".part", "w") as handle {
        handle.write(graph_text(atlas));
    }
    os.replace(path + ".part", path);
}

impl read_graph(path: str) -> LevelGraph | None {
    if not os.path.exists(path) {
        return None;
    }
    with open(path) as handle {
        return graph_from_text(handle.read());
    }
}
