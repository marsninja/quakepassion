impl row_starts(text: str, widths: list[int], room: int) -> list[int] {
    starts: list[int] = [0];
    used = 0;
    gap = -1;
    for i in range(len(text)) {
        if text[i] == "\n" {
            starts.append(i + 1);
            used = 0;
            gap = -1;
            continue;
        }
        wide = widths[i] if i < len(widths) else 0;
        if used + wide > room and i > starts[-1] {
            begin = gap if gap > starts[-1] else i;
            starts.append(begin);
            used = 0;
            for j in range(begin, i) {
                used += widths[j] if j < len(widths) else 0;
            }
            gap = -1;
        }
        used += wide;
        if text[i] == " " {
            gap = i + 1;
        }
    }
    return starts;
}

impl row_of(starts: list[int], place: int) -> int {
    found = 0;
    for (row, begin) in enumerate(starts) {
        if begin <= place {
            found = row;
        }
    }
    return found;
}

impl row_span(text: str, starts: list[int], row: int) -> tuple[int, int] {
    if row < 0 or row >= len(starts) {
        return (len(text), len(text));
    }
    begin = starts[row];
    end = starts[row + 1] if row + 1 < len(starts) else len(text);
    if end > begin and text[end - 1] == "\n" {
        end -= 1;
    }
    return (begin, end);
}

impl row_line(text: str, starts: list[int], row: int) -> int {
    if row < 0 or row >= len(starts) {
        return 0;
    }
    begin = starts[row];
    if begin > 0 and text[begin - 1] != "\n" {
        return 0;
    }
    return text[:begin].count("\n") + 1;
}

impl passage_line(text: str) -> str {
    return text.replace("\r", "").replace("\n", "\\n");
}

impl passage_of(line: str) -> str {
    return line.replace("\\n", "\n");
}

impl combo_matches(typed: str, choices: list[str]) -> list[str] {
    wanted = typed.strip().lower();
    if not wanted {
        return list(choices);
    }
    leading: list[str] = [];
    holding: list[str] = [];
    for choice in choices {
        lowered = choice.lower();
        if lowered.startswith(wanted) {
            leading.append(choice);
        } elif wanted in lowered {
            holding.append(choice);
        }
    }
    return leading + holding;
}

impl list_first(first: int, lit: int, most: int, count: int) -> int {
    begin = first;
    if lit >= 0 and lit < begin {
        begin = lit;
    }
    if lit >= begin + most {
        begin = lit - most + 1;
    }
    return max(0, min(begin, max(0, count - most)));
}
