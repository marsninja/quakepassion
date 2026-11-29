glob CHORD_LAYERS: list[str] = ["", "ctrl+", "shift+", "ctrl+shift+"];
def chord_parts(chord: str) -> tuple[str, str];
def layer_of(layers: dict[str, Keyboard], held: str) -> Keyboard;
def bind_chord(layers: dict[str, Keyboard], chord: str, command: str) -> str;
def chord_command(layers: dict[str, Keyboard], held: str, key_name: str) -> str;
def bound_chords(layers: dict[str, Keyboard]) -> list[tuple[str, str]];
