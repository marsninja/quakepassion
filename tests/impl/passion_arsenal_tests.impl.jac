impl held(player: Player, kinds: list[str]) {
    for kind in kinds {
        player.inventory spawn AdjustInventory(kind=kind, amount=1, capacity=1);
    }
}
