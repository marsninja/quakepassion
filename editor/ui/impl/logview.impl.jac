impl log_reach(count: int, rows: int) -> int {
    return max(0, count - max(1, rows));
}

impl log_window(lines: list[str], rows: int, back: int = 0) -> list[str] {
    tall = max(1, rows);
    gone = max(0, min(back, log_reach(len(lines), tall)));
    last = len(lines) - gone;
    return lines[max(0, last - tall):last];
}

impl log_fitted(line: str, letters: int) -> str {
    if letters < 4 or len(line) <= letters {
        return line[:max(0, letters)];
    }
    return line[:letters - 3] + "...";
}
