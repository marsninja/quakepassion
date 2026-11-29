impl help_skill(skill: int) -> str {
    return ["easy", "medium", "hard", "hard+"][max(0, min(3, skill))];
}

impl layout_text(text: str) -> str {
    return text.replace("\"", "'");
}

impl help_tallies(
    kills: int, total_kills: int, goals: int, total_goals: int, secrets: int, total_secrets: int
) -> str {
    return pad_number(kills, 3)
        + "/"
        + pad_number(total_kills, 3)
        + "     "
        + str(goals)
        + "/"
        + str(total_goals)
        + "       "
        + str(secrets)
        + "/"
        + str(total_secrets);
}

impl help_computer_layout(
    skill: int,
    level_name: str,
    primary: str,
    secondary: str,
    kills: int,
    total_kills: int,
    goals: int,
    total_goals: int,
    secrets: int,
    total_secrets: int,
) -> str {
    return "xv 32 yv 8 picn help "
        + "xv 202 yv 12 string2 \""
        + help_skill(skill)
        + "\" "
        + "xv 0 yv 24 cstring2 \""
        + layout_text(level_name)
        + "\" "
        + "xv 0 yv 54 cstring2 \""
        + layout_text(primary)
        + "\" "
        + "xv 0 yv 110 cstring2 \""
        + layout_text(secondary)
        + "\" "
        + "xv 50 yv 164 string2 \" kills     goals    secrets\" "
        + "xv 50 yv 172 string2 \""
        + help_tallies(kills, total_kills, goals, total_goals, secrets, total_secrets)
        + "\" ";
}

impl q2_key_number(name: str) -> int {
    if len(name) == 1 {
        return ord(name);
    }
    return Q2_KEY_NUMBERS.get(name.upper(), 256);
}

impl q2_item_hotkeys(names: list[str], bindings: list[str]) -> dict[str, str] {
    hotkeys: dict[str, str] = {};
    for index in range(min(len(names), len(bindings))) {
        command = bindings[index].lower();
        if not command.startswith("use ") {
            continue;
        }
        if command not in hotkeys or q2_key_number(names[index]) < q2_key_number(hotkeys[command]) {
            hotkeys[command] = names[index];
        }
    }
    return hotkeys;
}

impl q2_item_counts(player: Player, rules: list[WeaponRule]) -> dict[str, int] {
    counts: dict[str, int] = {};
    if player.armor > 0 {
        worn = "armor_body"
            if player.armor_ratio >= 0.8
            else ("armor_combat" if player.armor_ratio >= 0.6 else "armor_jacket");
        counts[worn] = player.armor;
    }
    for rule in rules {
        if not rule.hand_thrown and quantity(player.inventory, "weapon_" + rule.key) > 0 {
            counts[rule.key] = 1;
        }
    }
    for item in Q2_INVENTORY_ORDER {
        if item[0] not in counts {
            amount = quantity(player.inventory, item[0]);
            if amount > 0 {
                counts[item[0]] = amount;
            }
        }
    }
    return counts;
}

impl q2_step_item(counts: dict[str, int], selected: str, step: int) -> str {
    order = [item[0] for item in Q2_INVENTORY_ORDER];
    total = len(order);
    start = order.index(selected) if selected in order else (-1 if step > 0 else total);
    for offset in range(1, total + 1) {
        kind = order[(start + step * offset) % total];
        if counts.get(kind, 0) > 0 and kind in Q2_USABLE_ITEMS {
            return kind;
        }
    }
    return "";
}

impl q2_validate_item(counts: dict[str, int], selected: str) -> str {
    if counts.get(selected, 0) > 0 {
        return selected;
    }
    return q2_step_item(counts, selected, 1);
}

impl q2_inventory_rows(
    player: Player, rules: list[WeaponRule], selected: str, hotkeys: dict[str, str] = {}
) -> list[InventoryRow] {
    counts = q2_item_counts(player, rules);
    rows: list[InventoryRow] = [];
    for item in Q2_INVENTORY_ORDER {
        if item[0] in counts {
            rows.append(
                InventoryRow(
                    bind=hotkeys.get("use " + item[1].lower(), ""),
                    count=counts[item[0]],
                    name=item[1],
                    selected=item[0] == selected,
                ),
            );
        }
    }
    for (kind, shown) in Q2_PICKUPS.items() {
        if kind.startswith("key_") {
            amount = quantity(player.inventory, kind);
            if amount > 0 {
                rows.append(
                    InventoryRow(
                        bind=hotkeys.get("use " + shown[0].lower(), ""),
                        count=amount,
                        name=shown[0],
                        selected=kind == selected,
                    ),
                );
            }
        }
    }
    return rows;
}
