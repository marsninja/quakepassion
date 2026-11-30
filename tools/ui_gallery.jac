import os;

import from raylib {
    BeginDrawing,
    ClearBackground,
    CloseWindow,
    EndDrawing,
    ExportImage,
    Image as GalleryImage,
    GetCharPressed,
    GetFrameTime,
    GetRenderHeight,
    GetRenderWidth,
    GetScreenHeight,
    GetScreenWidth,
    InitWindow,
    IsKeyDown,
    IsKeyPressed,
    IsKeyPressedRepeat,
    MemFree,
    SetConfigFlags,
    SetTargetFPS,
    WindowShouldClose,
    rlReadScreenPixels,
}

glob GALLERY_KEYS: list[tuple[int, str]] = [
    (257, "ENTER"),
    (256, "ESCAPE"),
    (259, "BACKSPACE"),
    (261, "DEL"),
    (263, "LEFTARROW"),
    (262, "RIGHTARROW"),
    (268, "HOME"),
    (269, "END"),
    (258, "TAB"),
    (65, "a"),
    (67, "c"),
    (86, "v"),
    (88, "x"),
];

def gallery_script(source: UiSource, text: str);

def gallery_shot(path: str);

def run_ui(args: list[str]);
