import from vendor.raylib {
    def GetMouseX -> i32;
    def GetMouseY -> i32;
    def IsMouseButtonDown(button: i32) -> bool;
    def GetMouseWheelMove -> f32;
}

obj UiInput {
    has x: int = 0,
        y: int = 0,
        dx: int = 0,
        dy: int = 0,
        wheel: float = 0.0,
        down: list[bool] = [False, False, False],
        pressed: list[bool] = [False, False, False],
        released: list[bool] = [False, False, False],
        double: bool = False,
        keys: list[str] = [],
        text: str = "",
        shift: bool = False,
        ctrl: bool = False,
        alt: bool = False;
}

obj UiStep {
    has kind: str,
        x: int = 0,
        y: int = 0,
        button: int = 0,
        amount: float = 0.0,
        words: str = "";
}

obj UiSource {
    has scripted: bool = False,
        steps: list[UiStep] = [],
        x: int = 0,
        y: int = 0,
        down: list[bool] = [False, False, False],
        shift: bool = False,
        ctrl: bool = False,
        alt: bool = False,
        press_time: float = -10.0,
        press_x: int = 0,
        press_y: int = 0,
        clock: float = 0.0;

    def script(step: UiStep);
    def pending -> int;
    def read(dt: float, keys: list[str], text: str, shift: bool, ctrl: bool, alt: bool) -> UiInput;
}

def script_click(source: UiSource, x: int, y: int, button: int = 0, double: bool = False);
def script_drag(
    source: UiSource, x0: int, y0: int, x1: int, y1: int, button: int = 0, frames: int = 6
);
