impl ConsoleName.answers(word: str) -> bool {
    return self.name.lower() == word.lower();
}

impl Cvar.postinit {
    if self.reset_text and not self.text {
        self.assign(self.reset_text);
        self.modified = False;
    }
}

impl Cvar.answers(word: str) -> bool {
    lowered = word.lower();
    if self.name.lower() == lowered {
        return True;
    }
    for alias in self.aliases {
        if alias.lower() == lowered {
            return True;
        }
    }
    return False;
}

impl Cvar.assign(value: str) -> bool {
    shown = value.strip();
    parsed = cvar_number(shown);
    if self.kind == "bool" {
        shown = "1" if parsed != 0.0 else "0";
        parsed = float(shown);
    } elif self.kind == "int" or self.kind == "float" {
        bounded = parsed;
        if self.low < self.high {
            bounded = max(self.low, min(self.high, parsed));
        }
        if self.kind == "int" {
            bounded = float(int(bounded));
        }
        shown = cvar_number_text(bounded);
        parsed = bounded;
    }
    changed = shown != self.text;
    self.text = shown;
    self.number = parsed;
    self.integer = int(parsed);
    if changed {
        self.modified = True;
    }
    return changed;
}

impl Cvar.on -> bool {
    return self.number != 0.0;
}

impl Cvar.flag_letters -> str {
    return ("R" if self.flags & CVAR_ROM else " ")
        + ("A" if self.flags & CVAR_ARCHIVE else " ")
        + ("U" if self.flags & CVAR_USER_CREATED else " ");
}

impl cvar_number(text: str) -> float {
    end = 0;
    seen_digit = False;
    seen_point = False;
    seen_exponent = False;
    i = 0;
    if i < len(text) and text[i] in ["-", "+"] {
        i += 1;
    }
    while i < len(text) {
        c = text[i];
        if c >= "0" and c <= "9" {
            seen_digit = True;
            end = i + 1;
        } elif c == "." and not seen_point and not seen_exponent {
            seen_point = True;
        } elif (c == "e" or c == "E") and seen_digit and not seen_exponent {
            seen_exponent = True;
            if i + 1 < len(text) and text[i + 1] in ["-", "+"] {
                i += 1;
            }
        } else {
            break;
        }
        i += 1;
    }
    if not seen_digit {
        return 0.0;
    }
    try {
        return float(text[:end]);
    } except Exception {
        return 0.0;
    }
}

impl cvar_number_text(value: float) -> str {
    if value == float(int(value)) and abs(value) < 1000000000.0 {
        return str(int(value));
    }
    text = str(value);
    if "." in text and "e" not in text {
        while text.endswith("0") {
            text = text[:-1];
        }
        if text.endswith(".") {
            text = text[:-1];
        }
    }
    return text;
}
