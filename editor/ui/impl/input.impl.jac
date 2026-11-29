impl UiSource.script(step: UiStep) {
    self.scripted = True;
    self.steps.append(step);
}

impl UiSource.pending -> int {
    return len(self.steps);
}

impl UiSource.read(
    dt: float, keys: list[str], text: str, shift: bool, ctrl: bool, alt: bool
) -> UiInput {
    self.clock += dt;
    frame = UiInput();
    was_down = list(self.down);
    old_x = self.x;
    old_y = self.y;
    if self.scripted {
        if self.steps {
            step = self.steps.pop(0);
            if step.kind in ["move", "down", "up", "double"] and (step.x >= 0 and step.y >= 0) {
                self.x = step.x;
                self.y = step.y;
            }
            if step.kind == "down" or step.kind == "double" {
                self.down[step.button] = True;
                frame.double = step.kind == "double";
            } elif step.kind == "up" {
                self.down[step.button] = False;
            } elif step.kind == "wheel" {
                frame.wheel = step.amount;
            } elif step.kind == "key" {
                frame.keys = [step.words];
            } elif step.kind == "type" {
                frame.text = step.words;
            } elif step.kind == "shift" {
                self.shift = step.button != 0;
            } elif step.kind == "ctrl" {
                self.ctrl = step.button != 0;
            } elif step.kind == "alt" {
                self.alt = step.button != 0;
            }
        }
        frame.shift = self.shift;
        frame.ctrl = self.ctrl;
        frame.alt = self.alt;
    } else {
        self.x = int(GetMouseX());
        self.y = int(GetMouseY());
        for button in range(3) {
            self.down[button] = IsMouseButtonDown(i32(button));
        }
        frame.wheel = float(GetMouseWheelMove());
        frame.keys = keys;
        frame.text = text;
        frame.shift = shift;
        frame.ctrl = ctrl;
        frame.alt = alt;
    }
    frame.x = self.x;
    frame.y = self.y;
    frame.dx = self.x - old_x;
    frame.dy = self.y - old_y;
    frame.down = list(self.down);
    for button in range(3) {
        frame.pressed[button] = self.down[button] and not was_down[button];
        frame.released[button] = was_down[button] and not self.down[button];
    }
    if frame.pressed[0] and not self.scripted {
        near = abs(self.x - self.press_x) <= 4 and abs(self.y - self.press_y) <= 4;
        frame.double = near and self.clock - self.press_time < 0.4;
        self.press_time = -10.0 if frame.double else self.clock;
        self.press_x = self.x;
        self.press_y = self.y;
    }
    return frame;
}

impl script_click(source: UiSource, x: int, y: int, button: int = 0, double: bool = False) {
    source.script(UiStep(kind="move", x=x, y=y));
    source.script(UiStep(kind="double" if double else "down", x=x, y=y, button=button));
    source.script(UiStep(kind="up", x=x, y=y, button=button));
}

impl script_drag(
    source: UiSource, x0: int, y0: int, x1: int, y1: int, button: int = 0, frames: int = 6
) {
    source.script(UiStep(kind="move", x=x0, y=y0));
    source.script(UiStep(kind="down", x=x0, y=y0, button=button));
    count = max(1, frames);
    for i in range(1, count + 1) {
        source.script(
            UiStep(kind="move", x=x0 + ((x1 - x0) * i) // count, y=y0 + ((y1 - y0) * i) // count)
        );
    }
    source.script(UiStep(kind="up", x=x1, y=y1, button=button));
}
