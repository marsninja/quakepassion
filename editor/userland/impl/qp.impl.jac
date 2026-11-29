impl word(text: str) -> str {
    return json.dumps(str(text));
}

impl Thing.put(key: str, value: str) {
    self.fields[key] = str(value);
    ASKED.append("set " + str(self.number) + " " + word(key) + " " + word(value));
}

impl Thing.fire {
    name = self.fields.get("targetname", "");
    if name {
        ASKED.append("fire " + word(name));
    }
}

impl Thing.pick {
    ASKED.append("pick " + str(self.number));
}

impl Level.say(text: str) {
    ASKED.append("say " + word(text));
}

impl Level.add(classname: str, origin: str, fields: dict[str, str] = {}) {
    asked = "add " + word(classname) + " " + word(origin);
    for (key, value) in fields.items() {
        asked += " " + word(key) + " " + word(value);
    }
    ASKED.append(asked);
}

impl read_level(source: str) -> Level {
    data: dict[str, any] = {};
    with open(source, "r") as file {
        data = json.loads(file.read());
    }
    level = Level(
        name=str(data.get("name", "")),
        game=str(data.get("game", "")),
        event=str(data.get("event", "run")),
        words=[str(each) for each in data.get("words", [])],
    );
    things: dict[int, Thing] = {};
    for each in data.get("entities", []) {
        fields: dict[str, str] = {};
        for (key, value) in each["fields"].items() {
            fields[str(key)] = str(value);
        }
        thing = Thing(
            number=int(each["number"]), classname=fields.get("classname", ""), fields=fields
        );
        level +>:Holds:+> thing;
        things[thing.number] = thing;
    }
    for thing in things.values() {
        for key in ["target", "killtarget"] {
            aim = thing.fields.get(key, "");
            if not aim {
                continue;
            }
            for other in things.values() {
                if other is not thing and other.fields.get("targetname", "") == aim {
                    thing +>:Fires:+> other;
                }
            }
        }
    }
    ASKED.append("on " + str(int(data.get("on", -1))));
    return level;
}

impl attached(level: Level) -> Thing | None {
    wanted = int(ASKED[0].split()[1]) if len(ASKED) > 0 and ASKED[0].startswith("on ") else -1;
    if wanted < 0 {
        return None;
    }
    for thing in [level ->:Holds:->][?:Thing] {
        if thing.number == wanted {
            return thing;
        }
    }
    return None;
}

impl write_asked(result: str) {
    with open(result, "w") as file {
        file.write(chr(10).join([line for line in ASKED if not line.startswith("on ")]) + chr(10));
    }
}
