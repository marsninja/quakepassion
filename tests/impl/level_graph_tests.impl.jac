impl keyed_row -> LevelGraph {
    atlas = row_graph(6);
    add_opener(atlas, "pickup", "key_gold", [place_of(atlas, 2)], "key_gold");
    add_gate(atlas, 7, ["key_gold"], [place_of(atlas, 4)]);
    secret = side_place(atlas, 9, place_of(atlas, 3));
    add_gate(atlas, 8, ["open:8"], [secret]);
    add_opener(
        atlas,
        "shoot",
        "open:8",
        [place_of(atlas, 1), place_of(atlas, 2), place_of(atlas, 3)],
        "button",
    );
    add_thing(atlas, "monster_army", place_of(atlas, 5));
    return atlas;
}
