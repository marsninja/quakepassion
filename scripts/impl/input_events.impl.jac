impl event(kind: int, a: int, b: int = 0) {
    PlayAutomationEvent(
        AutomationEvent(frame=u32(0), kind=u32(kind), p0=i32(a), p1=i32(b), p2=i32(0), p3=i32(0))
    );
}

impl key(app: App, code: int) {
    event(2, code);
    assert app.step();
    event(1, code);
    assert app.step();
}

impl click(app: App, x: int, y: int) {
    event(7, x, y);
    event(6, 0);
    assert app.step();
    event(5, 0);
    assert app.step();
}
