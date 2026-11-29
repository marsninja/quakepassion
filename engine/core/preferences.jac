import os;
import math;

glob SETTINGS_HEADER: str = "// QUAKEPASSION SETTINGS 4";

obj Preferences {
    has home: str = "";
    def folder -> str;

    def path -> str;
    def bindings_path(game: str) -> str;

    def exists -> bool;
    def current -> bool;
    def settings_text -> str;

    def bindings_text(game: str) -> str;
    def save(lines: list[str]);
    def forget_bindings(game: str);
    def save_bindings(game: str, lines: list[str]);
}

def legacy_settings(text: str) -> str;
def:priv legacy_number(value: float, scale: float) -> str;
