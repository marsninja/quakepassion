impl play(stage: Stage, source: UiSource, width: int = 800, height: int = 600) {
    while source.pending() > 0 {
        stage.frame(source.read(0.016, [], "", False, False, False), width, height, 0.016);
    }
    stage.frame(source.read(0.016, [], "", False, False, False), width, height, 0.016);
}

impl staged(top: Widget, canvas: TraceCanvas | None = None) -> Stage {
    stage = Stage(canvas=canvas if canvas is not None else TraceCanvas());
    stage.open(top);
    return stage;
}
