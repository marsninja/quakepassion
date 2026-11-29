impl play(stage: Stage, source: UiSource) {
    while source.pending() > 0 {
        stage.frame(source.read(0.016, [], "", False, False, False), 800, 600, 0.016);
    }
    stage.frame(source.read(0.016, [], "", False, False, False), 800, 600, 0.016);
}
