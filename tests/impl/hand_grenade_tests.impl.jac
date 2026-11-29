impl grenades(player: Player, state: CombatState) {
    equip_player(player, state, "q2");
    player.inventory spawn AdjustInventory(kind="grenades", amount=2, capacity=50);
    assert select_weapon(player, state, 11);
}
