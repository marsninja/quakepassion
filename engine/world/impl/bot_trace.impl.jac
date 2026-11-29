impl trace_text(value: str) -> str {
    out = value.replace("\\", "\\\\").replace("\"", "\\\"").replace("\n", " ");
    return "\"" + out + "\"";
}

impl trace_number(value: float, places: int = 1) -> str {
    return str(round(value, places));
}

impl trace_point(point: Vec3) -> str {
    return "[" + str(int(point.x)) + ", " + str(int(point.y)) + ", " + str(int(point.z)) + "]";
}

impl BotTrace.on -> bool {
    return self.path != "";
}

impl BotTrace.event(kind: str, clock: float, fields: dict[str, str]) {
    if not self.path {
        return;
    }
    parts = ["\"kind\": " + trace_text(kind), "\"t\": " + trace_number(clock)];
    for key in fields.keys() {
        parts.append(trace_text(key) + ": " + fields[key]);
    }
    try {
        with open(self.path, "a") as out {
            out.write("{" + ", ".join(parts) + "}\n");
        }
    } except Exception as error {
        print("AUTOPLAY trace not written:", error);
        self.path = "";
    }
}

impl BotTrace.sample(clock: float, dt: float, line: str) {
    if not self.path {
        return;
    }
    self.sample_wait -= dt;
    if self.sample_wait > 0.0 {
        return;
    }
    self.sample_wait = 0.1;
    self.samples.append(line);
    if len(self.samples) > 100 {
        self.samples = self.samples[len(self.samples) - 100:];
    }
}

impl BotTrace.dump(reason: str, clock: float) {
    if not self.path or not self.samples {
        return;
    }
    self.event(
        "blackbox",
        clock,
        {"reason": trace_text(reason), "samples": "[" + ", ".join(self.samples) + "]"},
    );
}
