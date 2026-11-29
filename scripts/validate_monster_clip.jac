import os;
def clip_shown(stopped: CollisionMap, passing: CollisionMap, hulls: list[int]) -> int;

with entry {
    directory = os.getenv("HOME", "") + "/quake-assets/baseq2";
    total = 0;
    shown = 0;
    barred = 0;
    for name in os.getenv("QP_MAPS", "base1,train,jail4,city1").split(",") {
        level = load_level(World(), directory, name, "q2");
        player = level.collision;
        monster = player.for_body(player.eye_height, 0.0, None, None, "monster");
        for_monsters = [
            hull
            for hull in sorted(list(player.monster_clips))
            if player.models[hull] == 0
        ];
        for_players = [
            hull
            for hull in sorted(list(player.player_clips))
            if player.models[hull] == 0
        ];
        moving = len(player.monster_clips)
            + len(player.player_clips)
            - len(for_monsters)
            - len(for_players);
        stops_monsters = clip_shown(monster, player, for_monsters);
        stops_players = clip_shown(player, monster, for_players);
        print(
            "MONSTER CLIP",
            name,
            "| monster clip brushes",
            len(for_monsters),
            "stopping only monsters",
            stops_monsters,
            "| player clip brushes",
            len(for_players),
            "stopping only players",
            stops_players,
            "| on movers",
            moving,
        );
        total += len(for_monsters);
        shown += stops_monsters;
        barred += stops_players;
    }
    assert total > 0 and shown > 0 and barred > 0;
    print("MONSTER CLIP PASS");
}
