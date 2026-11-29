impl brush_kind(classname: str, materials: list[str]) -> str {
    if classname.startswith("trigger_") {
        return "trigger";
    }
    found = "";
    for material in materials {
        last = material.lower().replace(":", "/").split("/")[-1];
        kind = UNSEEN_WORDS.get(last, "");
        if not kind {
            for (word, what) in UNSEEN_WORDS.items() {
                if last.startswith(word + "_") or last.endswith("_" + word) {
                    kind = what;
                }
            }
        }
        if not kind {
            return "";
        }
        if kind == "trigger" or not found {
            found = kind;
        }
    }
    return found;
}

impl kind_tint(kind: str) -> int {
    if kind == "trigger" {
        return 0xf5c542;
    }
    if kind == "clip" {
        return 0xe54fd0;
    }
    return 0x4fd0e5 if kind == "hint" else -1;
}
