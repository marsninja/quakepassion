impl q1_foe(dice: Stream, weights: dict[str, float]) -> str {
    kinds: list[str] = [kind for kind in weights.keys() if weights[kind] > 0.0];
    if not kinds {
        return "monster_army";
    }
    return kinds[dice.weighted([weights[kind] for kind in kinds])];
}

impl q1_palette(light: list[str], heavy: list[str], danger: float) -> dict[str, float] {
    found: dict[str, float] = {};
    for kind in light {
        found[kind] = found.get(kind, 0.0) + 3.0;
    }
    for kind in heavy {
        found[kind] = found.get(kind, 0.0) + 0.5 + 3.0 * danger;
    }
    return found;
}

impl FoeMix.pick(dice: Stream, danger: float, heavy: bool = False, flying: bool = False) -> str {
    if flying {
        if self.flying_other {
            return self.flying_other if dice.chance(self.flying_odds) else self.flying;
        }
        return self.flying;
    }
    if heavy {
        common = self.heavy_light if self.heavy_light is not None else self.light;
        growing = self.heavy_strong if self.heavy_strong is not None else self.strong;
        return q1_foe(
            dice,
            q1_palette(
                common,
                growing,
                danger * (self.heavy_scale if self.heavy_scale is not None else self.scale),
            ),
        );
    }
    return q1_foe(dice, q1_palette(self.light, self.strong, danger * self.scale));
}

impl FoeMix.squad(dice: Stream, danger: float, count: int, heavy: bool = False) -> list[str] {
    return [self.pick(dice, danger, heavy and index == 0) for index in range(count)];
}

impl q2_foe(dice: Stream, danger: float, heavy: bool = False, flying: bool = False) -> str {
    if flying {
        return "monster_flyer";
    }
    light = ["monster_infantry", "monster_gunner"]
        if heavy
        else ["monster_soldier_light", "monster_soldier", "monster_infantry"];
    strong = ["monster_gladiator", "monster_berserk"]
        if heavy
        else ["monster_gunner", "monster_soldier_ss"];
    return q1_foe(dice, q1_palette(light, strong, danger));
}
