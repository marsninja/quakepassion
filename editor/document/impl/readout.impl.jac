impl resident_megabytes(said: str) -> float {
    word = said.strip().split("\n")[0].strip() if said.strip() else "";
    if not word.isdigit() {
        return 0.0;
    }
    return float(int(word)) / 1024.0;
}

impl memory_words(megabytes: float) -> str {
    if megabytes <= 0.0 {
        return "";
    }
    if megabytes >= 1000.0 {
        return str(round(megabytes / 1024.0, 1)) + " GB";
    }
    return str(int(round(megabytes))) + " MB";
}

impl flash_level(now: float, last: float, span: float = 1.0) -> float {
    if last < 0.0 or now < last {
        return 0.0;
    }
    return max(0.0, 1.0 - (now - last) / max(0.001, span));
}

impl graph_places(places: list[list[int]], wide: int, tall: int, gap: int) -> list[list[int]] {
    found: list[list[int]] = [];
    most_x = 0;
    most_y = 0;
    for place in places {
        x = gap + place[0] * (wide + gap);
        y = gap + place[1] * (tall + gap);
        found.append([x, y]);
        most_x = max(most_x, x + wide + gap);
        most_y = max(most_y, y + tall + gap);
    }
    found.append([most_x, most_y]);
    return found;
}

impl journal_text(steps: list[tuple[str, str]]) -> str {
    blocks: list[str] = [];
    for (label, text) in steps {
        blocks.append(JOURNAL_MARK + label.replace("\n", " ") + "\n" + text.rstrip("\n") + "\n");
    }
    return "".join(blocks);
}

impl read_journal(text: str) -> list[tuple[str, str]] {
    found: list[tuple[str, str]] = [];
    label = "";
    body: list[str] = [];
    inside = False;
    for line in text.split("\n") {
        if line.startswith(JOURNAL_MARK) {
            if inside {
                found.append((label, "\n".join(body).rstrip("\n") + "\n"));
            }
            label = line[len(JOURNAL_MARK):].strip();
            body = [];
            inside = True;
        } elif inside {
            body.append(line);
        }
    }
    if inside {
        found.append((label, "\n".join(body).rstrip("\n") + "\n"));
    }
    return found;
}
