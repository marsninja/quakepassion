impl is_key_class(classname: str) -> bool {
    return classname.startswith("key_")
        or classname.startswith("item_key")
        or classname == "item_sigil"
        or classname.startswith("item_runekey");
}

impl is_exit_class(classname: str) -> bool {
    return classname in [
        "trigger_changelevel",
        "target_changelevel",
        "trigger_exit",
        "target_exit",
    ];
}

impl objectives(entities: list[dict[str, str]]) -> list[tuple[int, str]] {
    keys: list[tuple[int, str]] = [];
    openers: list[tuple[int, str]] = [];
    exits: list[tuple[int, str]] = [];
    for (index, fields) in enumerate(entities) {
        kind = fields.get("classname", "");
        called = kind + (" " + fields["targetname"] if fields.get("targetname", "") else "");
        if is_key_class(kind) {
            keys.append((index, "the key " + called));
        } elif is_exit_class(kind) {
            exits.append((index, "the way out (" + called + ")"));
        } elif kind == "func_button"
            or (
                kind.startswith("trigger_") and fields.get("target", "") and kind != "trigger_relay"
            )
        {
            openers.append((index, called + ", which fires " + fields.get("target", "nothing")));
        }
    }
    return keys + openers + exits;
}
