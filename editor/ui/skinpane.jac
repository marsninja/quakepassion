node SkinPane(Picture) {
    has events: list[UiEvent] = [];

    def on(event: UiEvent, stage: Stage) -> bool;

    def take -> list[UiEvent];

    def solid -> bool;
}
