impl armed_mind(weights: dict[int, int], base: BotCharacter | None = None) -> BotCharacter {
    mind = base if base is not None else BotCharacter();
    text = "";
    for (number, weight) in weights.items() {
        slots = WEAPON_SLOTS[number];
        inner = "return " + str(weight) + ";";
        if number == 6 {
            inner = "switch(200) { case 768: return "
                + str(weight)
                + "; default: return $evalint("
                + str(weight)
                + "*0.1); }";
        }
        ammo = inner
            if slots[1] == 0
            else "switch(" + str(slots[1]) + ") { case 1: return 0; default: { " + inner + " } }";
        text += "weight \"W"
            + str(number)
            + "\" { switch("
            + str(slots[0])
            + ") { case 1: return 0; default: { "
            + ammo
            + " } } }\n";
    }
    mind.weapon_weights = read_weight_config(precompile("w.c", {"w.c": text}));
    for number in weights.keys() {
        mind.weapon_numbers[number] = mind.weapon_weights.find("W" + str(number));
    }
    return mind;
}

impl pick_weapon(bot: Opponent, mind: BotCharacter, gap: float) -> int {
    inventory = bot_inventory(bot);
    battle_inventory(inventory, bot, bot.eye_height, Player(pos=Vec3(x=gap)), 22.0);
    return choose_weapon(bot, mind, inventory);
}

impl keen(bot: Opponent, foe: Player, weapon: int) -> float {
    inventory = bot_inventory(bot);
    battle_inventory(inventory, bot, bot.eye_height, foe, 22.0);
    return bot_aggression(inventory, weapon);
}

impl arena_floor -> CollisionMap {
    collision = CollisionMap();
    collision.add_box(
        Vec3(x=-2000.0, y=-2000.0, z=-64.0), Vec3(x=2000.0, y=2000.0, z=0.0), Vec3(), Vec3(), Vec3()
    );
    collision.reindex();
    return collision;
}
