impl StageTotals.add(times: RenderTimes, frame: float) {
    self.frames += 1;
    self.total += frame;
    self.visible += times.visible;
    self.portal += times.portal;
    self.world += times.world;
    self.models += times.models;
    self.effects += times.effects;
    self.weapon += times.weapon;
    self.present += times.present;
}

impl StageTotals.print_summary(label: str) {
    n = float(max(1, self.frames));
    print(
        "PERF",
        label,
        "frame",
        round(self.total / n, 3),
        "models",
        round(self.models / n, 3),
        "world",
        round(self.world / n, 3),
        "effects",
        round(self.effects / n, 3),
        "weapon",
        round(self.weapon / n, 3),
        "visible",
        round(self.visible / n, 3),
        "portal",
        round(self.portal / n, 3),
        "present",
        round(self.present / n, 3),
    );
}

impl render_block(app: App, frames: int) -> StageTotals {
    totals = StageTotals();
    for i in range(frames) {
        start = float(GetTime());
        app.render_frame();
        totals.add(app.render_times, (float(GetTime()) - start) * 1000.0);
    }
    return totals;
}
