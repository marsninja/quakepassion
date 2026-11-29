def roster_world(game: str, kinds: list[str]) -> World;

test "Q1 counts its bosses among the level's monsters" {
    world = roster_world("q1", ["monster_army", "monster_boss", "monster_oldone"]);
    assert monster_total(world) == 3;
}

test "Q2 leaves insane marines out of the total and the kills" {
    world = roster_world("q2", ["monster_soldier", "misc_insane", "turret_driver"]);
    assert monster_total(world) == 2;
    state = CombatState(game="q2");
    for enemy in [world ->:HasOpponent:->][?:Opponent] {
        damage_opponent(enemy, 1000, state=state);
    }
    assert state.kills == 2;
}
