impl bot_inventory(bot: Actor) -> list[int] {
    inventory = [0 for i in range(BOT_INVENTORY_SIZE)];
    held = bot.inventory;
    inventory[INVENTORY_ARMOR] = bot.armor;
    for (key, slots) in INVENTORY_WEAPONS.items() {
        inventory[slots[0]] = 1 if quantity(held, "weapon_" + key) > 0 else 0;
        if slots[1] {
            inventory[slots[2]] = quantity(held, slots[1]);
        }
    }
    inventory[INVENTORY_HEALTH] = bot.health;
    inventory[INVENTORY_TELEPORTER] = 1 if quantity(held, "holdable_teleporter") > 0 else 0;
    inventory[INVENTORY_MEDKIT] = 1 if quantity(held, "holdable_medkit") > 0 else 0;
    for (kind, index) in INVENTORY_POWERUPS.items() {
        inventory[index] = 1 if empowered(bot, kind) else 0;
    }
    return inventory;
}

impl battle_inventory(
    inventory: list[int], bot: Actor, bot_height: float, enemy: Actor, enemy_height: float
) {
    gap = enemy.pos.sub(bot.pos);
    inventory[ENEMY_HEIGHT] = int(gap.z - enemy_height + bot_height);
    inventory[ENEMY_HORIZONTAL_DIST] = int((gap.x * gap.x + gap.y * gap.y) ** 0.5);
}

impl best_fight_weapon(
    weights: WeightConfig, numbers: dict[int, int], inventory: list[int]
) -> int {
    best = 0;
    best_weight = 0.0;
    for number in sorted(numbers.keys()) {
        index = numbers[number];
        if index < 0 {
            continue;
        }
        weight = weights.weight(inventory, index);
        if weight > best_weight {
            best_weight = weight;
            best = number;
        }
    }
    return best;
}
