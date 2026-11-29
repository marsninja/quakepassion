import os;
import time;
import from zipfile { ZipFile }

import from vendor.raylib {
    def DrawRectangle(x: i32, y: i32, width: i32, height: i32, color: Color) -> None;
    def DrawText(text: str, x: i32, y: i32, size: i32, color: Color) -> None;
    def GetMouseWheelMove -> f32;
}

glob SETTING_PITCH: int = 24;
def game_directory(game: str) -> str;

def map_names(names: list[str]) -> list[str];
def loose_maps(folder: str) -> list[str];
def note_level(game: str, name: str, data: bytes, names: list[str], titles: dict[str, str]);
def map_entity_text(data: bytes, game: str) -> str;
def is_q1_level(data: bytes) -> bool;
def map_title(data: bytes, game: str) -> str;

obj LevelMenu {
    has opened: bool = False,
        settings_open: bool = False,
        setting_selected: int = 0,
        settings_labels: list[str] = [],
        controls_open: bool = False,
        controls_selected: int = 0,
        controls_offset: int = 0,
        controls_labels: list[str] = [],
        controls_keys: list[str] = [],
        grabbing: bool = False,
        ox: int = 0,
        oy: int = 0,
        restore_mouse: bool = False,
        game: int = 0,
        selected: int = 0,
        offset: int = 0,
        maps: list[str] = [],
        labels: list[str] = [],
        message: str = "",
        seed_cursor: int = 0,
        seed_text: str = "",
        passion_engine: str = "v4",
        typed: list[str] = [],
        games: list[str] = ["q1", "q2", "q3", "passion"],
        pack: int = 0,
        packs: list[str] = [],
        pack_titles: list[str] = [],
        listed_maps: dict[str, list[str]] = {},
        listed_titles: dict[str, list[str]] = {},
        arena_texts: dict[str, str] = {};
    def scan;
    def chosen_pack -> str;
    def choose_pack(index: int);
    def list_maps;
    def roll_seed;
    def choose_seed;
    def show_run(name: str);
    def read_pack(pack: ContentPack);
    def order_arenas(text: str);
    def place(width: int, height: int);

    def hit(x: int, y: int, w: int, h: int) -> bool;
    def box(x: int, y: int, w: int, h: int, color: Color);
    def label(text: str, x: int, y: int, size: int, color: Color);
    def show(page: str);
    def update(width: int, height: int) -> str;
    def update_seed(click: bool) -> str;
    def update_controls(click: bool) -> str;

    def draw(width: int, height: int);
    def draw_seed(white: Color, amber: Color, brown: Color);
    def draw_controls(white: Color, amber: Color, brown: Color);
}
