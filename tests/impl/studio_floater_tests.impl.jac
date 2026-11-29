impl play(stage: Stage, source: UiSource, width: int = 800, height: int = 600) {
    while source.pending() > 0 {
        stage.frame(source.read(0.016, [], "", False, False, False), width, height, 0.016);
    }
    stage.frame(source.read(0.016, [], "", False, False, False), width, height, 0.016);
}

impl floated -> tuple[Stage, Floater, ViewArea, PushButton] {
    under = PushButton(text="Under", command="under", grow=1);
    top = Box();
    top.adopt(under);
    stage = Stage(canvas=TraceCanvas());
    stage.open(top);
    view = ViewArea();
    window = Floater(title="3D 2", command="close 2", note="its own camera");
    window.adopt(view);
    window.area = Rect(x=100, y=100, w=300, h=200);
    stage.open(window);
    return (stage, window, view, under);
}
