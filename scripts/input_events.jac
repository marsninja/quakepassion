import from vendor.raylib {
    obj AutomationEvent {
        has frame: u32,
            kind: u32,
            p0: i32,
            p1: i32,
            p2: i32,
            p3: i32;
    }

    def PlayAutomationEvent(event: AutomationEvent) -> None;
}

def event(kind: int, a: int, b: int = 0);

def key(app: App, code: int);

def click(app: App, x: int, y: int);
