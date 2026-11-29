impl SkinPane.on(event: UiEvent, stage: Stage) -> bool {
    if event.kind == "key" or event.kind == "text" {
        return False;
    }
    self.events.append(event);
    return True;
}

impl SkinPane.take -> list[UiEvent] {
    taken = self.events;
    self.events = [];
    return taken;
}

impl SkinPane.solid -> bool {
    return True;
}
