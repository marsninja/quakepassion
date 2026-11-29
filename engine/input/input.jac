import from vendor.raylib {
    def IsKeyPressed(key: i32) -> bool;
    def GetMouseWheelMove -> f32;
    def IsMouseButtonPressed(button: i32) -> bool;
    def GetMouseX -> i32;
    def GetMouseY -> i32;
    def DisableCursor -> None;
    def EnableCursor -> None;
}

obj Intent {
    has move: Vec3 = Vec3(),
        look_yaw: float = 0.0,
        look_pitch: float = 0.0,
        jump: bool = False,
        jump_held: bool = False,
        crouch: bool = False,
        fire: bool = False,
        weapon: int = 0,
        weapon_step: int = 0,
        use_item: bool = False,
        use_kind: str = "",
        next_item: bool = False,
        prev_item: bool = False,
        scores: bool = False,
        help: bool = False,
        inventory: bool = False,
        center_view: bool = False,
        impulse: int = 0;
}

obj MouseState {
    has captured: bool = False,
        warmup: int = 0,
        prev_x: float = 0.0,
        prev_y: float = 0.0;
}

glob SPIKE_LIMIT: float = 150.0;

glob _mouse: MouseState = MouseState();

edge Holds: Controls --> Button {}

node Button {
    has name: str,
        holders: list[str] = [],
        state: int = 0;
    def press(holder: str);
    def release(holder: str);
    def fraction -> float;
    def held -> bool;
    def active -> bool;
    def went_down -> bool;
}

walker FindButton {
    has name: str,
        found: Button | None = None;

    can start with Controls entry;
    can check with Button entry;
}

walker ReadButtons {
    has fraction: dict[str, float] = {},
        held: dict[str, bool] = {},
        active: dict[str, bool] = {},
        went_down: dict[str, bool] = {};

    can start with Controls entry;
    can read with Button entry;
}

walker ReleaseButtons {
    can start with Controls entry;
    can release with Button entry;
}

obj InputCvars {
    has sensitivity: Cvar = Cvar(
            name="sensitivity",
            reset_text="5",
            kind="float",
            low=0.0,
            high=100.0,
            flags=CVAR_ARCHIVE,
            description="mouse speed",
        ),
        m_pitch: Cvar = Cvar(
            name="m_pitch",
            reset_text="0.022",
            kind="float",
            flags=CVAR_ARCHIVE,
            description="mouse pitch scale (negative inverts)",
        ),
        m_yaw: Cvar = Cvar(name="m_yaw", reset_text="0.022", kind="float", flags=CVAR_ARCHIVE),
        m_forward: Cvar = Cvar(name="m_forward", reset_text="1", kind="float", flags=CVAR_ARCHIVE),
        m_side: Cvar = Cvar(name="m_side", reset_text="0.8", kind="float", flags=CVAR_ARCHIVE),
        freelook: Cvar = Cvar(
            name="freelook",
            reset_text="1",
            kind="bool",
            flags=CVAR_ARCHIVE,
            aliases=["cl_freelook"],
            description="the mouse always looks up and down",
        ),
        lookstrafe: Cvar = Cvar(name="lookstrafe", reset_text="0", kind="bool", flags=CVAR_ARCHIVE),
        forward_speed: Cvar = Cvar(
            name="cl_forwardspeed",
            reset_text="200",
            kind="float",
            low=0.0,
            high=10000.0,
            flags=CVAR_ARCHIVE,
        ),
        back_speed: Cvar = Cvar(
            name="cl_backspeed",
            reset_text="200",
            kind="float",
            low=0.0,
            high=10000.0,
            flags=CVAR_ARCHIVE,
        ),
        side_speed: Cvar = Cvar(
            name="cl_sidespeed",
            reset_text="350",
            kind="float",
            low=0.0,
            high=10000.0,
            flags=CVAR_ARCHIVE,
        ),
        up_speed: Cvar = Cvar(
            name="cl_upspeed", reset_text="200", kind="float", low=0.0, high=10000.0
        ),
        speed_key: Cvar = Cvar(
            name="cl_movespeedkey", reset_text="2", kind="float", low=0.1, high=10.0
        ),
        yaw_speed: Cvar = Cvar(name="cl_yawspeed", reset_text="140", kind="float"),
        pitch_speed: Cvar = Cvar(name="cl_pitchspeed", reset_text="150", kind="float"),
        angle_speed_key: Cvar = Cvar(name="cl_anglespeedkey", reset_text="1.5", kind="float"),
        run: Cvar = Cvar(
            name="cl_run",
            reset_text="1",
            kind="bool",
            flags=CVAR_ARCHIVE,
            description="always run (the speed key walks)",
        );
}

glob BUTTON_NAMES: list[str] = [
    "forward",
    "back",
    "moveleft",
    "moveright",
    "left",
    "right",
    "lookup",
    "lookdown",
    "moveup",
    "movedown",
    "speed",
    "strafe",
    "attack",
    "jump",
    "use",
    "klook",
    "mlook",
    "showscores",
    "scores",
    "button2",
];

node Controls {
    has cvars: InputCvars = InputCvars(),
        pending: Intent = Intent(),
        booted: bool = False;
    def declare(shell: Shell);
    def command(shell: Shell, args: list[str]);
    def button(name: str) -> Button | None;
    def sample(dt: float) -> Intent;
    def full_move_speed -> float;
    def release_all;
}

def mouse_captured -> bool;
def _capture;
def _release;
def mouse_motion -> tuple[float, float];
