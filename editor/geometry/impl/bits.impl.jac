impl bit_table(game: str, which: str) -> dict[str, int] {
    if game == "q2" {
        return Q2_CONTENTS if which == "contents" else (Q2_SURFACE if which == "flags" else {});
    }
    if game == "q3" {
        return Q3_CONTENTS if which == "contents" else (Q3_SURFACE if which == "flags" else {});
    }
    return {};
}

impl bit_names(game: str, which: str) -> list[str] {
    table = bit_table(game, which);
    found: list[str] = [];
    for bit in range(32) {
        for (name, place) in table.items() {
            if place == bit {
                found.append(name);
            }
        }
    }
    return found;
}

impl bit_of(game: str, which: str, name: str) -> int {
    return bit_table(game, which).get(name.lower(), -1);
}

impl bits_named(game: str, which: str, value: int) -> str {
    table = bit_table(game, which);
    called: dict[int, str] = {};
    for (name, bit) in table.items() {
        called[bit] = name;
    }
    words: list[str] = [];
    for bit in range(32) {
        if (value >> bit) % 2 == 1 {
            words.append(called[bit] if bit in called else str(1 << bit));
        }
    }
    return " ".join(words) if len(words) > 0 else "none";
}
