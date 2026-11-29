impl chord_parts(chord: str) -> tuple[str, str] {
    held_ctrl = False;
    held_shift = False;
    word = chord.strip();
    going = True;
    while going {
        lowered = word.lower();
        if lowered.startswith("ctrl+") and len(word) > 5 {
            held_ctrl = True;
            word = word[5:];
        } elif lowered.startswith("shift+") and len(word) > 6 {
            held_shift = True;
            word = word[6:];
        } else {
            going = False;
        }
    }
    return (("ctrl+" if held_ctrl else "") + ("shift+" if held_shift else ""), word);
}

impl layer_of(layers: dict[str, Keyboard], held: str) -> Keyboard {
    if held not in layers {
        made = Keyboard();
        made.boot();
        layers[held] = made;
    }
    return layers[held];
}

impl bind_chord(layers: dict[str, Keyboard], chord: str, command: str) -> str {
    parts = chord_parts(chord);
    board = layer_of(layers, parts[0]);
    found = board.key(parts[1], make=bool(command));
    if found is None {
        return "";
    }
    board.set_binding(found.name, command);
    return parts[0] + found.name.lower();
}

impl chord_command(layers: dict[str, Keyboard], held: str, key_name: str) -> str {
    if held not in layers {
        return "";
    }
    found = layers[held].key(key_name);
    return found.binding if found is not None else "";
}

impl bound_chords(layers: dict[str, Keyboard]) -> list[tuple[str, str]] {
    found: dict[str, str] = {};
    for held in CHORD_LAYERS {
        if held not in layers {
            continue;
        }
        search = layers[held] spawn BoundKeys();
        for at in range(len(search.names)) {
            found[held + search.names[at].lower()] = search.bindings[at];
        }
    }
    return [(chord, found[chord]) for chord in sorted(found.keys())];
}
