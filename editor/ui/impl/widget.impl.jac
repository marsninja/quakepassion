impl Widget.kids -> list[Widget] {
    return [self ->:Child:->][?:Widget];
}

impl Widget.parent -> Widget | None {
    above = [self <-:Child:<-][?:Widget];
    return above[0] if above else None;
}

impl Widget.adopt(kid: Widget) -> Widget {
    self +>:Child:+> kid;
    kid.along = self.lays_across();
    return kid;
}

impl Widget.lays_across -> bool {
    return False;
}

impl Widget.fixed(across: bool) -> int {
    return self.size if across == self.along else 0;
}

impl Widget.orphan(kid: Widget) {
    self del ->:Child:-> kid;
}

impl Widget.clear {
    for kid in self.kids() {
        self del ->:Child:-> kid;
    }
}

impl Widget.find(name: str) -> Widget | None {
    search = self spawn FindWidget(name=name);
    return search.found;
}

impl Widget.wanted(canvas: Canvas, across: bool) -> int {
    return self.fixed(across);
}

impl Widget.place(canvas: Canvas) {}

impl Widget.draw(canvas: Canvas) {}

impl Widget.draw_over(canvas: Canvas) {}

impl Widget.on(event: UiEvent, stage: Stage) -> bool {
    return False;
}

impl Widget.track(stage: Stage) {}

impl Widget.solid -> bool {
    return False;
}

impl Widget.focusable -> bool {
    return False;
}

impl Widget.tabbed -> bool {
    return self.focusable();
}

impl Widget.flies -> bool {
    return True;
}

impl Widget.asks -> str {
    return "";
}

impl Arrange.lay with Widget entry {
    if not here.shown {
        return;
    }
    across = here.lays_across();
    for kid in [here ->:Child:->][?:Widget] {
        kid.along = across;
    }
    here.place(self.canvas);
    visible = here.area.within(here.clip);
    for kid in [here ->:Child:->][?:Widget] {
        kid.clip = kid.area.within(visible);
    }
    visit :0: [here ->:Child:->];
}

impl Paint.under with Widget entry {
    if not here.shown or here.clip.w <= 0 or here.clip.h <= 0 {
        return;
    }
    self.canvas.clip(here.clip);
    here.draw(self.canvas);
    self.drawn += 1;
    visit :0: [here ->:Child:->];
}

impl Paint.over with Widget exit {
    if here.shown and here.clip.w > 0 and here.clip.h > 0 {
        self.canvas.clip(here.clip);
        here.draw_over(self.canvas);
    }
}

impl Pick.probe with Widget entry {
    if not here.shown or not here.clip.holds(self.x, self.y) {
        return;
    }
    if here.enabled and here.solid() {
        self.found = here;
    }
    visit :0: [here ->:Child:->];
}

impl Deliver.offer with Widget entry {
    if here.enabled and here.on(self.event, self.stage) {
        self.taken = True;
        disengage;
    }
    visit [here <-:Child:<-];
}

impl Focusables.look with Widget entry {
    if not here.shown {
        return;
    }
    if here.tabbed() {
        self.found.append(here);
    }
    visit :0: [here ->:Child:->];
}

impl FindWidget.look with Widget entry {
    if here.name == self.name {
        self.found = here;
        disengage;
    }
    visit :0: [here ->:Child:->];
}

impl Stage.next_focus(back: bool = False) -> bool {
    keyed = self.focus;
    if keyed is None {
        return False;
    }
    for layer in self.layers() {
        tour = layer spawn Focusables();
        if keyed not in tour.found {
            continue;
        }
        if len(tour.found) < 2 {
            return False;
        }
        place = tour.found.index(keyed);
        self.focus_on(tour.found[(place + (len(tour.found) - 1 if back else 1)) % len(tour.found)]);
        return True;
    }
    return False;
}

impl Stage.flyover -> str {
    target = self.hover;
    if not self.flyovers
        or self.rested < 0.7
        or self.held is not None
        or self.carrying
        or target is None
        or not target.flies()
    {
        return "";
    }
    return self.hint();
}

impl Stage.offer(what: str, words: str = "") {
    self.offered = what;
    self.offered_words = words or what;
    self.offered_x = self.input.x;
    self.offered_y = self.input.y;
    self.carrying = False;
}

impl Stage.layers -> list[Widget] {
    return [self ->:Layer:->][?:Widget];
}

impl Stage.open(layer: Widget) {
    self +>:Layer:+> layer;
}

impl Stage.close(layer: Widget) {
    if layer in self.layers() {
        self del ->:Layer:-> layer;
    }
    target = self.hover;
    if target is not None {
        target.hovered = False;
    }
    self.hover = None;
    if self.held is not None {
        self.release_hold();
    }
}

impl Stage.dismiss {
    for layer in self.layers() {
        if layer.transient {
            self.close(layer);
        }
    }
}

impl Stage.emit(command: str) {
    if command {
        self.commands.append(command);
    }
}

impl Stage.take_commands -> list[str] {
    asked = self.commands;
    self.commands = [];
    return asked;
}

impl Stage.focus_on(widget: Widget | None) {
    old = self.focus;
    if old is widget {
        return;
    }
    if old is not None {
        old.focused = False;
        old.on(UiEvent(kind="blur"), self);
    }
    self.focus = widget;
    if widget is not None {
        widget.focused = True;
        widget.on(UiEvent(kind="focus"), self);
    }
}

impl Stage.release_hold {
    target = self.held;
    if target is not None {
        target.held = False;
    }
    self.held = None;
}

impl Stage.hint -> str {
    target = self.hover;
    while target is not None {
        if target.hint {
            return target.hint;
        }
        target = target.parent();
    }
    return "";
}

impl Stage.pick(x: int, y: int) -> Widget | None {
    stack = self.layers();
    for i in range(len(stack) - 1, -1, -1) {
        probe = stack[i] spawn Pick(x=x, y=y);
        if probe.found is not None {
            return probe.found;
        }
        if stack[i].modal {
            return None;
        }
    }
    return None;
}

impl Stage.arrange {
    screen = Rect(x=0, y=0, w=self.width, h=self.height);
    stack = self.layers();
    for i in range(len(stack)) {
        layer = stack[i];
        if i == 0 {
            layer.area = screen;
        }
        layer.clip = layer.area.within(screen);
        layer spawn Arrange(canvas=self.canvas);
    }
}

impl Stage.send(target: Widget, event: UiEvent) -> bool {
    delivery = target spawn Deliver(event=event, stage=self);
    return delivery.taken;
}

impl Stage.frame(input: UiInput, width: int, height: int, dt: float) {
    self.input = input;
    self.width = width;
    self.height = height;
    self.clock += dt;
    self.canvas.clock = self.clock;
    self.loose_keys = [];
    self.loose_text = "";
    self.arrange();

    under = self.pick(input.x, input.y);
    old = self.hover;
    if under is not old
        or input.dx != 0
        or input.dy != 0
        or input.wheel != 0.0
        or len(input.keys) > 0
    {
        self.rested = 0.0;
    } else {
        self.rested += dt;
    }
    if under is not old {
        if old is not None {
            old.hovered = False;
        }
        if under is not None {
            under.hovered = True;
        }
        self.hover = under;
    }

    for button in range(3) {
        if input.pressed[button] {
            for layer in self.layers() {
                if layer.transient and not layer.area.holds(input.x, input.y) {
                    self.close(layer);
                }
            }
            under = self.pick(input.x, input.y);
            self.hover = under;
            if under is not None {
                under.hovered = True;
            }
            self.focus_on(under if under is not None and under.focusable() else None);
            if under is not None {
                self.held = under;
                under.held = True;
                self.send(
                    under,
                    self.pointer_event(
                        "double" if input.double and button == 0 else "press", button
                    ),
                );
            }
        }
    }
    holder = self.held;
    if holder is not None and (input.dx != 0 or input.dy != 0) {
        self.send(holder, self.pointer_event("drag", 0));
    }
    if self.offered
        and holder is not None
        and not self.carrying
        and abs(input.x - self.offered_x) + abs(input.y - self.offered_y) > 6
    {
        self.carrying = True;
    }
    for button in range(3) {
        if input.released[button] {
            holder = self.held;
            if holder is not None {
                self.send(holder, self.pointer_event("release", button));
                landed = self.pick(input.x, input.y);
                if landed is holder {
                    self.send(holder, self.pointer_event("click", button));
                    if button == 0 and self.carrying {
                        within = self.pointer_event("drop", 0);
                        within.text = self.offered;
                        self.send(holder, within);
                    }
                } elif button == 0 and self.carrying and landed is not None {
                    dropped = self.pointer_event("drop", 0);
                    dropped.text = self.offered;
                    self.send(landed, dropped);
                }
                self.release_hold();
            }
            if button == 0 {
                self.offered = "";
                self.carrying = False;
            }
        }
    }
    if self.held is None and self.offered {
        self.offered = "";
        self.carrying = False;
    }
    if input.wheel != 0.0 {
        target = self.hover;
        if target is not None {
            self.send(target, self.pointer_event("wheel", 0));
        }
    }
    for key in input.keys {
        if key.startswith("MOUSE") or key.startswith("MWHEEL") {
            continue;
        }
        event = UiEvent(
            kind="key",
            key=key,
            x=input.x,
            y=input.y,
            shift=input.shift,
            ctrl=input.ctrl,
            alt=input.alt,
        );
        keyed = self.focus;
        if key == "TAB" and keyed is not None and self.next_focus(input.shift) {
            continue;
        }
        if keyed is None or not self.send(keyed, event) {
            self.loose_keys.append(key);
        }
    }
    if input.text {
        keyed = self.focus;
        if keyed is None or not self.send(keyed, UiEvent(kind="text", text=input.text)) {
            self.loose_text = input.text;
        }
    }
}

impl Stage.pointer_event(kind: str, button: int) -> UiEvent {
    input = self.input;
    return UiEvent(
        kind=kind,
        x=input.x,
        y=input.y,
        dx=input.dx,
        dy=input.dy,
        button=button,
        wheel=input.wheel,
        shift=input.shift,
        ctrl=input.ctrl,
        alt=input.alt,
    );
}

impl Stage.paint -> int {
    drawn = 0;
    for layer in self.layers() {
        pass_over = layer spawn Paint(canvas=self.canvas);
        drawn += pass_over.drawn;
    }
    self.canvas.unclip();
    if self.carrying and self.offered {
        theme = self.canvas.theme;
        wide = self.canvas.text_width(self.offered_words, theme.small) + 12;
        tag = Rect(x=self.input.x + 14, y=self.input.y + 10, w=wide, h=theme.row - 4);
        self.canvas.fill(tag, theme.header);
        self.canvas.outline(tag, theme.accent);
        self.canvas.text(self.offered_words, tag.x + 6, tag.y + 3, theme.text, theme.small);
    }
    said = self.flyover();
    if said {
        theme = self.canvas.theme;
        wide = min(self.canvas.text_width(said, theme.small) + 12, max(40, self.width - 8));
        tag = Rect(
            x=max(4, min(self.input.x + 14, self.width - wide - 4)),
            y=self.input.y + 20
                if self.input.y + 20 + theme.row < self.height
                else self.input.y - theme.row - 4,
            w=wide,
            h=theme.row - 4,
        );
        self.canvas.clip(tag);
        self.canvas.fill(tag, theme.header);
        self.canvas.outline(tag, theme.dim);
        self.canvas.text(said, tag.x + 6, tag.y + 3, theme.text, theme.small);
        self.canvas.unclip();
    }
    return drawn;
}
