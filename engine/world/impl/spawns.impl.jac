impl skill_exclusion(skill: int) -> int {
    return 256 if skill <= 0 else (512 if skill == 1 else 1024);
}

impl active_entities(game: str, entities: list[MapEntity], skill: int = 1) -> list[MapEntity] {
    result: list[MapEntity] = [];
    excluded = skill_exclusion(skill);
    for entity in entities {
        fields = entity.fields;
        flags = atoi(fields.get("spawnflags", "0"));
        if game in ["q1", "q2"] {
            if fields.get("classname", "") != "worldspawn" and flags & excluded != 0 {
                continue;
            }
            fields = dict(fields);
            fields["spawnflags"] = str(flags & ~(7936 if game == "q2" else 3840));
        } elif game == "q3" and fields.get("classname", "") != "worldspawn" {
            if atoi(fields.get("notfree", "0")) != 0 or atoi(fields.get("notq3a", "0")) != 0 {
                continue;
            }
            if "gametype" in fields and "ffa" not in fields["gametype"] {
                continue;
            }
        }
        result.append(MapEntity(fields=fields));
    }
    return result;
}
