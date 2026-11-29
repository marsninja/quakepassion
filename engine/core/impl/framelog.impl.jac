impl FrameLog.note(now: float, ticks: int, dt: float, times: list[float]) -> bool {
    if self.first == 0.0 {
        self.first = now;
        self.last = now;
        return False;
    }
    self.rows.append(now - self.first);
    self.rows.append((now - self.last) * 1000.0);
    self.rows.append(float(ticks));
    self.rows.append(dt * 1000.0);
    self.rows.extend(times);
    self.last = now;
    return self.limit > 0.0 and now - self.first >= self.limit;
}

impl FrameLog.save {
    width = len(FRAME_COLUMNS);
    with open(self.path, "w") as out {
        out.write(",".join(FRAME_COLUMNS) + "\n");
        for start in range(0, len(self.rows), width) {
            out.write(
                ",".join([str(round(value, 3)) for value in self.rows[start:start + width]]) + "\n"
            );
        }
    }
}
