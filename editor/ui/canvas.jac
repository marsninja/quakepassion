import os;

import from vendor.raylib {
    obj Color {
        has r: u8,
            g: u8,
            b: u8,
            a: u8;
    }

    obj Vector2 {
        has x: f32,
            y: f32;
    }

    obj Texture2D {
        has id: u32,
            width: i32,
            height: i32,
            mipmaps: i32,
            format: i32;
    }

    def DrawRectangle(x: i32, y: i32, width: i32, height: i32, color: Color) -> None;
    def DrawRectangleLines(x: i32, y: i32, width: i32, height: i32, color: Color) -> None;
    def DrawLine(startPosX: i32, startPosY: i32, endPosX: i32, endPosY: i32, color: Color) -> None;
    def DrawTriangle(v1: Vector2, v2: Vector2, v3: Vector2, color: Color) -> None;
    def BeginScissorMode(x: i32, y: i32, width: i32, height: i32) -> None;
    def EndScissorMode -> None;

    obj UiFont {
        has baseSize: i32,
            glyphCount: i32,
            glyphPadding: i32,
            texture: Texture2D,
            recs: u64,
            glyphs: u64;
    }

    def LoadFontEx(fileName: str, fontSize: i32, codepoints: u64, codepointCount: i32) -> UiFont;
    def GetFontDefault -> UiFont;
    def UnloadFont(font: UiFont) -> None;
    def DrawTextEx(
        font: UiFont, text: str, position: Vector2, fontSize: f32, spacing: f32, tint: Color
    ) -> None;
    def MeasureTextEx(font: UiFont, text: str, fontSize: f32, spacing: f32) -> Vector2;
    def SetTextureFilter(texture: Texture2D, filter: i32) -> None;
    def GetWindowScaleDPI -> Vector2;
    def GetClipboardText -> str;
    def SetClipboardText(text: str) -> None;
    def rlLoadTexture(data: bytes, width: i32, height: i32, format: i32, mipmapCount: i32) -> u32;
    def rlUnloadTexture(id: u32) -> None;

    obj UiImage {
        has data: u64,
            width: i32,
            height: i32,
            mipmaps: i32,
            format: i32;
    }

    def LoadImageFromMemory(fileType: str, fileData: bytes, dataSize: i32) -> UiImage;
    def GetImageColor(image: UiImage, x: i32, y: i32) -> Color;
    def LoadTextureFromImage(image: UiImage) -> Texture2D;
    def UnloadImage(image: UiImage) -> None;
    def rlSetTexture(id: u32) -> None;
    def rlBegin(mode: i32) -> None;
    def rlEnd -> None;
    def rlTexCoord2f(x: f32, y: f32) -> None;
    def rlVertex2f(x: f32, y: f32) -> None;
    def rlColor4ub(r: u8, g: u8, b: u8, a: u8) -> None;
}

obj Ink {
    has r: int = 255,
        g: int = 255,
        b: int = 255,
        a: int = 255;

    def faded(alpha: int) -> Ink;
}

def ink(rgb: int, alpha: int = 255) -> Ink;

obj Rect {
    has x: int = 0,
        y: int = 0,
        w: int = 0,
        h: int = 0;

    def right -> int;

    def bottom -> int;

    def holds(px: int, py: int) -> bool;
    def inset(margin: int) -> Rect;
    def within(other: Rect) -> Rect;

    def same(other: Rect) -> bool;
}

obj Theme {
    has window: Ink = ink(0x151412),
        panel: Ink = ink(0x211f1c),
        raised: Ink = ink(0x2c2925),
        header: Ink = ink(0x191715),
        border: Ink = ink(0x3a3530),
        field: Ink = ink(0x141311),
        text: Ink = ink(0xe6dfd4),
        dim: Ink = ink(0x9a9186),
        faint: Ink = ink(0x6b645b),
        accent: Ink = ink(0xff7a18),
        on_accent: Ink = ink(0x1a0f04),
        hover: Ink = ink(0x38332d),
        press: Ink = ink(0x4a4239),
        select: Ink = ink(0x6b3a12),
        warn: Ink = ink(0xe5484d),
        good: Ink = ink(0x4cc38a),
        font: int = 13,
        small: int = 11,
        row: int = 22,
        pad: int = 6,
        gap: int = 4,
        bar: int = 10;
}

def light_theme -> Theme;

obj Canvas {
    has theme: Theme = Theme(),
        clock: float = 0.0;

    def fill(area: Rect, color: Ink) abst;
    def outline(area: Rect, color: Ink) abst;
    def line(x0: int, y0: int, x1: int, y1: int, color: Ink) abst;
    def triangle(x0: int, y0: int, x1: int, y1: int, x2: int, y2: int, color: Ink) abst;
    def text(words: str, x: int, y: int, color: Ink, size: int = 0) abst;
    def text_width(words: str, size: int = 0) -> int abst;
    def clip(area: Rect) abst;
    def unclip abst;
    def copied -> str abst;
    def copy(words: str) abst;
    def keep_picture(key: str, width: int, height: int, rgba: bytes) abst;
    def keep_encoded(key: str, extension: str, data: bytes) -> bool abst;
    def decoded(extension: str, data: bytes) -> tuple[list[int], bytes] abst;
    def picture_size(key: str) -> list[int] abst;
    def has_picture(key: str) -> bool abst;
    def picture(key: str, area: Rect, alpha: int = 255) -> bool abst;
    def label(words: str, area: Rect, color: Ink, align: int = -1, pad: int = 0, size: int = 0);
    def fitted(words: str, width: int, size: int = 0) -> str;
}

obj Stroke {
    has kind: str,
        area: Rect = Rect(),
        words: str = "",
        color: Ink = Ink();
}

obj TraceCanvas(Canvas) {
    has strokes: list[Stroke] = [],
        board: str = "",
        kept: list[str] = [];

    def copied -> str;

    def keep_picture(key: str, width: int, height: int, rgba: bytes);

    def has_picture(key: str) -> bool;

    def keep_encoded(key: str, extension: str, data: bytes) -> bool;

    def decoded(extension: str, data: bytes) -> tuple[list[int], bytes];

    def picture_size(key: str) -> list[int];

    def picture(key: str, area: Rect, alpha: int = 255) -> bool;

    def copy(words: str);

    def line(x0: int, y0: int, x1: int, y1: int, color: Ink);

    def triangle(x0: int, y0: int, x1: int, y1: int, x2: int, y2: int, color: Ink);

    def text_width(words: str, size: int = 0) -> int;

    def unclip;

    def fill(area: Rect, color: Ink);

    def outline(area: Rect, color: Ink);

    def text(words: str, x: int, y: int, color: Ink, size: int = 0);

    def clip(area: Rect);
    def words -> list[str];
}

def rects_outside(area: Rect, holes: list[Rect]) -> list[Rect];

glob UI_FONT_PATHS: list[str] = [
    "/System/Library/Fonts/Supplemental/Arial.ttf",
    "/System/Library/Fonts/Geneva.ttf",
    "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf",
    "/usr/share/fonts/truetype/liberation/LiberationSans-Regular.ttf",
    "/usr/share/fonts/TTF/DejaVuSans.ttf",
    "/usr/share/fonts/dejavu/DejaVuSans.ttf",
    "C:/Windows/Fonts/segoeui.ttf",
];

obj ScreenCanvas(Canvas) {
    has font: UiFont | None = None,
        font_path: str = "",
        loaded: bool = False,
        clipped: bool = False,
        clip_area: Rect = Rect(),
        pictures: dict[str, int] = {},
        sizes: dict[str, list[int]] = {};
    def open(path: str = "");

    def close;

    def fill(area: Rect, color: Ink);

    def outline(area: Rect, color: Ink);

    def line(x0: int, y0: int, x1: int, y1: int, color: Ink);

    def triangle(x0: int, y0: int, x1: int, y1: int, x2: int, y2: int, color: Ink);

    def text(words: str, x: int, y: int, color: Ink, size: int = 0);

    def text_width(words: str, size: int = 0) -> int;

    def clip(area: Rect);

    def copied -> str;

    def keep_picture(key: str, width: int, height: int, rgba: bytes);

    def keep_encoded(key: str, extension: str, data: bytes) -> bool;

    def decoded(extension: str, data: bytes) -> tuple[list[int], bytes];

    def picture_size(key: str) -> list[int];

    def has_picture(key: str) -> bool;

    def picture(key: str, area: Rect, alpha: int = 255) -> bool;

    def copy(words: str);

    def unclip;
}

def:priv screen_color(color: Ink) -> Color;
