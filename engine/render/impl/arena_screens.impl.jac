impl prop_width(text: str) -> int {
    width = 0;
    for c in text {
        code = ord(c) & 127;
        if PROP_MAP[max(0, code - 32)][2] != -1 and code >= 32 {
            width += PROP_MAP[code - 32][2] + PROP_GAP_WIDTH;
        }
    }
    return max(0, width - PROP_GAP_WIDTH);
}

impl Screen.x(value: float) -> float {
    return self.left + value * self.scale;
}

impl Screen.y(value: float) -> float {
    return value * self.scale;
}

impl Screen.size(value: float) -> float {
    return value * self.scale;
}

impl screen_for(width: int, height: int) -> Screen {
    scale = float(height) / 480.0;
    return Screen(
        scale=scale, left=(float(width) - 640.0 * scale) * 0.5, width=width, height=height
    );
}

impl fill(hud: HudRenderer, view: Screen, x: float, y: float, w: float, h: float, tint: list[int]) {
    if not hud.has_pic("white") {
        hud.add(
            "white", Texture(name="white", width=1, height=1, pixels=bytes([255, 255, 255, 255]))
        );
    }
    hud.blit("white", view.x(x), view.y(y), view.size(w), view.size(h), tint);
}

impl cell_text(
    hud: HudRenderer,
    view: Screen,
    text: str,
    x: float,
    y: float,
    w: float,
    h: float,
    tint: list[int],
    shadow: bool = True,
) {
    if shadow {
        cell_line(hud, view, text, x + 2.0, y + 2.0, w, h, [0, 0, 0, tint[3]]);
    }
    cell_line(hud, view, text, x, y, w, h, tint);
}

impl cell_line(
    hud: HudRenderer,
    view: Screen,
    text: str,
    x: float,
    y: float,
    w: float,
    h: float,
    tint: list[int],
) {
    for i in range(len(text)) {
        code = ord(text[i]) & 255;
        if code == 32 {
            continue;
        }
        column = float(code % 16) / 16.0;
        row = float(code // 16) / 16.0;
        hud.blit(
            "conchars",
            view.x(x + float(i) * w),
            view.y(y),
            view.size(w),
            view.size(h),
            tint,
            column,
            row,
            column + 1.0 / 16.0,
            row + 1.0 / 16.0,
        );
    }
}

impl prop_text(
    hud: HudRenderer,
    view: Screen,
    text: str,
    x: float,
    y: float,
    tint: list[int],
    align: str = "left",
    size: float = 1.0,
    shadow: bool = True,
) {
    width = float(prop_width(text)) * size;
    if align == "center" {
        x -= width * 0.5;
    } elif align == "right" {
        x -= width;
    }
    if shadow {
        prop_line(hud, view, text, x + 2.0, y + 2.0, [0, 0, 0, tint[3]], size);
    }
    prop_line(hud, view, text, x, y, tint, size);
}

impl prop_line(
    hud: HudRenderer, view: Screen, text: str, x: float, y: float, tint: list[int], size: float
) {
    for c in text {
        code = ord(c) & 127;
        if code < 32 {
            continue;
        }
        glyph = PROP_MAP[code - 32];
        if glyph[2] == -1 {
            continue;
        }
        if code != 32 {
            u = float(glyph[0]) / 256.0;
            v = float(glyph[1]) / 256.0;
            hud.blit(
                "font_prop",
                view.x(x),
                view.y(y),
                view.size(float(glyph[2]) * size),
                view.size(float(PROP_HEIGHT) * size),
                tint,
                u,
                v,
                u + float(glyph[2]) / 256.0,
                v + float(PROP_HEIGHT) / 256.0,
            );
        }
        x += float(glyph[2] + PROP_GAP_WIDTH) * size;
    }
}

impl right_aligned(value: int, digits: int) -> str {
    text = str(value);
    while len(text) < digits {
        text = " " + text;
    }
    return text;
}

impl left_aligned(text: str, digits: int) -> str {
    while len(text) < digits {
        text = text + " ";
    }
    return text;
}

impl place_tint(rank: int) -> list[int] {
    if rank == 0 {
        return [0, 0, 255, 255];
    }
    if rank == 1 {
        return [255, 0, 0, 255];
    }
    return [255, 255, 0, 255] if rank == 2 else [255, 255, 255, 255];
}

impl rank_highlight(rank: int) -> list[int] {
    alpha = int(0.7 * 255.0);
    if rank == 0 {
        return [0, 0, 178, alpha];
    }
    if rank == 1 {
        return [178, 0, 0, alpha];
    }
    return [178, 178, 0, alpha] if rank == 2 else [178, 178, 178, alpha];
}

impl draw_scoreboard(
    hud: HudRenderer,
    heads: HudModels | None,
    lines: list[BoardLine],
    killer: str,
    width: int,
    height: int,
    clock: float,
) {
    if not hud.has_pic("conchars") {
        return;
    }
    view = screen_for(width, height);
    white = [255, 255, 255, 255];
    if killer {
        text = "Fragged by " + killer;
        cell_text(
            hud, view, text, (640.0 - float(len(text)) * 16.0) * 0.5, 40.0, 16.0, 16.0, white
        );
    }
    for line in lines {
        if line.human {
            prefix = "Tied for " if line.tied else "";
            place = ["1st", "2nd", "3rd"][line.rank]
                if line.rank < 3
                else str(line.rank + 1) + "th";
            rest = " place with " + str(line.score);
            total = float(len(prefix + place + rest)) * 16.0;
            x = (640.0 - total) * 0.5;
            cell_text(hud, view, prefix, x, 60.0, 16.0, 16.0, white);
            x += float(len(prefix)) * 16.0;
            cell_text(hud, view, place, x, 60.0, 16.0, 16.0, place_tint(line.rank));
            x += float(len(place)) * 16.0;
            cell_text(hud, view, rest, x, 60.0, 16.0, 16.0, white);
        }
    }
    for (pic, x) in [("tab_score", 176.0), ("tab_time", 344.0), ("tab_name", 416.0)] {
        hud.blit(pic, view.x(x), view.y(86.0), view.size(64.0), view.size(32.0));
    }
    y = 118.0;
    for line in lines[:7] {
        draw_score_line(hud, heads, view, line, y, width, height, clock);
        y += 40.0;
    }
}

impl draw_score_line(
    hud: HudRenderer,
    heads: HudModels | None,
    view: Screen,
    line: BoardLine,
    y: float,
    width: int,
    height: int,
    clock: float,
) {
    white = [255, 255, 255, 255];
    icon_x = 80.0;
    head_x = 112.0;
    if line.skill >= 1 and line.skill <= 5 {
        hud.blit(
            "skill" + str(line.skill),
            view.x(icon_x),
            view.y(y - 8.0),
            view.size(32.0),
            view.size(32.0),
        );
    }
    head = line.head;
    if heads is not None and head is not None and heads.target.prepare_size(256, 256) {
        heads.icon(
            hud,
            head,
            line.head_origin,
            180.0,
            0.0,
            view.x(head_x),
            view.y(y - 16.0),
            view.size(48.0),
            width,
            height,
            clock,
        );
    } elif line.icon {
        hud.blit(line.icon, view.x(head_x), view.y(y - 16.0), view.size(48.0), view.size(48.0));
    }
    if line.human {
        fill(hud, view, 176.0, y, 640.0 - 128.0, 17.0, rank_highlight(line.rank));
    }
    text = right_aligned(line.score, 5)
        + "      "
        + right_aligned(line.minutes, 4)
        + " "
        + line.name;
    cell_text(hud, view, text, 160.0, y, 16.0, 16.0, white);
    x = 416.0;
    for (kind, count) in [
        ("excellent", line.excellent),
        ("impressive", line.impressive),
        ("gauntlet", line.gauntlet),
    ] {
        if count <= 0 {
            continue;
        }
        hud.blit("medal_" + kind, view.x(x), view.y(y + 18.0), view.size(16.0), view.size(16.0));
        label = str(count);
        cell_text(hud, view, label, x + 18.0, y + 18.0, 8.0, 16.0, white, False);
        x += 26.0 + 8.0 * float(len(label));
    }
}

impl Postgame.update(now: float) -> list[str] {
    cues: list[str] = [];
    if self.phase == 1 {
        if now - self.phase_start >= 1.0 and not self.announced {
            self.announced = True;
            if self.winner_sound {
                cues.append(self.winner_sound);
            }
        }
        if now - self.phase_start >= 5.0 {
            self.enter(2, now);
        }
    }
    if self.phase == 2 {
        elapsed = now - self.phase_start;
        shown = int(elapsed / AWARD_TIME);
        while self.played < len(self.medals) and self.played <= shown {
            cues.append(MEDAL_SOUNDS.get(self.medals[self.played], ""));
            self.played += 1;
        }
        if elapsed >= float(len(self.medals)) * AWARD_TIME and elapsed >= 5.0 {
            self.enter(3, now);
        }
    }
    return [cue for cue in cues if cue];
}

impl Postgame.enter(phase: int, now: float) {
    self.phase = phase;
    self.phase_start = now;
    self.ignore_until = now + 0.25;
}

impl Postgame.key(now: float, pressed: str) -> str {
    if now < self.ignore_until {
        return "";
    }
    if self.phase == 1 {
        self.announced = True;
        self.enter(2, now);
        return "";
    }
    if self.phase == 2 {
        self.played = len(self.medals);
        self.enter(3, now);
        return "";
    }
    if pressed == "left" {
        self.focus = max(0, self.focus - 1);
    } elif pressed == "right" {
        self.focus = min(2, self.focus + 1);
    } elif pressed == "enter" {
        return ["menu", "replay", "next"][self.focus];
    }
    return "";
}

impl draw_loading_info(hud: HudRenderer, loading: str, lines: list[str], width: int, height: int) {
    view = screen_for(width, height);
    white = [255, 255, 255, 255];
    shot = "levelshot" if hud.has_pic("levelshot") else "unknownmap";
    hud.blit(shot, 0.0, 0.0, float(width), float(height));
    hud.flush();
    if hud.has_pic("levelshot_detail") {
        rlSetBlendFactors(i32(774), i32(768), i32(32774));
        BeginBlendMode(i32(6));
        hud.blit(
            "levelshot_detail", 0.0, 0.0, float(width), float(height), white, 0.0, 0.0, 2.5, 2.0
        );
        hud.flush();
        EndBlendMode();
    }
    if not hud.has_pic("font_prop") {
        return;
    }
    prop_text(hud, view, "Loading... " + loading, 320.0, 128.0 - 32.0, white, "center", 0.75);
    y = 180.0 - 32.0;
    for line in lines {
        prop_text(hud, view, line, 320.0, y, white, "center", 0.75);
        y += float(PROP_HEIGHT);
    }
    hud.flush();
}

impl draw_postgame(hud: HudRenderer, board: Postgame, now: float, width: int, height: int) {
    view = screen_for(width, height);
    white = [255, 255, 255, 255];
    if hud.has_pic("font_prop") {
        if len(board.places) > 2 {
            prop_text(hud, view, board.places[2], 510.0, 480.0 - 64.0 - 27.0, white, "center");
        }
        if len(board.places) > 1 {
            prop_text(hud, view, board.places[1], 130.0, 480.0 - 64.0 - 27.0, white, "center");
        }
        if board.places {
            prop_text(hud, view, board.places[0], 320.0, 480.0 - 64.0 - 54.0, white, "center");
        }
    }
    if board.phase == 2 and board.medals {
        elapsed = now - board.phase_start;
        index = min(len(board.medals) - 1, int(elapsed / AWARD_TIME));
        if elapsed < float(len(board.medals)) * AWARD_TIME {
            fade = int(
                255.0 * max(0.0, (AWARD_TIME - (elapsed - float(index) * AWARD_TIME)) / AWARD_TIME)
            );
            if hud.has_pic("font_prop") {
                prop_text(
                    hud,
                    view,
                    MEDAL_NAMES.get(board.medals[index], ""),
                    320.0,
                    64.0,
                    [255, 255, 255, fade],
                    "center",
                    1.0,
                    False,
                );
            }
            draw_medals(hud, view, board, index + 1);
        }
    }
    if board.phase == 3 {
        draw_medals(hud, view, board, len(board.medals));
        pulse = int(255.0 * (0.75 + 0.25 * math.sin(now * 2.0 * math.pi * 1.5)));
        spots = [0.0, 320.0 - 64.0, 640.0 - 128.0];
        names = ["menu", "replay", "next"];
        for i in range(3) {
            pic = "button_" + names[i] + ("_1" if i == board.focus else "_0");
            tint = [255, 255, 255, pulse] if i == board.focus else white;
            hud.blit(
                pic, view.x(spots[i]), view.y(480.0 - 64.0), view.size(128.0), view.size(64.0), tint
            );
        }
    }
    count = len(board.scores);
    first = 0;
    if count > 3 {
        first = int((now - board.board_start) / 1.5) % (count + 2);
    }
    for row in range(3) {
        index = first + row;
        if index > count + 1 {
            index -= count + 2;
        }
        if index < count {
            cell_text(
                hud,
                view,
                board.scores[index],
                640.0 - 31.0 * 8.0,
                float(row) * 16.0,
                8.0,
                16.0,
                white,
                False,
            );
        }
    }
}

impl draw_medals(hud: HudRenderer, view: Screen, board: Postgame, shown: int) {
    for n in range(min(shown, len(board.medals), len(MEDAL_SPOTS))) {
        x = float(MEDAL_SPOTS[n]);
        kind = board.medals[n];
        hud.blit("medal_" + kind, view.x(x), view.y(64.0), view.size(48.0), view.size(48.0));
        amount = board.amounts[n];
        label = "";
        if kind == "accuracy" {
            label = str(amount) + "%";
        } elif amount != 1 {
            label = str(amount);
        }
        if label {
            cell_text(
                hud,
                view,
                label,
                x + 24.0 - float(len(label)) * 8.0,
                64.0 + 52.0,
                16.0,
                16.0,
                [255, 255, 0, 255],
            );
        }
    }
}

impl postgame_score_line(rank: int, tied: bool, name: str, score: int) -> str {
    return ("(tie) " if tied else "      ")
        + "#"
        + str(rank + 1)
        + ": "
        + left_aligned(name[:16], 16)
        + " "
        + right_aligned(score, 2);
}
