impl play(stage: Stage, source: UiSource, width: int = 800, height: int = 600) {
    while source.pending() > 0 {
        stage.frame(source.read(0.016, [], "", False, False, False), width, height, 0.016);
    }
    stage.frame(source.read(0.016, [], "", False, False, False), width, height, 0.016);
}

impl press_key(source: UiSource, name: str, ctrl: bool = False) {
    if ctrl {
        source.script(UiStep(kind="ctrl", button=1));
    }
    source.script(UiStep(kind="key", words=name));
    if ctrl {
        source.script(UiStep(kind="ctrl", button=0));
    }
}

impl type_words(source: UiSource, words: str) {
    source.script(UiStep(kind="type", words=words));
}

impl combo_stage -> tuple[Stage, Combo] {
    field = Combo(
        command="set target", choices=["door_a", "door_b", "lift", "trapdoor"], value="lift"
    );
    top = Box();
    top.adopt(field);
    stage = Stage(canvas=TraceCanvas());
    stage.open(top);
    return (stage, field);
}

impl area_stage(value: str, wide: int = 0) -> tuple[Stage, TextArea] {
    area = TextArea(command="set message", value=value, size=wide);
    top = Box(across=wide > 0);
    top.adopt(area);
    stage = Stage(canvas=TraceCanvas());
    stage.open(top);
    return (stage, area);
}
