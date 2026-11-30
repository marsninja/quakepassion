impl Ink.faded(alpha: int) -> Ink {
    return Ink(r=self.r, g=self.g, b=self.b, a=alpha);
}

impl ink(rgb: int, alpha: int = 255) -> Ink {
    return Ink(r=(rgb >> 16) & 255, g=(rgb >> 8) & 255, b=rgb & 255, a=alpha);
}

impl Rect.right -> int {
    return self.x + self.w;
}

impl Rect.bottom -> int {
    return self.y + self.h;
}

impl Rect.holds(px: int, py: int) -> bool {
    return px >= self.x and py >= self.y and px < self.x + self.w and py < self.y + self.h;
}

impl Rect.inset(margin: int) -> Rect {
    return Rect(
        x=self.x + margin,
        y=self.y + margin,
        w=max(0, self.w - 2 * margin),
        h=max(0, self.h - 2 * margin),
    );
}

impl Rect.within(other: Rect) -> Rect {
    x0 = max(self.x, other.x);
    y0 = max(self.y, other.y);
    x1 = min(self.x + self.w, other.x + other.w);
    y1 = min(self.y + self.h, other.y + other.h);
    return Rect(x=x0, y=y0, w=max(0, x1 - x0), h=max(0, y1 - y0));
}

impl Rect.same(other: Rect) -> bool {
    return self.x == other.x and self.y == other.y and self.w == other.w and self.h == other.h;
}

impl light_theme -> Theme {
    return Theme(
        window=ink(0xd9d5cd),
        panel=ink(0xebe7df),
        raised=ink(0xf6f3ec),
        header=ink(0xcfcac0),
        border=ink(0xb0a99c),
        field=ink(0xfbf9f4),
        text=ink(0x22201c),
        dim=ink(0x5c564c),
        faint=ink(0x8a8377),
        accent=ink(0xd05a00),
        on_accent=ink(0xfff6ec),
        hover=ink(0xe0dbd0),
        press=ink(0xcdc6b8),
        select=ink(0xf3c9a0),
        warn=ink(0xc0272d),
        good=ink(0x1f8a57),
    );
}

impl Canvas.label(
    words: str, area: Rect, color: Ink, align: int = -1, pad: int = 0, size: int = 0
) {
    height = size if size > 0 else self.theme.font;
    room = area.w - 2 * pad;
    shown = self.fitted(words, room, size);
    width = self.text_width(shown, size);
    x = area.x + pad;
    if align == 0 {
        x = area.x + (area.w - width) // 2;
    } elif align > 0 {
        x = area.x + area.w - pad - width;
    }
    self.text(shown, x, area.y + (area.h - height) // 2, color, size);
}

impl Canvas.fitted(words: str, width: int, size: int = 0) -> str {
    if self.text_width(words, size) <= width {
        return words;
    }
    low = 0;
    high = len(words);
    while low < high {
        middle = (low + high + 1) // 2;
        if self.text_width(words[:middle] + "..", size) <= width {
            low = middle;
        } else {
            high = middle - 1;
        }
    }
    return words[:low] + ".." if low > 0 else "";
}

impl TraceCanvas.copied -> str {
    return self.board;
}

impl TraceCanvas.keep_picture(key: str, width: int, height: int, rgba: bytes) {
    if key not in self.kept {
        self.kept.append(key);
    }
}

impl TraceCanvas.has_picture(key: str) -> bool {
    return key in self.kept;
}

impl TraceCanvas.keep_encoded(key: str, extension: str, data: bytes) -> bool {
    if len(data) == 0 {
        return False;
    }
    if key not in self.kept {
        self.kept.append(key);
    }
    return True;
}

impl TraceCanvas.decoded(extension: str, data: bytes) -> tuple[list[int], bytes] {
    return ([0, 0], b"");
}

impl TraceCanvas.picture_size(key: str) -> list[int] {
    return [64, 64] if key in self.kept else [0, 0];
}

impl TraceCanvas.picture(key: str, area: Rect, alpha: int = 255) -> bool {
    if key not in self.kept {
        return False;
    }
    self.strokes.append(Stroke(kind="picture", area=area, words=key));
    return True;
}

impl TraceCanvas.copy(words: str) {
    self.board = words;
}

impl TraceCanvas.line(x0: int, y0: int, x1: int, y1: int, color: Ink) {
    self.strokes.append(
        Stroke(kind="line", area=Rect(x=x0, y=y0, w=x1 - x0, h=y1 - y0), color=color)
    );
}

impl TraceCanvas.triangle(x0: int, y0: int, x1: int, y1: int, x2: int, y2: int, color: Ink) {
    self.strokes.append(
        Stroke(kind="triangle", area=Rect(x=x0, y=y0, w=x1 - x2, h=y1 - y2), color=color)
    );
}

impl TraceCanvas.text_width(words: str, size: int = 0) -> int {
    height = size if size > 0 else self.theme.font;
    return (len(words) * height * 11) // 20;
}

impl TraceCanvas.unclip {
    self.strokes.append(Stroke(kind="unclip"));
}

impl TraceCanvas.fill(area: Rect, color: Ink) {
    self.strokes.append(Stroke(kind="fill", area=area, color=color));
}

impl TraceCanvas.outline(area: Rect, color: Ink) {
    self.strokes.append(Stroke(kind="outline", area=area, color=color));
}

impl TraceCanvas.text(words: str, x: int, y: int, color: Ink, size: int = 0) {
    self.strokes.append(Stroke(kind="text", area=Rect(x=x, y=y, h=size), words=words, color=color));
}

impl TraceCanvas.clip(area: Rect) {
    self.strokes.append(Stroke(kind="clip", area=area));
}

impl TraceCanvas.words -> list[str] {
    return [stroke.words for stroke in self.strokes if stroke.kind == "text"];
}

impl rects_outside(area: Rect, holes: list[Rect]) -> list[Rect] {
    pieces = [area] if area.w > 0 and area.h > 0 else [];
    for hole in holes {
        left: list[Rect] = [];
        for piece in pieces {
            cut = piece.within(hole);
            if cut.w <= 0 or cut.h <= 0 {
                left.append(piece);
                continue;
            }
            for part in [
                Rect(x=piece.x, y=piece.y, w=piece.w, h=cut.y - piece.y),
                Rect(x=piece.x, y=cut.bottom(), w=piece.w, h=piece.bottom() - cut.bottom()),
                Rect(x=piece.x, y=cut.y, w=cut.x - piece.x, h=cut.h),
                Rect(x=cut.right(), y=cut.y, w=piece.right() - cut.right(), h=cut.h),
            ] {
                if part.w > 0 and part.h > 0 {
                    left.append(part);
                }
            }
        }
        pieces = left;
    }
    return pieces;
}

impl ScreenCanvas.open(path: str = "") {
    if self.loaded {
        return;
    }
    self.loaded = True;
    candidates = ([path] if path else []) + UI_FONT_PATHS;
    scale = max(1.0, float(GetWindowScaleDPI().x));
    for candidate in candidates {
        if os.path.isfile(candidate) {
            font = LoadFontEx(candidate, i32(int(18.0 * scale)), ptr[i32](), i32(0));
            if int(font.glyphCount) > 0 {
                SetTextureFilter(font.texture, i32(1));
                self.font = font;
                self.font_path = candidate;
                return;
            }
        }
    }
}

impl ScreenCanvas.close {
    font = self.font;
    if font is not None {
        UnloadFont(font);
        self.font = None;
    }
    self.loaded = False;
}

impl ScreenCanvas.fill(area: Rect, color: Ink) {
    if area.w > 0 and area.h > 0 {
        DrawRectangle(i32(area.x), i32(area.y), i32(area.w), i32(area.h), screen_color(color));
    }
}

impl ScreenCanvas.outline(area: Rect, color: Ink) {
    if area.w > 0 and area.h > 0 {
        DrawRectangleLines(i32(area.x), i32(area.y), i32(area.w), i32(area.h), screen_color(color));
    }
}

impl ScreenCanvas.line(x0: int, y0: int, x1: int, y1: int, color: Ink) {
    DrawLine(i32(x0), i32(y0), i32(x1), i32(y1), screen_color(color));
}

impl ScreenCanvas.triangle(x0: int, y0: int, x1: int, y1: int, x2: int, y2: int, color: Ink) {
    DrawTriangle(
        Vector2(x=f32(x0), y=f32(y0)),
        Vector2(x=f32(x1), y=f32(y1)),
        Vector2(x=f32(x2), y=f32(y2)),
        screen_color(color),
    );
}

impl ScreenCanvas.text(words: str, x: int, y: int, color: Ink, size: int = 0) {
    if not words {
        return;
    }
    height = size if size > 0 else self.theme.font;
    font = self.font;
    if font is None {
        font = GetFontDefault();
    }
    DrawTextEx(
        font, words, Vector2(x=f32(x), y=f32(y)), f32(height), f32(0.0), screen_color(color)
    );
}

impl ScreenCanvas.text_width(words: str, size: int = 0) -> int {
    if not words {
        return 0;
    }
    height = size if size > 0 else self.theme.font;
    font = self.font;
    if font is None {
        font = GetFontDefault();
    }
    return int(float(MeasureTextEx(font, words, f32(height), f32(0.0)).x) + 0.999);
}

impl ScreenCanvas.clip(area: Rect) {
    if self.clipped {
        if area.same(self.clip_area) {
            return;
        }
        EndScissorMode();
    }
    BeginScissorMode(i32(area.x), i32(area.y), i32(max(0, area.w)), i32(max(0, area.h)));
    self.clipped = True;
    self.clip_area = area;
}

impl ScreenCanvas.copied -> str {
    return GetClipboardText();
}

impl ScreenCanvas.keep_picture(key: str, width: int, height: int, rgba: bytes) {
    if width <= 0 or height <= 0 or len(rgba) < width * height * 4 {
        return;
    }
    old = self.pictures.get(key, 0);
    if old != 0 {
        rlUnloadTexture(u32(old));
    }
    self.pictures[key] = int(rlLoadTexture(rgba, i32(width), i32(height), i32(7), i32(1)));
    self.sizes[key] = [width, height];
}

impl ScreenCanvas.keep_encoded(key: str, extension: str, data: bytes) -> bool {
    if len(data) == 0 {
        return False;
    }
    image = LoadImageFromMemory(extension, data, i32(len(data)));
    if image.data.is_null() {
        return False;
    }
    gpu = LoadTextureFromImage(image);
    self.sizes[key] = [int(image.width), int(image.height)];
    UnloadImage(image);
    if gpu.id == u32(0) {
        return False;
    }
    old = self.pictures.get(key, 0);
    if old != 0 {
        rlUnloadTexture(u32(old));
    }
    self.pictures[key] = int(gpu.id);
    return True;
}

impl ScreenCanvas.decoded(extension: str, data: bytes) -> tuple[list[int], bytes] {
    if len(data) == 0 {
        return ([0, 0], b"");
    }
    image = LoadImageFromMemory(extension, data, i32(len(data)));
    if image.data.is_null() {
        return ([0, 0], b"");
    }
    wide = int(image.width);
    tall = int(image.height);
    colours = bytearray(wide * tall * 4);
    for y in range(tall) {
        for x in range(wide) {
            seen = GetImageColor(image, i32(x), i32(y));
            at = (y * wide + x) * 4;
            colours[at] = int(seen.r);
            colours[at + 1] = int(seen.g);
            colours[at + 2] = int(seen.b);
            colours[at + 3] = int(seen.a);
        }
    }
    UnloadImage(image);
    return ([wide, tall], bytes(colours));
}

impl ScreenCanvas.picture_size(key: str) -> list[int] {
    return self.sizes.get(key, [0, 0]);
}

impl ScreenCanvas.has_picture(key: str) -> bool {
    return self.pictures.get(key, 0) != 0;
}

impl ScreenCanvas.picture(key: str, area: Rect, alpha: int = 255) -> bool {
    known = self.pictures.get(key, 0);
    if known == 0 {
        return False;
    }
    left = f32(area.x);
    top = f32(area.y);
    right = f32(area.x + area.w);
    bottom = f32(area.y + area.h);
    rlSetTexture(u32(known));
    rlBegin(i32(7));
    rlColor4ub(u8(255), u8(255), u8(255), u8(max(0, min(255, alpha))));
    rlTexCoord2f(f32(0.0), f32(0.0));
    rlVertex2f(left, top);
    rlTexCoord2f(f32(0.0), f32(1.0));
    rlVertex2f(left, bottom);
    rlTexCoord2f(f32(1.0), f32(1.0));
    rlVertex2f(right, bottom);
    rlTexCoord2f(f32(1.0), f32(0.0));
    rlVertex2f(right, top);
    rlEnd();
    rlSetTexture(u32(0));
    return True;
}

impl ScreenCanvas.copy(words: str) {
    SetClipboardText(words);
}

impl ScreenCanvas.unclip {
    if self.clipped {
        EndScissorMode();
        self.clipped = False;
    }
}

impl screen_color(color: Ink) -> Color {
    return Color(r=u8(color.r), g=u8(color.g), b=u8(color.b), a=u8(color.a));
}
