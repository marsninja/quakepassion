import os;

import from vendor.raylib {
    def InitWindow(width: i32, height: i32, title: str) -> None;
    def WindowShouldClose -> bool;
    def CloseWindow -> None;
    def BeginDrawing -> None;
    def EndDrawing -> None;
    def SetConfigFlags(flags: u32) -> None;
    def ClearBackground(color: Color) -> None;
    def GetScreenWidth -> i32;
    def GetScreenHeight -> i32;
    def GetRenderWidth -> i32;
    def GetRenderHeight -> i32;
    def GetFrameTime -> f32;
    def GetCharPressed -> i32;
    def IsKeyPressed(key: i32) -> bool;
    def IsKeyPressedRepeat(key: i32) -> bool;
    def IsKeyDown(key: i32) -> bool;
    def SetTargetFPS(fps: i32) -> None;

    obj GalleryImage {
        has data: ptr,
            width: i32,
            height: i32,
            mipmaps: i32,
            format: i32;
    }

    def rlReadScreenPixels(width: i32, height: i32) -> ptr;
    def ExportImage(image: GalleryImage, fileName: str) -> bool;
    def MemFree(ptr: ptr) -> None;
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
