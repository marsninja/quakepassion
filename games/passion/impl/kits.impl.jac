impl kit_surfaces(kit: Kit, variant: int) -> list[str] {
    if variant <= 0 {
        return [kit.wall, kit.floor, kit.ceiling];
    }
    walls = [kit.wall] + kit.walls;
    floors = [kit.floor] + kit.floors;
    ceilings = [kit.ceiling] + kit.ceilings;
    return [
        walls[variant % len(walls)],
        floors[(variant // 3) % len(floors)],
        ceilings[(variant // 7) % len(ceilings)],
    ];
}

impl kit_water(kit: Kit) -> str {
    lowered = kit.liquid.lower();
    if "lava" not in lowered and "slime" not in lowered {
        return kit.liquid;
    }
    return "q2:e1u1/bluwter" if kit.game == "q2" else "q1:e1m2/*04water1";
}

impl kit_from_row(row: list[str]) -> Kit {
    game = row[0];
    first = KITS[0];
    for kit in KITS {
        if kit.game == game {
            first = kit;
            break;
        }
    }
    return Kit(
        name=game + " " + row[1],
        game=game,
        source=row[1],
        floor=row[2],
        wall=row[3],
        ceiling=row[4],
        trim=row[5],
        support=row[6],
        lower=row[7],
        accent=row[8],
        light=row[9],
        door=row[10],
        step=row[11],
        sky=row[12] if row[12] else first.sky,
        liquid=row[13] if row[13] else first.liquid,
        scale=0.5 if game == "q3" else 1.0,
        walls=[name for name in row[14].split("|") if name],
        floors=[name for name in row[15].split("|") if name],
        ceilings=[name for name in row[16].split("|") if name],
        lamp_color=first.lamp_color,
        lamp_level=first.lamp_level,
    );
}

impl level_district(spec: str) -> int {
    parts = spec.split(":");
    for (index, row) in enumerate(LEVEL_KITS) {
        if row[0] == parts[0] and row[1] == parts[1] {
            return len(KITS) + index;
        }
    }
    for (index, kit) in enumerate(KITS) {
        if kit.game == parts[0] {
            return index;
        }
    }
    return 0;
}

impl kit_of(district: int) -> Kit {
    return ALL_KITS[district % len(ALL_KITS)];
}
