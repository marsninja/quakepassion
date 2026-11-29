impl read_setting(line: str) -> Setting | None {
    parts = [part.strip() for part in line.split("|")];
    if len(parts) < 4 or not parts[0] or "%" not in parts[3] {
        return None;
    }
    kinds = parts[4] if len(parts) > 4 else "";
    return Setting(
        name=parts[0],
        subject=parts[1],
        label=parts[2],
        order=parts[3],
        choices=[word for word in kinds.split(",") if word] if kinds != "#" else [],
        numeric=kinds == "#",
        help=parts[5] if len(parts) > 5 else "",
    );
}

impl settings_table -> list[Setting] {
    found: list[Setting] = [];
    for line in SETTING_TABLE {
        read = read_setting(line);
        if read is not None {
            found.append(read);
        }
    }
    return found;
}

impl is_number(words: str) -> bool {
    try {
        float(words);
        return True;
    } except ValueError {
        return False;
    }
}

impl setting_takes(setting: Setting, value: str) -> bool {
    if not value or "\n" in value or ";" in value or "\"" in value {
        return False;
    }
    if setting.numeric {
        return is_number(value);
    }
    return len(setting.choices) == 0 or value in setting.choices;
}

impl setting_value(lines: list[str], setting: Setting) -> str {
    halves = setting.order.split("%");
    found = "";
    for line in lines {
        if not line.startswith(halves[0])
            or not line.endswith(halves[1])
            or len(line) < len(halves[0]) + len(halves[1])
        {
            continue;
        }
        value = line[len(halves[0]):len(line) - len(halves[1])].strip().strip("\"");
        if setting_takes(setting, value) {
            found = value;
        }
    }
    return found;
}

impl setting_order(setting: Setting, value: str) -> str {
    shown = value.strip();
    if not setting_takes(setting, shown) {
        return "";
    }
    return setting.order.replace("%", shown);
}

impl colour_parts(words: str) -> list[int] {
    digits = words.strip().lower().lstrip("#");
    if len(digits) != 6 {
        return [];
    }
    parts: list[int] = [];
    for at in [0, 2, 4] {
        try {
            parts.append(int(digits[at:at + 2], 16));
        } except ValueError {
            return [];
        }
    }
    return parts;
}

impl colour_words(red: int, green: int, blue: int) -> str {
    marks = "0123456789abcdef";
    said = "";
    for part in [red, green, blue] {
        held = max(0, min(255, part));
        said += marks[held // 16] + marks[held % 16];
    }
    return said;
}
