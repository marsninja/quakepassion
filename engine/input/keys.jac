import from vendor.raylib {
    def IsKeyDown(key: i32) -> bool;
    def IsKeyPressedRepeat(key: i32) -> bool;
    def IsMouseButtonDown(button: i32) -> bool;
    def GetCharPressed -> i32;
    def GetMouseWheelMove -> f32;
}

edge HasKey: Keyboard --> Key {}

node Key {
    has name: str,
        device: str = "key",
        inputs: list[int] = [],
        binding: str = "",
        down: bool = False;
}

obj KeyEvent {
    has key: Key,
        down: bool,
        repeat: bool = False;
}

glob KEY_NAME_CODES: list[tuple[str, list[int]]] = [
    ("TAB", [258]),
    ("ENTER", [257]),
    ("ESCAPE", [256]),
    ("SPACE", [32]),
    ("BACKSPACE", [259]),
    ("UPARROW", [265]),
    ("DOWNARROW", [264]),
    ("LEFTARROW", [263]),
    ("RIGHTARROW", [262]),
    ("ALT", [342, 346]),
    ("CTRL", [341, 345]),
    ("SHIFT", [340, 344]),
    ("COMMAND", [343, 347]),
    ("CAPSLOCK", [280]),
    ("F1", [290]),
    ("F2", [291]),
    ("F3", [292]),
    ("F4", [293]),
    ("F5", [294]),
    ("F6", [295]),
    ("F7", [296]),
    ("F8", [297]),
    ("F9", [298]),
    ("F10", [299]),
    ("F11", [300]),
    ("F12", [301]),
    ("INS", [260]),
    ("DEL", [261]),
    ("PGDN", [267]),
    ("PGUP", [266]),
    ("HOME", [268]),
    ("END", [269]),
    ("PAUSE", [284]),
    ("KP_HOME", [327]),
    ("KP_UPARROW", [328]),
    ("KP_PGUP", [329]),
    ("KP_LEFTARROW", [324]),
    ("KP_5", [325]),
    ("KP_RIGHTARROW", [326]),
    ("KP_END", [321]),
    ("KP_DOWNARROW", [322]),
    ("KP_PGDN", [323]),
    ("KP_ENTER", [335]),
    ("KP_INS", [320]),
    ("KP_DEL", [330]),
    ("KP_SLASH", [331]),
    ("KP_MINUS", [333]),
    ("KP_PLUS", [334]),
    ("KP_NUMLOCK", [282]),
    ("KP_STAR", [332]),
    ("KP_EQUALS", [336]),
    ("'", [39]),
    (",", [44]),
    ("-", [45]),
    (".", [46]),
    ("/", [47]),
    ("SEMICOLON", [59]),
    ("=", [61]),
    ("[", [91]),
    ("\\", [92]),
    ("]", [93]),
    ("`", [96]),
];

glob KEY_SPELLINGS: dict[str, str] = {";": "SEMICOLON"};

node Keyboard {
    has booted: bool = False,
        dirty: bool = False,
        wheel: float = 0.0;
    def boot;
    def key(word: str, make: bool = False) -> Key | None;
    def any_down -> bool;

    def is_down(name: str) -> bool;
    def poll -> tuple[list[KeyEvent], list[str]];
    def release_all -> list[KeyEvent];
    def keys_for(command: str) -> list[str];
    def set_binding(word: str, command: str) -> bool;
    def binding_lines -> list[str];
    def command(shell: Shell, args: list[str]);
    def declare(shell: Shell);
}

def key_canonical_name(word: str) -> str;
def key_config_word(name: str) -> str;

walker FindKey {
    has name: str,
        found: Key | None = None;

    can start with Keyboard entry;

    can check with Key entry;
}

walker PollKeys {
    has wheel: float = 0.0,
        events: list[KeyEvent] = [];

    can start with Keyboard entry;

    can sample with Key entry;
}

walker ReleaseKeys {
    has events: list[KeyEvent] = [];

    can start with Keyboard entry;

    can clear with Key entry;
}

walker BoundKeys {
    has command: str = "",
        names: list[str] = [],
        bindings: list[str] = [];

    can start with Keyboard entry;

    can gather with Key entry;
}

walker HeldKeys {
    has held: int = 0;

    can start with Keyboard entry;

    can count with Key entry;
}

walker Unbind {
    can start with Keyboard entry;

    can clear with Key entry;
}

def key_event_commands(binding: str, key_name: str, down: bool) -> list[str];
