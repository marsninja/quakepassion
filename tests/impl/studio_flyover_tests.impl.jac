impl play(stage: Stage, source: UiSource, more: int = 1) {
    while source.pending() > 0 {
        stage.frame(source.read(0.016, [], "", False, False, False), 800, 600, 0.016);
    }
    for extra in range(more) {
        stage.frame(source.read(0.016, [], "", False, False, False), 800, 600, 0.016);
    }
}

impl flown(stage: Stage, canvas: TraceCanvas, words: str) -> int {
    canvas.strokes = [];
    stage.paint();
    return len([
        stroke
        for stroke in canvas.strokes
        if stroke.kind == "text" and stroke.words == words
    ]);
}
