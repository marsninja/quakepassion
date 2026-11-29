impl Box.lays_across -> bool {
    return self.across;
}

impl Box.wanted(canvas: Canvas, across: bool) -> int {
    if self.fixed(across) > 0 {
        return self.size;
    }
    total = 0;
    count = 0;
    for kid in self.kids() {
        if not kid.shown {
            continue;
        }
        length = kid.wanted(canvas, across);
        if across == self.across {
            total += length;
            count += 1;
        } else {
            total = max(total, length);
        }
    }
    if across == self.across and count > 1 {
        total += self.gap * (count - 1);
    }
    return total + 2 * self.pad;
}

impl Box.place(canvas: Canvas) {
    inner = self.area.inset(self.pad);
    shown = [kid for kid in self.kids() if kid.shown];
    if not shown {
        return;
    }
    room = (inner.w if self.across else inner.h) - self.gap * (len(shown) - 1);
    lengths: list[int] = [];
    fixed = 0;
    shares = 0;
    for kid in shown {
        length = 0 if kid.grow > 0 else kid.wanted(canvas, self.across);
        lengths.append(length);
        fixed += length;
        shares += kid.grow;
    }
    spare = max(0, room - fixed);
    handed = 0;
    last_growing = -1;
    for i in range(len(shown)) {
        if shown[i].grow > 0 {
            lengths[i] = (spare * shown[i].grow) // shares;
            handed += lengths[i];
            last_growing = i;
        }
    }
    if last_growing >= 0 {
        lengths[last_growing] += spare - handed;
    }
    at = inner.x if self.across else inner.y;
    for i in range(len(shown)) {
        if self.across {
            shown[i].area = Rect(x=at, y=inner.y, w=lengths[i], h=inner.h);
        } else {
            shown[i].area = Rect(x=inner.x, y=at, w=inner.w, h=lengths[i]);
        }
        at += lengths[i] + self.gap;
    }
}

impl Box.draw(canvas: Canvas) {
    if self.fill {
        canvas.fill(self.area, theme_ink(canvas, self.fill));
    }
    if self.rim {
        canvas.outline(self.area, theme_ink(canvas, self.rim));
    }
}

impl Box.solid -> bool {
    return bool(self.fill);
}

impl theme_ink(canvas: Canvas, name: str) -> Ink {
    theme = canvas.theme;
    if name == "panel" {
        return theme.panel;
    }
    if name == "raised" {
        return theme.raised;
    }
    if name == "header" {
        return theme.header;
    }
    if name == "border" {
        return theme.border;
    }
    if name == "field" {
        return theme.field;
    }
    if name == "dim" {
        return theme.dim;
    }
    if name == "faint" {
        return theme.faint;
    }
    if name == "accent" {
        return theme.accent;
    }
    if name == "warn" {
        return theme.warn;
    }
    if name == "good" {
        return theme.good;
    }
    if name == "window" {
        return theme.window;
    }
    return theme.text;
}

impl Label.wanted(canvas: Canvas, across: bool) -> int {
    if self.fixed(across) > 0 {
        return self.size;
    }
    size = canvas.theme.small if self.small else 0;
    if across {
        return canvas.text_width(self.text, size) + 2 * self.pad;
    }
    return canvas.theme.row;
}

impl Label.draw(canvas: Canvas) {
    canvas.label(
        self.text,
        self.area,
        theme_ink(canvas, self.tone),
        self.align,
        self.pad,
        canvas.theme.small if self.small else 0,
    );
}

impl Header.wanted(canvas: Canvas, across: bool) -> int {
    if across {
        return canvas.text_width(self.text) + 2 * canvas.theme.pad;
    }
    return canvas.theme.row + 2;
}

impl Header.draw(canvas: Canvas) {
    canvas.fill(self.area, canvas.theme.header);
    canvas.label(
        self.text.upper(), self.area, canvas.theme.dim, -1, canvas.theme.pad, canvas.theme.small
    );
    canvas.line(
        self.area.x,
        self.area.bottom() - 1,
        self.area.right(),
        self.area.bottom() - 1,
        canvas.theme.border,
    );
}

impl Header.solid -> bool {
    return True;
}

impl PushButton.asks -> str {
    return self.command;
}

impl PushButton.wanted(canvas: Canvas, across: bool) -> int {
    if self.fixed(across) > 0 {
        return self.size;
    }
    if across {
        mark = canvas.theme.row - 6 if self.glyph else 0;
        words = canvas.text_width(self.text) if self.text else 0;
        return words + mark + 2 * canvas.theme.pad + 4 + (4 if self.glyph and self.text else 0);
    }
    return canvas.theme.row + 2;
}

impl PushButton.draw(canvas: Canvas) {
    theme = canvas.theme;
    back = theme.raised;
    front = theme.text if self.enabled else theme.faint;
    if self.bold or self.lit {
        back = theme.accent;
        front = theme.on_accent;
    }
    if self.enabled and self.held and self.hovered {
        back = theme.press if not (self.bold or self.lit) else theme.accent.faded(200);
    } elif self.enabled and self.hovered and not (self.bold or self.lit) {
        back = theme.hover;
    }
    canvas.fill(self.area, back);
    canvas.outline(self.area, theme.border);
    at = self.area.x + theme.pad + 2;
    if self.glyph {
        side = theme.row - 10;
        if not self.text {
            at = self.area.x + (self.area.w - side) // 2;
        }
        draw_glyph(canvas, self.glyph, at, self.area.y + (self.area.h - side) // 2, side, front);
        at += side + 4;
    }
    if self.text {
        if self.glyph {
            canvas.label(
                self.text, Rect(x=at, y=self.area.y, w=self.area.right() - at, h=self.area.h), front
            );
        } else {
            canvas.label(self.text, self.area, front, 0);
        }
    }
}

impl PushButton.on(event: UiEvent, stage: Stage) -> bool {
    if event.kind == "click" and event.button == 0 {
        stage.emit(self.command);
        return True;
    }
    return event.kind in ["press", "release", "double", "drag"];
}

impl PushButton.solid -> bool {
    return True;
}

impl draw_glyph(canvas: Canvas, name: str, x: int, y: int, side: int, color: Ink) {
    if name == "play" or name == "right" {
        canvas.triangle(x, y, x, y + side, x + side, y + side // 2, color);
    } elif name == "left" {
        canvas.triangle(x + side, y, x, y + side // 2, x + side, y + side, color);
    } elif name == "up" {
        canvas.triangle(
            x,
            y + side - side // 4,
            x + side,
            y + side - side // 4,
            x + side // 2,
            y + side // 4,
            color,
        );
    } elif name == "plus" or name == "minus" {
        bar = max(2, side // 5);
        canvas.fill(Rect(x=x, y=y + (side - bar) // 2, w=side, h=bar), color);
        if name == "plus" {
            canvas.fill(Rect(x=x + (side - bar) // 2, y=y, w=bar, h=side), color);
        }
    } elif name == "dots" {
        dot = max(2, side // 5);
        for place in range(3) {
            canvas.fill(
                Rect(x=x + (place * (side - dot)) // 2, y=y + (side - dot) // 2, w=dot, h=dot),
                color,
            );
        }
    } elif name == "goto" {
        bar = max(2, side // 5);
        head = side // 2;
        canvas.fill(Rect(x=x, y=y + (side - bar) // 2, w=side - head, h=bar), color);
        canvas.triangle(
            x + side - head, y + 1, x + side - head, y + side - 1, x + side, y + side // 2, color
        );
    } elif name == "open" or name == "down" {
        canvas.triangle(
            x, y + side // 4, x + side // 2, y + side - side // 4, x + side, y + side // 4, color
        );
    } elif name == "pause" {
        bar = max(2, side // 3);
        canvas.fill(Rect(x=x, y=y, w=bar, h=side), color);
        canvas.fill(Rect(x=x + side - bar, y=y, w=bar, h=side), color);
    } elif name == "stop" {
        canvas.fill(Rect(x=x, y=y, w=side, h=side), color);
    } elif name == "step" {
        bar = max(2, side // 4);
        canvas.triangle(x, y, x, y + side, x + side - bar, y + side // 2, color);
        canvas.fill(Rect(x=x + side - bar, y=y, w=bar, h=side), color);
    } elif name == "check" {
        canvas.fill(Rect(x=x + 2, y=y + 2, w=side - 4, h=side - 4), color);
    } elif name == "cross" {
        canvas.line(x, y, x + side, y + side, color);
        canvas.line(x + side, y, x, y + side, color);
    }
}

impl Check.asks -> str {
    return self.command;
}

impl Check.wanted(canvas: Canvas, across: bool) -> int {
    if self.fixed(across) > 0 {
        return self.size;
    }
    if across {
        return canvas.theme.row + canvas.text_width(self.text) + canvas.theme.pad;
    }
    return canvas.theme.row;
}

impl Check.draw(canvas: Canvas) {
    theme = canvas.theme;
    side = 14;
    box = Rect(x=self.area.x + 2, y=self.area.y + (self.area.h - side) // 2, w=side, h=side);
    canvas.fill(box, theme.hover if self.hovered else theme.field);
    canvas.outline(box, theme.border);
    if self.on_now {
        canvas.fill(box.inset(3), theme.accent);
    }
    canvas.label(
        self.text,
        Rect(
            x=box.right() + 6, y=self.area.y, w=self.area.right() - box.right() - 6, h=self.area.h
        ),
        theme.text if self.enabled else theme.faint,
    );
}

impl Check.on(event: UiEvent, stage: Stage) -> bool {
    if event.kind == "click" and event.button == 0 {
        self.on_now = not self.on_now;
        if self.command {
            stage.emit(self.command + " " + ("1" if self.on_now else "0"));
        }
        return True;
    }
    return event.kind in ["press", "release", "double", "drag"];
}

impl Check.solid -> bool {
    return True;
}

impl TextField.asks -> str {
    return self.command;
}

impl TextField.show(text: str) {
    self.value = text;
    if not self.editing {
        self.draft = text;
    }
}

impl TextField.wanted(canvas: Canvas, across: bool) -> int {
    if self.fixed(across) > 0 {
        return self.size;
    }
    return 120 if across else canvas.theme.row;
}

impl TextField.text_now -> str {
    return self.draft if self.editing else self.value;
}

impl TextField.draw(canvas: Canvas) {
    theme = canvas.theme;
    canvas.fill(self.area, theme.field);
    canvas.outline(
        self.area, theme.accent if self.focused else (theme.dim if self.hovered else theme.border)
    );
    inner = Rect(x=self.area.x + 5, y=self.area.y, w=self.area.w - 10, h=self.area.h);
    text = self.text_now();
    canvas.clip(inner.within(self.clip));
    if not text and not self.focused {
        canvas.label(self.ghost, inner, theme.faint);
    }
    top = inner.y + (inner.h - theme.font) // 2;
    if self.focused {
        low = min(self.cursor, self.anchor);
        high = max(self.cursor, self.anchor);
        if high > low {
            x0 = inner.x - self.scroll + canvas.text_width(text[:low]);
            x1 = inner.x - self.scroll + canvas.text_width(text[:high]);
            canvas.fill(Rect(x=x0, y=top - 1, w=x1 - x0, h=theme.font + 3), theme.select);
        }
    }
    canvas.text(text, inner.x - self.scroll, top, theme.text if self.enabled else theme.faint);
    if self.focused and int(canvas.clock * 2.0) % 2 == 0 {
        x = inner.x - self.scroll + canvas.text_width(text[:self.cursor]);
        canvas.fill(Rect(x=x, y=top - 1, w=1, h=theme.font + 3), theme.text);
    }
    canvas.clip(self.clip);
}

impl TextField.index_at(canvas: Canvas, x: int) -> int {
    target = x - (self.area.x + 5) + self.scroll;
    text = self.draft;
    best = 0;
    gap = abs(target);
    for i in range(1, len(text) + 1) {
        off = abs(canvas.text_width(text[:i]) - target);
        if off < gap {
            gap = off;
            best = i;
        }
    }
    return best;
}

impl TextField.follow(canvas: Canvas) {
    room = max(1, self.area.w - 10);
    at = canvas.text_width(self.draft[:self.cursor]);
    if at - self.scroll > room - 2 {
        self.scroll = at - room + 2;
    }
    if at - self.scroll < 0 {
        self.scroll = at;
    }
    self.scroll = max(0, self.scroll);
}

impl TextField.commit(stage: Stage) {
    if not self.editing {
        return;
    }
    self.editing = False;
    changed = self.draft != self.value;
    self.value = self.draft;
    self.scroll = 0;
    if changed and self.command and not self.live {
        stage.emit(self.command + " " + quote_command_word(self.value));
    }
}

impl TextField.replace_selection(text: str) {
    low = min(self.cursor, self.anchor);
    high = max(self.cursor, self.anchor);
    self.draft = self.draft[:low] + text + self.draft[high:];
    self.cursor = low + len(text);
    self.anchor = self.cursor;
}

impl TextField.changed(stage: Stage) {
    self.follow(stage.canvas);
    if self.live and self.command {
        stage.emit(self.command + " " + quote_command_word(self.draft));
    }
}

impl TextField.on(event: UiEvent, stage: Stage) -> bool {
    kind = event.kind;
    if kind == "focus" {
        self.editing = True;
        self.draft = self.value;
        self.cursor = len(self.draft);
        self.anchor = 0;
        return True;
    }
    if kind == "blur" {
        self.commit(stage);
        return True;
    }
    if kind == "press" {
        self.cursor = self.index_at(stage.canvas, event.x);
        if not event.shift {
            self.anchor = self.cursor;
        }
        return True;
    }
    if kind == "double" {
        self.anchor = 0;
        self.cursor = len(self.draft);
        return True;
    }
    if kind == "drag" {
        self.cursor = self.index_at(stage.canvas, event.x);
        self.follow(stage.canvas);
        return True;
    }
    if kind == "text" {
        self.replace_selection(event.text);
        self.changed(stage);
        return True;
    }
    if kind == "key" {
        return self.key(event, stage);
    }
    return kind in ["release", "click"];
}

impl TextField.key(event: UiEvent, stage: Stage) -> bool {
    key = event.key;
    selected = self.cursor != self.anchor;
    if key == "ENTER" or key == "KP_ENTER" {
        stage.focus_on(None);
        return True;
    }
    if key == "ESCAPE" {
        self.draft = self.value;
        self.editing = False;
        stage.focus_on(None);
        return True;
    }
    if key == "TAB" {
        stage.focus_on(None);
        return False;
    }
    if event.ctrl and key == "a" {
        self.anchor = 0;
        self.cursor = len(self.draft);
        return True;
    }
    if event.ctrl and (key == "c" or key == "x") {
        low = min(self.cursor, self.anchor);
        high = max(self.cursor, self.anchor);
        if high > low {
            stage.canvas.copy(self.draft[low:high]);
            if key == "x" {
                self.replace_selection("");
                self.changed(stage);
            }
        }
        return True;
    }
    if event.ctrl and key == "v" {
        self.replace_selection(stage.canvas.copied().replace("\n", " "));
        self.changed(stage);
        return True;
    }
    if event.ctrl {
        return False;
    }
    if key == "BACKSPACE" or key == "DEL" {
        if not selected {
            if key == "BACKSPACE" and self.cursor > 0 {
                self.anchor = self.cursor - 1;
            } elif key == "DEL" and self.cursor < len(self.draft) {
                self.anchor = self.cursor + 1;
            }
        }
        self.replace_selection("");
        self.changed(stage);
        return True;
    }
    moved = True;
    if key == "LEFTARROW" {
        self.cursor = max(0, self.cursor - 1);
    } elif key == "RIGHTARROW" {
        self.cursor = min(len(self.draft), self.cursor + 1);
    } elif key == "HOME" {
        self.cursor = 0;
    } elif key == "END" {
        self.cursor = len(self.draft);
    } else {
        moved = False;
    }
    if moved {
        if not event.shift {
            self.anchor = self.cursor;
        }
        self.follow(stage.canvas);
        return True;
    }
    return len(key) == 1 or key == "SPACE";
}

impl TextField.solid -> bool {
    return True;
}

impl TextField.focusable -> bool {
    return self.enabled;
}

impl Scroll.wanted(canvas: Canvas, across: bool) -> int {
    if self.fixed(across) > 0 {
        return self.size;
    }
    best = 0;
    for kid in self.kids() {
        best = max(best, kid.wanted(canvas, across));
    }
    return best + (canvas.theme.bar if across else 0);
}

impl Scroll.reach -> int {
    return max(0, self.tall - self.area.h);
}

impl Scroll.place(canvas: Canvas) {
    self.tall = 0;
    for kid in self.kids() {
        if kid.shown {
            self.tall = max(self.tall, kid.wanted(canvas, False));
        }
    }
    self.offset = max(0, min(self.offset, self.reach()));
    bar = canvas.theme.bar if self.reach() > 0 else 0;
    for kid in self.kids() {
        kid.area = Rect(
            x=self.area.x,
            y=self.area.y - self.offset,
            w=self.area.w - bar,
            h=max(self.tall, self.area.h),
        );
    }
}

impl Scroll.thumb(canvas: Canvas) -> Rect {
    bar = canvas.theme.bar;
    length = max(20, (self.area.h * self.area.h) // max(1, self.tall));
    travel = self.area.h - length;
    top = self.area.y + (travel * self.offset) // max(1, self.reach());
    return Rect(x=self.area.right() - bar, y=top, w=bar, h=length);
}

impl Scroll.draw_over(canvas: Canvas) {
    if self.reach() <= 0 {
        return;
    }
    theme = canvas.theme;
    canvas.fill(
        Rect(x=self.area.right() - theme.bar, y=self.area.y, w=theme.bar, h=self.area.h),
        theme.header,
    );
    canvas.fill(
        self.thumb(canvas).inset(2), theme.dim if self.grabbing or self.hovered else theme.border
    );
}

impl Scroll.on(event: UiEvent, stage: Stage) -> bool {
    if event.kind == "wheel" {
        if self.reach() <= 0 {
            return False;
        }
        self.offset = max(
            0,
            min(self.reach(), self.offset - int(event.wheel * 3.0 * float(stage.canvas.theme.row))),
        );
        return True;
    }
    if event.kind == "press" {
        self.grabbing = event.x >= self.area.right() - stage.canvas.theme.bar;
        return True;
    }
    if event.kind == "drag" and self.grabbing {
        travel = max(1, self.area.h - self.thumb(stage.canvas).h);
        self.offset = max(0, min(self.reach(), self.offset + (event.dy * self.reach()) // travel));
        return True;
    }
    if event.kind == "release" {
        self.grabbing = False;
        return True;
    }
    return False;
}

impl Scroll.solid -> bool {
    return True;
}

impl Splitter.wanted(canvas: Canvas, across: bool) -> int {
    return 5 if across == self.along else 0;
}

impl Splitter.draw(canvas: Canvas) {
    theme = canvas.theme;
    canvas.fill(
        self.area, theme.accent if self.held else (theme.dim if self.hovered else theme.window)
    );
}

impl Splitter.on(event: UiEvent, stage: Stage) -> bool {
    moved = self.target;
    if event.kind == "drag" and moved is not None {
        step = event.dx if self.along else event.dy;
        if self.after {
            step = -step;
        }
        moved.size = max(self.low, min(self.high, moved.size + step));
        return True;
    }
    return event.kind in ["press", "release", "click", "double"];
}

impl Splitter.solid -> bool {
    return True;
}

impl Sash.wanted(canvas: Canvas, across: bool) -> int {
    return self.wide if across == self.along else 0;
}

impl Sash.draw(canvas: Canvas) {
    theme = canvas.theme;
    if self.held or self.hovered {
        canvas.fill(self.area, theme.accent if self.held else theme.dim);
    }
}

impl Sash.on(event: UiEvent, stage: Stage) -> bool {
    holder = self.parent();
    if event.kind == "drag" and self.command and holder is not None {
        length = holder.area.w if self.along else holder.area.h;
        gone = (event.x - holder.area.x) if self.along else (event.y - holder.area.y);
        if length > 0 {
            stage.emit(
                self.command + " " + str(max(0, min(100, (gone * 100 + length // 2) // length)))
            );
        }
        return True;
    }
    return event.kind in ["press", "release", "click", "double"];
}

impl Sash.solid -> bool {
    return True;
}

impl TreeView.asks -> str {
    return self.pick;
}

impl TreeView.wanted(canvas: Canvas, across: bool) -> int {
    if self.fixed(across) > 0 {
        return self.size;
    }
    return 160 if across else self.row_height * 6;
}

impl TreeView.reach -> int {
    return max(0, len(self.rows) * self.row_height - self.area.h);
}

impl TreeView.reveal(index: int) {
    top = index * self.row_height;
    if top < self.offset {
        self.offset = top;
    } elif top + self.row_height > self.offset + self.area.h {
        self.offset = top + self.row_height - self.area.h;
    }
}

impl TreeView.row_at(y: int) -> int {
    index = (y - self.area.y + self.offset) // self.row_height;
    return index if 0 <= index and index < len(self.rows) else -1;
}

impl TreeView.thumb(canvas: Canvas) -> Rect {
    bar = canvas.theme.bar;
    total = max(1, len(self.rows) * self.row_height);
    length = max(20, (self.area.h * self.area.h) // total);
    travel = self.area.h - length;
    top = self.area.y + (travel * self.offset) // max(1, self.reach());
    return Rect(x=self.area.right() - bar, y=top, w=bar, h=length);
}

impl TreeView.draw(canvas: Canvas) {
    theme = canvas.theme;
    canvas.fill(self.area, theme.panel);
    self.offset = max(0, min(self.offset, self.reach()));
    first = self.offset // self.row_height;
    last = min(len(self.rows), (self.offset + self.area.h) // self.row_height + 1);
    bar = theme.bar if self.reach() > 0 else 0;
    for i in range(first, last) {
        row = self.rows[i];
        line = Rect(
            x=self.area.x,
            y=self.area.y + i * self.row_height - self.offset,
            w=self.area.w - bar,
            h=self.row_height,
        );
        if row.picked {
            canvas.fill(line, theme.select);
        } elif i == self.hover_row and self.hovered {
            canvas.fill(line, theme.hover);
        }
        x = line.x + 6 + row.depth * 14;
        if row.branch {
            draw_glyph(canvas, "open" if row.opened else "right", x, line.y + 6, 8, theme.dim);
        }
        x += 14;
        note_width = canvas.text_width(row.note, theme.small) + 14 if row.note else 0;
        canvas.label(
            row.text,
            Rect(x=x, y=line.y, w=line.right() - x - note_width, h=line.h),
            theme_ink(canvas, row.tone),
        );
        if row.note {
            canvas.label(
                row.note,
                Rect(x=line.right() - note_width, y=line.y, w=note_width, h=line.h),
                theme.faint,
                1,
                6,
                theme.small,
            );
        }
    }
    if self.reach() > 0 {
        canvas.fill(
            Rect(x=self.area.right() - bar, y=self.area.y, w=bar, h=self.area.h), theme.header
        );
        canvas.fill(self.thumb(canvas).inset(2), theme.dim if self.grabbing else theme.border);
    }
}

impl TreeView.on(event: UiEvent, stage: Stage) -> bool {
    kind = event.kind;
    bar = stage.canvas.theme.bar if self.reach() > 0 else 0;
    if kind == "wheel" {
        self.offset = max(
            0, min(self.reach(), self.offset - int(event.wheel * 3.0 * float(self.row_height)))
        );
        return True;
    }
    if kind == "press" or kind == "double" {
        self.grabbing = bar > 0 and event.x >= self.area.right() - bar;
        if self.grabbing or event.button != 0 {
            return True;
        }
        index = self.row_at(event.y);
        if index < 0 {
            if self.pick {
                stage.emit(self.pick);
            }
            return True;
        }
        row = self.rows[index];
        arrow = self.area.x + 6 + row.depth * 14;
        self.pending = "";
        if row.branch and event.x >= arrow - 4 and event.x < arrow + 12 {
            stage.emit(self.toggle + " " + quote_command_word(row.key));
        } elif row.branch and self.carry_branches and self.drag and self.pick and kind == "press" {
            self.pending = self.pick + " " + quote_command_word(row.key);
        } elif kind == "double" and self.open_command {
            stage.emit(self.open_command + " " + quote_command_word(row.key));
        } elif self.pick {
            stage.emit(
                self.pick
                    + " "
                    + quote_command_word(row.key)
                    + (" add" if event.ctrl or event.shift else ""),
            );
        }
        if self.drag and (self.carry_branches or not row.branch or row.carried) and not row.fixed {
            stage.offer(self.drag + " " + row.key, row.text);
        }
        return True;
    }
    if kind == "drag" {
        if self.grabbing {
            travel = max(1, self.area.h - self.thumb(stage.canvas).h);
            self.offset = max(
                0, min(self.reach(), self.offset + (event.dy * self.reach()) // travel)
            );
        }
        return True;
    }
    if kind == "release" {
        self.grabbing = False;
        return True;
    }
    if kind == "click" and self.pending {
        if not stage.carrying {
            stage.emit(self.pending);
        }
        self.pending = "";
        return True;
    }
    if kind == "drop" {
        if self.drop {
            index = self.row_at(event.y);
            stage.emit(
                self.drop
                    + " "
                    + quote_command_word(self.rows[index].key if index >= 0 else "")
                    + " "
                    + quote_command_word(event.text),
            );
        }
        return True;
    }
    return kind == "click";
}

impl TreeView.track(stage: Stage) {
    self.hover_row = self.row_at(stage.input.y) if self.hovered else -1;
}

impl TreeView.solid -> bool {
    return True;
}

impl Gallery.asks -> str {
    return self.pick;
}

impl Gallery.wanted(canvas: Canvas, across: bool) -> int {
    if self.fixed(across) > 0 {
        return self.size;
    }
    return 160 if across else self.pitch() * 2;
}

impl Gallery.pitch -> int {
    return self.tile + 16 + self.gap;
}

impl Gallery.columns -> int {
    return max(1, (self.area.w - 10 - self.gap) // (self.tile + self.gap));
}

impl Gallery.reach -> int {
    rows = (len(self.tiles) + self.columns() - 1) // self.columns();
    return max(0, rows * self.pitch() + self.gap - self.area.h);
}

impl Gallery.tile_area(index: int) -> Rect {
    across = self.columns();
    return Rect(
        x=self.area.x + self.gap + (index % across) * (self.tile + self.gap),
        y=self.area.y + self.gap + (index // across) * self.pitch() - self.offset,
        w=self.tile,
        h=self.tile,
    );
}

impl Gallery.tile_at(x: int, y: int) -> int {
    across = self.columns();
    column = (x - self.area.x - self.gap) // (self.tile + self.gap);
    row = (y - self.area.y - self.gap + self.offset) // self.pitch();
    if column < 0 or column >= across or row < 0 {
        return -1;
    }
    index = row * across + column;
    if index >= len(self.tiles) {
        return -1;
    }
    spot = self.tile_area(index);
    if x >= spot.x + spot.w {
        return -1;
    }
    return index;
}

impl Gallery.reveal(index: int) {
    top = self.gap + (index // self.columns()) * self.pitch();
    if top < self.offset {
        self.offset = top - self.gap;
    } elif top + self.pitch() > self.offset + self.area.h {
        self.offset = top + self.pitch() - self.area.h;
    }
}

impl Gallery.thumb(canvas: Canvas) -> Rect {
    bar = canvas.theme.bar;
    total = max(1, self.reach() + self.area.h);
    length = max(20, (self.area.h * self.area.h) // total);
    travel = self.area.h - length;
    top = self.area.y + (travel * self.offset) // max(1, self.reach());
    return Rect(x=self.area.right() - bar, y=top, w=bar, h=length);
}

impl Gallery.draw(canvas: Canvas) {
    theme = canvas.theme;
    canvas.fill(self.area, theme.panel);
    self.offset = max(0, min(self.offset, self.reach()));
    for index in range(len(self.tiles)) {
        spot = self.tile_area(index);
        if spot.y + self.pitch() < self.area.y or spot.y > self.area.y + self.area.h {
            continue;
        }
        shown = self.tiles[index];
        if not canvas.picture(shown.key, spot) {
            canvas.fill(spot, theme.field);
        }
        if shown.picked {
            canvas.outline(
                Rect(x=spot.x - 2, y=spot.y - 2, w=spot.w + 4, h=spot.h + 4), theme.accent
            );
            canvas.outline(
                Rect(x=spot.x - 1, y=spot.y - 1, w=spot.w + 2, h=spot.h + 2), theme.accent
            );
        } elif index == self.hover_tile and self.hovered {
            canvas.outline(
                Rect(x=spot.x - 1, y=spot.y - 1, w=spot.w + 2, h=spot.h + 2), theme.text
            );
        }
        canvas.label(
            shown.text,
            Rect(x=spot.x, y=spot.y + spot.h + 1, w=spot.w, h=14),
            theme.text if shown.picked else theme.dim,
            0,
            0,
            theme.small,
        );
    }
    if self.reach() > 0 {
        bar = theme.bar;
        canvas.fill(
            Rect(x=self.area.right() - bar, y=self.area.y, w=bar, h=self.area.h), theme.header
        );
        canvas.fill(self.thumb(canvas).inset(2), theme.dim if self.grabbing else theme.border);
    }
}

impl Gallery.on(event: UiEvent, stage: Stage) -> bool {
    kind = event.kind;
    bar = stage.canvas.theme.bar if self.reach() > 0 else 0;
    if kind == "wheel" {
        self.offset = max(
            0, min(self.reach(), self.offset - int(event.wheel * float(self.pitch())))
        );
        return True;
    }
    if kind == "press" or kind == "double" {
        self.grabbing = bar > 0 and event.x >= self.area.right() - bar;
        if self.grabbing or event.button != 0 {
            return True;
        }
        index = self.tile_at(event.x, event.y);
        if index >= 0 and self.pick {
            stage.emit(self.pick + " " + quote_command_word(self.tiles[index].key));
        }
        if index >= 0 and self.drag {
            stage.offer(self.drag + " " + self.tiles[index].key, self.tiles[index].key);
        }
        return True;
    }
    if kind == "drag" {
        if self.grabbing {
            travel = max(1, self.area.h - self.thumb(stage.canvas).h);
            self.offset = max(
                0, min(self.reach(), self.offset + (event.dy * self.reach()) // travel)
            );
        }
        return True;
    }
    if kind == "release" {
        self.grabbing = False;
        return True;
    }
    return kind == "click";
}

impl Gallery.track(stage: Stage) {
    self.hover_tile = self.tile_at(stage.input.x, stage.input.y) if self.hovered else -1;
}

impl Gallery.solid -> bool {
    return True;
}

impl Tabs.strip -> int {
    return 24;
}

impl Tabs.place(canvas: Canvas) {
    pages = self.kids();
    self.current = max(0, min(self.current, len(pages) - 1));
    body = Rect(
        x=self.area.x,
        y=self.area.y + self.strip(),
        w=self.area.w,
        h=max(0, self.area.h - self.strip()),
    );
    for i in range(len(pages)) {
        pages[i].shown = i == self.current;
        pages[i].area = body;
    }
}

impl Tabs.title_area(canvas: Canvas, index: int) -> Rect {
    x = self.area.x;
    for i in range(len(self.titles)) {
        width = canvas.text_width(self.titles[i]) + 20;
        if i == index {
            return Rect(x=x, y=self.area.y, w=width, h=self.strip());
        }
        x += width;
    }
    return Rect();
}

impl Tabs.draw(canvas: Canvas) {
    theme = canvas.theme;
    canvas.fill(Rect(x=self.area.x, y=self.area.y, w=self.area.w, h=self.strip()), theme.header);
    for i in range(len(self.titles)) {
        tab = self.title_area(canvas, i);
        if i == self.current {
            canvas.fill(tab, theme.panel);
            canvas.fill(Rect(x=tab.x, y=tab.y, w=tab.w, h=2), theme.accent);
        }
        canvas.label(self.titles[i], tab, theme.text if i == self.current else theme.dim, 0);
    }
}

impl Tabs.on(event: UiEvent, stage: Stage) -> bool {
    if event.kind == "press" and event.y < self.area.y + self.strip() {
        for i in range(len(self.titles)) {
            if self.title_area(stage.canvas, i).holds(event.x, event.y) {
                self.current = i;
                if self.command {
                    stage.emit(self.command + " " + str(i));
                }
            }
        }
        return True;
    }
    return False;
}

impl Tabs.solid -> bool {
    return True;
}

impl MenuPopup.line_height(item: MenuItem) -> int {
    return 7 if item.rule else 22;
}

impl MenuPopup.line_width(canvas: Canvas, item: MenuItem) -> int {
    wide = canvas.text_width(item.text) + 44;
    if item.keys {
        wide += canvas.text_width(item.keys, canvas.theme.small) + 24;
    }
    return wide;
}

impl MenuPopup.open_at(stage: Stage, x: int, y: int) {
    canvas = stage.canvas;
    height = 8;
    for item in self.items {
        height += self.line_height(item);
    }
    self.starts = [0];
    tallest = height;
    if height > stage.height and stage.height > 0 {
        room = max(120, stage.height - y - 8);
        used = 8;
        tallest = 8;
        for (index, item) in enumerate(self.items) {
            tall = self.line_height(item);
            if used + tall > room and index > self.starts[-1] {
                self.starts.append(index);
                used = 8;
            }
            used += tall;
            tallest = max(tallest, used);
        }
    }
    self.widths = [];
    for (place, first) in enumerate(self.starts) {
        last = self.starts[place + 1] if place + 1 < len(self.starts) else len(self.items);
        width = 140;
        for item in self.items[first:last] {
            width = max(width, self.line_width(canvas, item));
        }
        self.widths.append(width);
    }
    across = sum(self.widths);
    self.transient = True;
    self.area = Rect(
        x=max(0, min(x, stage.width - across)),
        y=max(0, min(y, stage.height - tallest)),
        w=across,
        h=tallest,
    );
    stage.open(self);
}

impl MenuPopup.column(place: int) -> list[int] {
    first = self.starts[place];
    last = self.starts[place + 1] if place + 1 < len(self.starts) else len(self.items);
    left = self.area.x;
    for width in self.widths[:place] {
        left += width;
    }
    return [first, last, left];
}

impl MenuPopup.item_at(x: int, y: int) -> int {
    for place in range(min(len(self.starts), len(self.widths))) {
        span = self.column(place);
        if x < span[2] or x >= span[2] + self.widths[place] {
            continue;
        }
        top = self.area.y + 4;
        for i in range(span[0], span[1]) {
            tall = self.line_height(self.items[i]);
            if y >= top and y < top + tall {
                return i;
            }
            top += tall;
        }
    }
    return -1;
}

impl MenuPopup.draw(canvas: Canvas) {
    theme = canvas.theme;
    canvas.fill(self.area, theme.raised);
    canvas.outline(self.area, theme.border);
    for place in range(min(len(self.starts), len(self.widths))) {
        span = self.column(place);
        top = self.area.y + 4;
        if place > 0 {
            canvas.line(span[2], self.area.y + 4, span[2], self.area.bottom() - 4, theme.border);
        }
        for i in range(span[0], span[1]) {
            item = self.items[i];
            tall = self.line_height(item);
            line = Rect(x=span[2] + 1, y=top, w=self.widths[place] - 2, h=tall);
            if item.rule {
                canvas.line(line.x + 6, top + 3, line.right() - 6, top + 3, theme.border);
            } else {
                lit = i == self.hover_item and item.enabled;
                if lit {
                    canvas.fill(line, theme.accent);
                }
                front = theme.on_accent if lit else (theme.text if item.enabled else theme.faint);
                if item.ticked {
                    draw_glyph(canvas, "check", line.x + 6, top + 6, 10, front);
                }
                canvas.label(item.text, Rect(x=line.x + 24, y=top, w=line.w - 30, h=tall), front);
                if item.keys {
                    canvas.label(
                        item.keys, line, theme.on_accent if lit else theme.faint, 1, 10, theme.small
                    );
                }
            }
            top += tall;
        }
    }
}

impl MenuPopup.on(event: UiEvent, stage: Stage) -> bool {
    if event.kind == "click" or event.kind == "release" {
        index = self.item_at(event.x, event.y);
        if index >= 0 and self.area.holds(event.x, event.y) {
            item = self.items[index];
            if item.enabled and not item.rule {
                stage.close(self);
                stage.emit(item.command);
            }
        }
        return True;
    }
    return True;
}

impl MenuPopup.track(stage: Stage) {
    inside = self.area.holds(stage.input.x, stage.input.y);
    self.hover_item = self.item_at(stage.input.x, stage.input.y) if inside else -1;
}

impl MenuPopup.solid -> bool {
    return True;
}

impl MenuBar.wanted(canvas: Canvas, across: bool) -> int {
    if across {
        total = 8;
        for title in self.titles {
            total += canvas.text_width(title) + 20;
        }
        return total;
    }
    return 24;
}

impl MenuBar.title_area(canvas: Canvas, index: int) -> Rect {
    x = self.area.x + 4;
    for i in range(len(self.titles)) {
        width = canvas.text_width(self.titles[i]) + 20;
        if i == index {
            return Rect(x=x, y=self.area.y, w=width, h=self.area.h);
        }
        x += width;
    }
    return Rect();
}

impl MenuBar.title_at(canvas: Canvas, x: int, y: int) -> int {
    for i in range(len(self.titles)) {
        if self.title_area(canvas, i).holds(x, y) {
            return i;
        }
    }
    return -1;
}

impl MenuBar.draw(canvas: Canvas) {
    theme = canvas.theme;
    canvas.fill(self.area, theme.header);
    for i in range(len(self.titles)) {
        title = self.title_area(canvas, i);
        if i == self.showing {
            canvas.fill(title, theme.raised);
        }
        canvas.label(self.titles[i], title, theme.text if i == self.showing else theme.dim, 0);
    }
}

impl MenuBar.show(stage: Stage, index: int) {
    self.hide(stage);
    if index < 0 or index >= len(self.menus) {
        return;
    }
    popup = MenuPopup(items=self.menus[index]);
    title = self.title_area(stage.canvas, index);
    popup.open_at(stage, title.x, title.bottom());
    self.popup = popup;
    self.showing = index;
}

impl MenuBar.hide(stage: Stage) {
    popup = self.popup;
    if popup is not None {
        stage.close(popup);
    }
    self.popup = None;
    self.showing = -1;
}

impl MenuBar.track(stage: Stage) {
    popup = self.popup;
    if popup is None {
        return;
    }
    if popup not in stage.layers() {
        self.popup = None;
        self.showing = -1;
        return;
    }
    popup.track(stage);
    over = self.title_at(stage.canvas, stage.input.x, stage.input.y);
    if over >= 0 and over != self.showing {
        self.show(stage, over);
    }
}

impl MenuBar.on(event: UiEvent, stage: Stage) -> bool {
    if event.kind == "press" {
        over = self.title_at(stage.canvas, event.x, event.y);
        if over >= 0 and over != self.showing {
            self.show(stage, over);
        } else {
            self.hide(stage);
        }
        return True;
    }
    return event.kind in ["release", "click", "drag", "double"];
}

impl MenuBar.solid -> bool {
    return True;
}

impl ViewArea.on(event: UiEvent, stage: Stage) -> bool {
    if event.kind == "key" or event.kind == "text" {
        return False;
    }
    self.events.append(event);
    return True;
}

impl ViewArea.take -> list[UiEvent] {
    taken = self.events;
    self.events = [];
    return taken;
}

impl ViewArea.draw(canvas: Canvas) {
    if self.focused and not self.plain {
        canvas.outline(self.area, canvas.theme.accent.faded(140));
    }
}

impl ViewArea.solid -> bool {
    return True;
}

impl ViewArea.focusable -> bool {
    return True;
}

impl ViewArea.tabbed -> bool {
    return False;
}

impl ViewArea.flies -> bool {
    return False;
}

impl GraphView.flies -> bool {
    return False;
}

impl GraphView.node_area(index: int) -> Rect {
    shown = self.nodes[index];
    return Rect(
        x=self.area.x + 24 + shown.column * self.pitch_x + self.slide_x,
        y=self.area.y + 30 + shown.row * self.pitch_y + self.slide_y,
        w=self.box_w,
        h=self.box_h,
    );
}

impl GraphView.node_at(x: int, y: int) -> int {
    for index in range(len(self.nodes)) {
        if self.node_area(index).holds(x, y) {
            return index;
        }
    }
    return -1;
}

impl GraphView.index_of(key: str) -> int {
    for index in range(len(self.nodes)) {
        if self.nodes[index].key == key {
            return index;
        }
    }
    return -1;
}

impl GraphView.reveal(index: int) {
    if index < 0 or index >= len(self.nodes) {
        return;
    }
    spot = self.node_area(index);
    if spot.x < self.area.x + 8 {
        self.slide_x += self.area.x + 24 - spot.x;
    } elif spot.x + spot.w > self.area.x + self.area.w - 8 {
        self.slide_x -= spot.x + spot.w - (self.area.x + self.area.w - 24);
    }
    if spot.y < self.area.y + 8 {
        self.slide_y += self.area.y + 30 - spot.y;
    } elif spot.y + spot.h > self.area.y + self.area.h - 8 {
        self.slide_y -= spot.y + spot.h - (self.area.y + self.area.h - 24);
    }
}

impl GraphView.draw(canvas: Canvas) {
    theme = canvas.theme;
    canvas.fill(self.area, theme.field);
    if len(self.nodes) == 0 and self.empty {
        canvas.label(self.empty, self.area, theme.faint, 0);
    }
    for arrow in self.links {
        source = self.index_of(arrow.source);
        dest = self.index_of(arrow.dest);
        if source < 0 or dest < 0 {
            continue;
        }
        start = self.node_area(source);
        finish = self.node_area(dest);
        color = theme_ink(canvas, arrow.tone);
        tip_x = finish.x - 1;
        tip_y = finish.y + finish.h // 2;
        canvas.line(start.x + start.w, start.y + start.h // 2, tip_x - 7, tip_y, color);
        canvas.triangle(tip_x - 8, tip_y - 4, tip_x - 8, tip_y + 5, tip_x, tip_y, color);
    }
    for index in range(len(self.nodes)) {
        shown = self.nodes[index];
        spot = self.node_area(index);
        back = theme.raised;
        if shown.picked {
            back = theme.select;
        } elif index == self.hover_node and self.hovered {
            back = theme.hover;
        }
        canvas.fill(spot, back);
        canvas.outline(
            spot, theme.accent if shown.picked or index == self.pulling else theme.border
        );
        canvas.label(
            shown.text,
            Rect(x=spot.x, y=spot.y + 2, w=spot.w, h=spot.h // 2),
            theme_ink(canvas, shown.tone),
            -1,
            8,
        );
        if shown.note {
            canvas.label(
                shown.note,
                Rect(x=spot.x, y=spot.y + spot.h // 2 - 1, w=spot.w, h=spot.h // 2),
                theme.dim,
                -1,
                8,
                theme.small,
            );
        }
    }
    if self.pulling >= 0 and self.pulling < len(self.nodes) and self.travelled > 4 {
        start = self.node_area(self.pulling);
        canvas.line(
            start.x + start.w, start.y + start.h // 2, self.pull_x, self.pull_y, theme.accent
        );
    }
}

impl GraphView.on(event: UiEvent, stage: Stage) -> bool {
    kind = event.kind;
    if kind == "wheel" {
        if event.shift {
            self.slide_x += int(event.wheel * float(self.pitch_x) * 0.5);
        } else {
            self.slide_y += int(event.wheel * float(self.pitch_y));
        }
        return True;
    }
    if kind == "press" or kind == "double" {
        index = self.node_at(event.x, event.y);
        self.travelled = 0;
        self.pull_x = event.x;
        self.pull_y = event.y;
        if kind == "double" and index >= 0 and self.open_command {
            stage.emit(self.open_command + " " + quote_command_word(self.nodes[index].key));
            return True;
        }
        if event.button == 0 and index >= 0 {
            self.pulling = index;
        } else {
            self.sliding = True;
        }
        return True;
    }
    if kind == "drag" {
        self.travelled += abs(event.dx) + abs(event.dy);
        self.pull_x = event.x;
        self.pull_y = event.y;
        if self.sliding {
            self.slide_x += event.dx;
            self.slide_y += event.dy;
        }
        return True;
    }
    if kind == "release" {
        over = self.node_at(event.x, event.y);
        if self.pulling >= 0 and self.pulling < len(self.nodes) {
            if over >= 0 and over != self.pulling {
                if self.link {
                    stage.emit(
                        self.link
                            + " "
                            + quote_command_word(self.nodes[self.pulling].key)
                            + " "
                            + quote_command_word(self.nodes[over].key),
                    );
                }
            } elif over == self.pulling and self.pick {
                stage.emit(
                    self.pick
                        + " "
                        + quote_command_word(self.nodes[over].key)
                        + (" add" if event.ctrl or event.shift else ""),
                );
            }
        } elif self.sliding and self.travelled < 4 and event.button == 0 and self.pick {
            stage.emit(self.pick);
        }
        self.pulling = -1;
        self.sliding = False;
        return True;
    }
    return kind == "click";
}

impl GraphView.track(stage: Stage) {
    self.hover_node = self.node_at(stage.input.x, stage.input.y) if self.hovered else -1;
}

impl GraphView.solid -> bool {
    return True;
}

impl Dropdown.wanted(canvas: Canvas, across: bool) -> int {
    if self.fixed(across) > 0 {
        return self.size;
    }
    if across {
        return canvas.text_width(self.text) + 2 * canvas.theme.pad + 18;
    }
    return canvas.theme.row + 2;
}

impl Dropdown.draw(canvas: Canvas) {
    theme = canvas.theme;
    canvas.fill(self.area, theme.hover if self.hovered else theme.field);
    canvas.outline(self.area, theme.border);
    canvas.label(
        self.text,
        Rect(x=self.area.x, y=self.area.y, w=self.area.w - 16, h=self.area.h),
        theme.text if self.enabled else theme.faint,
        -1,
        theme.pad,
    );
    draw_glyph(
        canvas, "down", self.area.right() - 14, self.area.y + (self.area.h - 8) // 2, 8, theme.dim
    );
}

impl Dropdown.on(event: UiEvent, stage: Stage) -> bool {
    if event.kind == "click" and event.button == 0 and self.enabled {
        items: list[MenuItem] = [];
        for index in range(len(self.labels)) {
            items.append(
                MenuItem(
                    text=self.labels[index],
                    command=self.commands[index] if index < len(self.commands) else "",
                    ticked=self.labels[index] == self.text,
                ),
            );
        }
        if len(items) > 0 {
            popup = MenuPopup(items=items);
            popup.open_at(stage, self.area.x, self.area.bottom());
        }
        return True;
    }
    return event.kind in ["press", "release", "double", "drag"];
}

impl Dropdown.solid -> bool {
    return True;
}

impl Swatch.wanted(canvas: Canvas, across: bool) -> int {
    if self.fixed(across) > 0 {
        return self.size;
    }
    return canvas.theme.row + 2;
}

impl Swatch.draw(canvas: Canvas) {
    canvas.fill(
        self.area,
        Ink(
            r=int(max(0.0, min(1.0, self.red)) * 255.0),
            g=int(max(0.0, min(1.0, self.green)) * 255.0),
            b=int(max(0.0, min(1.0, self.blue)) * 255.0),
            a=255,
        ),
    );
    canvas.outline(self.area, canvas.theme.border);
}

impl Picture.wanted(canvas: Canvas, across: bool) -> int {
    if self.fixed(across) > 0 {
        return self.size;
    }
    return 128;
}

impl Picture.draw(canvas: Canvas) {
    theme = canvas.theme;
    canvas.fill(self.area, theme.field);
    size = canvas.picture_size(self.key);
    if size[0] <= 0 or size[1] <= 0 or self.area.w <= 8 or self.area.h <= 8 {
        return;
    }
    room_w = self.area.w - 8;
    room_h = self.area.h - 8;
    wide = size[0];
    tall = size[1];
    if wide * room_h > tall * room_w {
        tall = max(1, tall * room_w // wide);
        wide = room_w;
    } else {
        wide = max(1, wide * room_h // tall);
        tall = room_h;
    }
    canvas.picture(
        self.key,
        Rect(
            x=self.area.x + (self.area.w - wide) // 2,
            y=self.area.y + (self.area.h - tall) // 2,
            w=wide,
            h=tall,
        ),
    );
}

impl palette_score(typed: str, found: PaletteEntry) -> int {
    wanted = typed.lower().strip();
    if not wanted {
        return 1;
    }
    name = found.command.lower();
    if name.startswith(wanted) {
        return 4;
    }
    if wanted in name {
        return 3;
    }
    if wanted in found.about.lower() {
        return 2;
    }
    at = 0;
    for letter in name {
        if at < len(wanted) and letter == wanted[at] {
            at += 1;
        }
    }
    return 1 if at == len(wanted) else 0;
}

impl Palette.matches -> list[PaletteEntry] {
    found: list[PaletteEntry] = [];
    for score in [4, 3, 2, 1] {
        for known in self.entries {
            if palette_score(self.typed.split(" ")[0], known) == score {
                found.append(known);
            }
        }
    }
    return found;
}

impl Palette.open_in(stage: Stage) {
    wide = min(620, max(240, stage.width - 80));
    tall = 34 + self.rows * 22 + 8;
    self.transient = True;
    self.typed = "";
    self.lit = 0;
    self.area = Rect(x=(stage.width - wide) // 2, y=max(20, stage.height // 6), w=wide, h=tall);
    stage.open(self);
    stage.focus_on(self);
}

impl Palette.draw(canvas: Canvas) {
    theme = canvas.theme;
    canvas.fill(self.area, theme.raised);
    canvas.outline(self.area, theme.accent);
    line = Rect(x=self.area.x + 6, y=self.area.y + 6, w=self.area.w - 12, h=24);
    canvas.fill(line, theme.field);
    canvas.outline(line, theme.border);
    if self.typed {
        canvas.label(self.typed, line, theme.text, -1, 6);
    } else {
        canvas.label(self.prompt, line, theme.faint, -1, 6);
    }
    found = self.matches();
    self.lit = max(0, min(self.lit, len(found) - 1));
    first = max(0, self.lit - self.rows + 1);
    for shown in range(first, min(len(found), first + self.rows)) {
        row = Rect(
            x=self.area.x + 4, y=self.area.y + 36 + (shown - first) * 22, w=self.area.w - 8, h=22
        );
        if shown == self.lit {
            canvas.fill(row, theme.select);
        }
        said = found[shown].usage if self.choosing and found[shown].usage else found[shown].command;
        name_wide = canvas.text_width(said) + 16;
        canvas.label(said, row, theme.text, -1, 6);
        canvas.label(
            found[shown].about,
            Rect(x=row.x + name_wide, y=row.y, w=row.w - name_wide, h=row.h),
            theme.dim,
            -1,
            6,
            theme.small,
        );
    }
    if len(found) == 0 {
        canvas.label(
            "Nothing by that name"
                if self.choosing
                else "Nothing by that name: Enter runs what is typed",
            Rect(x=self.area.x + 4, y=self.area.y + 36, w=self.area.w - 8, h=22),
            theme.faint,
            -1,
            6,
        );
    }
}

impl Palette.on(event: UiEvent, stage: Stage) -> bool {
    if event.kind == "text" {
        self.typed += event.text;
        self.lit = 0;
        return True;
    }
    if event.kind == "blur" {
        stage.close(self);
        return True;
    }
    if event.kind != "key" {
        return True;
    }
    key = event.key;
    found = self.matches();
    if key == "ESCAPE" {
        stage.close(self);
        stage.focus_on(None);
    } elif key == "BACKSPACE" {
        self.typed = self.typed[:-1];
        self.lit = 0;
    } elif key == "DOWNARROW" {
        self.lit = min(self.lit + 1, max(0, len(found) - 1));
    } elif key == "UPARROW" {
        self.lit = max(0, self.lit - 1);
    } elif key == "TAB" {
        if len(found) > 0 {
            self.typed = found[max(0, min(self.lit, len(found) - 1))].command + " ";
        }
    } elif key == "ENTER" or key == "KP_ENTER" {
        words = self.typed.strip();
        if self.choosing {
            words = found[max(0, min(self.lit, len(found) - 1))].command if len(found) > 0 else "";
        } elif " " not in words and len(found) > 0 {
            words = found[max(0, min(self.lit, len(found) - 1))].command;
        }
        stage.close(self);
        stage.focus_on(None);
        if words {
            stage.emit(words);
        }
    }
    return True;
}

impl Palette.solid -> bool {
    return True;
}

impl Palette.focusable -> bool {
    return True;
}

impl number_words(value: float) -> str {
    nearest = float(round(value));
    return str(int(nearest)) if abs(value - nearest) < 0.0005 else str(round(value, 2));
}

impl Slider.asks -> str {
    return self.command;
}

impl Slider.wanted(canvas: Canvas, across: bool) -> int {
    if self.fixed(across) > 0 {
        return self.size;
    }
    return 120 if across else canvas.theme.row;
}

impl Slider.fraction -> float {
    if self.high <= self.low {
        return 0.0;
    }
    return max(0.0, min(1.0, (self.value - self.low) / (self.high - self.low)));
}

impl Slider.follow(x: int) {
    run = max(1, self.area.w - 12);
    share = max(0.0, min(1.0, float(x - self.area.x - 6) / float(run)));
    fresh = self.low + (self.high - self.low) * share;
    if self.step > 0.0 {
        fresh = self.low + float(round((fresh - self.low) / self.step)) * self.step;
    }
    self.value = max(self.low, min(self.high, fresh));
}

impl Slider.draw(canvas: Canvas) {
    theme = canvas.theme;
    middle = self.area.y + self.area.h // 2;
    bar = Rect(x=self.area.x + 6, y=middle - 2, w=max(1, self.area.w - 12), h=4);
    canvas.fill(bar, theme.field);
    canvas.fill(
        Rect(x=bar.x, y=bar.y, w=int(float(bar.w) * self.fraction()), h=bar.h), theme.accent
    );
    knob = Rect(x=bar.x + int(float(bar.w) * self.fraction()) - 5, y=middle - 7, w=10, h=14);
    canvas.fill(knob, theme.hover if self.hovered or self.held else theme.raised);
    canvas.outline(knob, theme.border);
    canvas.label(number_words(self.value), self.area, theme.dim, 1, 14, theme.small);
}

impl Slider.on(event: UiEvent, stage: Stage) -> bool {
    if event.kind == "press" and event.button == 0 {
        self.taken = self.value;
        self.follow(event.x);
        return True;
    }
    if event.kind == "drag" {
        self.follow(event.x);
        return True;
    }
    if event.kind == "release" and event.button == 0 {
        if self.command and self.value != self.taken {
            stage.emit(self.command + " " + number_words(self.value));
        }
        return True;
    }
    return event.kind in ["click", "double"];
}

impl Slider.solid -> bool {
    return True;
}

impl Spinner.asks -> str {
    return self.command;
}

impl Spinner.wanted(canvas: Canvas, across: bool) -> int {
    if self.fixed(across) > 0 {
        return self.size;
    }
    return 72 if across else canvas.theme.row;
}

impl Spinner.draw(canvas: Canvas) {
    theme = canvas.theme;
    canvas.fill(self.area, theme.hover if self.hovered or self.held else theme.field);
    canvas.outline(self.area, theme.border);
    if self.text {
        canvas.label(self.text, self.area, theme.dim, -1, 6, theme.small);
    }
    canvas.label(number_words(self.value), self.area, theme.text, 1, 6);
}

impl Spinner.on(event: UiEvent, stage: Stage) -> bool {
    if event.kind == "press" and event.button == 0 {
        self.from_x = event.x;
        self.taken = self.value;
        return True;
    }
    if event.kind == "drag" {
        notches = float((event.x - self.from_x) // 4);
        self.value = max(
            self.low,
            min(self.high, self.taken + notches * self.step * (10.0 if event.shift else 1.0)),
        );
        return True;
    }
    if event.kind == "release" and event.button == 0 {
        if self.command and self.value != self.taken {
            stage.emit(self.command + " " + number_words(self.value));
        }
        return True;
    }
    if event.kind == "wheel" {
        before = self.value;
        self.value = max(
            self.low, min(self.high, self.value + self.step * (1.0 if event.wheel > 0.0 else -1.0))
        );
        if self.command and self.value != before {
            stage.emit(self.command + " " + number_words(self.value));
        }
        return True;
    }
    return event.kind in ["click", "double"];
}

impl Spinner.solid -> bool {
    return True;
}

impl Radio.wanted(canvas: Canvas, across: bool) -> int {
    if self.fixed(across) > 0 {
        return self.size;
    }
    if across {
        wide = 0;
        for label in self.labels {
            wide += canvas.text_width(label) + 2 * canvas.theme.pad + 6;
        }
        return wide;
    }
    return canvas.theme.row;
}

impl Radio.part_at(x: int) -> int {
    count = len(self.labels);
    if count == 0 or x < self.area.x or x >= self.area.right() {
        return -1;
    }
    return min(count - 1, (x - self.area.x) * count // max(1, self.area.w));
}

impl Radio.draw(canvas: Canvas) {
    theme = canvas.theme;
    count = max(1, len(self.labels));
    for (index, label) in enumerate(self.labels) {
        cell = Rect(
            x=self.area.x + self.area.w * index // count,
            y=self.area.y,
            w=self.area.w * (index + 1) // count - self.area.w * index // count,
            h=self.area.h,
        );
        canvas.fill(cell.inset(1), theme.accent if index == self.chosen else theme.raised);
        canvas.label(label, cell, theme.header if index == self.chosen else theme.text, 0);
    }
    canvas.outline(self.area, theme.border);
}

impl Radio.on(event: UiEvent, stage: Stage) -> bool {
    if event.kind == "click" and event.button == 0 {
        picked = self.part_at(event.x);
        if picked >= 0 and picked != self.chosen {
            self.chosen = picked;
            if picked < len(self.commands) and self.commands[picked] {
                stage.emit(self.commands[picked]);
            }
        }
        return True;
    }
    return event.kind in ["press", "release", "double", "drag"];
}

impl Radio.solid -> bool {
    return True;
}

impl VectorField.asks -> str {
    return self.command;
}

impl VectorField.wanted(canvas: Canvas, across: bool) -> int {
    if self.fixed(across) > 0 {
        return self.size;
    }
    return 180 if across else canvas.theme.row;
}

impl VectorField.number(index: int) -> float {
    return self.x if index == 0 else (self.y if index == 1 else self.z);
}

impl VectorField.put(index: int, value: float) {
    if index == 0 {
        self.x = value;
    } elif index == 1 {
        self.y = value;
    } else {
        self.z = value;
    }
}

impl VectorField.draw(canvas: Canvas) {
    theme = canvas.theme;
    for index in range(3) {
        cell = Rect(
            x=self.area.x + self.area.w * index // 3,
            y=self.area.y,
            w=self.area.w * (index + 1) // 3 - self.area.w * index // 3,
            h=self.area.h,
        );
        canvas.fill(
            cell.inset(1), theme.hover if self.held and index == self.part else theme.field
        );
        canvas.label(["x", "y", "z"][index], cell, theme.faint, -1, 5, theme.small);
        canvas.label(number_words(self.number(index)), cell, theme.text, 1, 5);
    }
    canvas.outline(self.area, theme.border);
}

impl VectorField.on(event: UiEvent, stage: Stage) -> bool {
    if event.kind == "press" and event.button == 0 {
        self.part = max(0, min(2, (event.x - self.area.x) * 3 // max(1, self.area.w)));
        self.from_x = event.x;
        self.taken = self.number(self.part);
        return True;
    }
    if event.kind == "drag" and self.part >= 0 {
        notches = float((event.x - self.from_x) // 4);
        self.put(self.part, self.taken + notches * self.step * (10.0 if event.shift else 1.0));
        return True;
    }
    if event.kind == "release" and event.button == 0 {
        if self.part >= 0 and self.command and self.number(self.part) != self.taken {
            stage.emit(
                self.command
                    + " "
                    + quote_command_word(
                        number_words(self.x)
                            + " "
                            + number_words(self.y)
                            + " "
                            + number_words(self.z),
                    ),
            );
        }
        self.part = -1;
        return True;
    }
    return event.kind in ["click", "double"];
}

impl VectorField.solid -> bool {
    return True;
}

impl ColourBars.asks -> str {
    return self.command;
}

impl ColourBars.wanted(canvas: Canvas, across: bool) -> int {
    if self.fixed(across) > 0 {
        return self.size;
    }
    return 160 if across else 3 * 14 + 6;
}

impl ColourBars.share(index: int) -> float {
    return self.red if index == 0 else (self.green if index == 1 else self.blue);
}

impl ColourBars.bar(index: int) -> Rect {
    return Rect(
        x=self.area.x + 40, y=self.area.y + 3 + index * 14, w=max(1, self.area.w - 46), h=12
    );
}

impl ColourBars.follow(x: int) {
    where = self.bar(self.part);
    value = max(0.0, min(1.0, float(x - where.x) / float(where.w)));
    value = float(round(value * 100.0)) / 100.0;
    if self.part == 0 {
        self.red = value;
    } elif self.part == 1 {
        self.green = value;
    } elif self.part == 2 {
        self.blue = value;
    }
}

impl ColourBars.draw(canvas: Canvas) {
    theme = canvas.theme;
    canvas.fill(
        Rect(x=self.area.x + 2, y=self.area.y + 3, w=32, h=self.area.h - 6),
        Ink(r=int(self.red * 255.0), g=int(self.green * 255.0), b=int(self.blue * 255.0), a=255),
    );
    canvas.outline(
        Rect(x=self.area.x + 2, y=self.area.y + 3, w=32, h=self.area.h - 6), theme.border
    );
    tones = [
        Ink(r=229, g=72, b=77, a=255),
        Ink(r=76, g=195, b=138, a=255),
        Ink(r=91, g=141, b=239, a=255),
    ];
    for index in range(3) {
        where = self.bar(index);
        canvas.fill(where, theme.field);
        canvas.fill(
            Rect(x=where.x, y=where.y, w=int(float(where.w) * self.share(index)), h=where.h),
            tones[index],
        );
    }
}

impl ColourBars.on(event: UiEvent, stage: Stage) -> bool {
    if event.kind == "press" and event.button == 0 {
        self.part = max(0, min(2, (event.y - self.area.y - 3) // 14));
        self.taken = self.share(self.part);
        self.follow(event.x);
        return True;
    }
    if event.kind == "drag" and self.part >= 0 {
        self.follow(event.x);
        return True;
    }
    if event.kind == "release" and event.button == 0 {
        if self.part >= 0 and self.command and self.share(self.part) != self.taken {
            stage.emit(
                self.command
                    + " "
                    + quote_command_word(
                        number_words(self.red)
                            + " "
                            + number_words(self.green)
                            + " "
                            + number_words(self.blue),
                    ),
            );
        }
        self.part = -1;
        return True;
    }
    return event.kind in ["click", "double"];
}

impl ColourBars.solid -> bool {
    return True;
}

impl Floater.cross -> Rect {
    return Rect(x=self.area.right() - self.bar, y=self.area.y, w=self.bar, h=self.bar);
}

impl Floater.corner -> Rect {
    return Rect(
        x=self.area.right() - self.foot, y=self.area.bottom() - self.foot, w=self.foot, h=self.foot
    );
}

impl Floater.inside -> Rect {
    return Rect(
        x=self.area.x + 1,
        y=self.area.y + self.bar,
        w=max(0, self.area.w - 2),
        h=max(0, self.area.h - self.bar - self.foot),
    );
}

impl Floater.place(canvas: Canvas) {
    for kid in self.kids() {
        kid.area = self.inside();
    }
}

impl Floater.draw(canvas: Canvas) {
    theme = canvas.theme;
    top = Rect(x=self.area.x, y=self.area.y, w=self.area.w, h=self.bar);
    base = Rect(x=self.area.x, y=self.area.bottom() - self.foot, w=self.area.w, h=self.foot);
    for piece in rects_outside(self.clip, self.covered) {
        canvas.clip(piece);
        canvas.fill(top, theme.header);
        canvas.label(
            self.title,
            Rect(x=top.x + 6, y=top.y, w=max(0, top.w - self.bar - 8), h=top.h),
            theme.text,
            -1,
            0,
            theme.small,
        );
        draw_glyph(
            canvas, "cross", self.cross().x + 6, self.cross().y + 6, self.bar - 12, theme.dim
        );
        canvas.fill(base, theme.header);
        canvas.label(
            self.note,
            Rect(x=base.x + 6, y=base.y, w=max(0, base.w - self.foot - 8), h=base.h),
            theme.faint,
            -1,
            0,
            theme.small,
        );
    }
    canvas.clip(self.clip);
}

impl Floater.draw_over(canvas: Canvas) {
    theme = canvas.theme;
    grip = self.corner();
    for piece in rects_outside(self.clip, self.covered) {
        canvas.clip(piece);
        canvas.outline(self.area, theme.accent if self.taken else theme.border);
        for step in [3, 7, 11] {
            canvas.line(
                grip.right() - step,
                grip.bottom() - 2,
                grip.right() - 2,
                grip.bottom() - step,
                theme.dim,
            );
        }
    }
    canvas.clip(self.clip);
}

impl Floater.settle(stage: Stage) {
    room = self.bounds
        if self.bounds.w > 0 and self.bounds.h > 0
        else Rect(x=0, y=0, w=stage.width, h=stage.height);
    if room.w <= 0 or room.h <= 0 {
        return;
    }
    wide = max(self.least_wide, min(self.area.w, room.w));
    tall = max(self.least_tall, min(self.area.h, room.h));
    self.area = Rect(
        x=max(room.x, min(self.area.x, room.right() - wide)),
        y=max(room.y, min(self.area.y, room.bottom() - tall)),
        w=wide,
        h=tall,
    );
}

impl Floater.on(event: UiEvent, stage: Stage) -> bool {
    if event.kind == "press" and event.button == 0 {
        self.taken = "";
        if self.corner().holds(event.x, event.y) {
            self.taken = "size";
        } elif event.y < self.area.y + self.bar and not self.cross().holds(event.x, event.y) {
            self.taken = "move";
        }
        return True;
    }
    if event.kind == "drag" {
        if self.taken == "move" {
            self.area = Rect(
                x=self.area.x + event.dx, y=self.area.y + event.dy, w=self.area.w, h=self.area.h
            );
            self.settle(stage);
        } elif self.taken == "size" {
            self.area = Rect(
                x=self.area.x,
                y=self.area.y,
                w=max(self.least_wide, self.area.w + event.dx),
                h=max(self.least_tall, self.area.h + event.dy),
            );
            self.settle(stage);
        }
        return True;
    }
    if event.kind == "release" {
        self.taken = "";
        return True;
    }
    if event.kind == "click" and event.button == 0 {
        if self.cross().holds(event.x, event.y) {
            stage.emit(self.command);
        }
        return True;
    }
    return event.kind in ["press", "double", "wheel"];
}

impl Floater.solid -> bool {
    return True;
}
