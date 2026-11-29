impl frame_normals(frame: AnimationFrame) -> list[Vec3] {
    if frame.normals or not frame.normal_indices {
        return frame.normals;
    }
    return [quake_vertex_normal(int(index)) for index in frame.normal_indices];
}

impl ShaderWave.at(seconds: float) -> float {
    x = self.phase + seconds * self.frequency;
    f = x - float(int(x)) if x >= 0.0 else x - float(int(x) - 1);
    value = 0.0;
    if self.func == "sin" {
        value = math.sin(f * 2.0 * math.pi);
    } elif self.func == "triangle" {
        value = 4.0 * f if f < 0.25 else (2.0 - 4.0 * f if f < 0.75 else 4.0 * f - 4.0);
    } elif self.func == "square" {
        value = 1.0 if f < 0.5 else -1.0;
    } elif self.func == "sawtooth" {
        value = f;
    } elif self.func == "inversesawtooth" {
        value = 1.0 - f;
    } elif self.func == "noise" {
        value = math.sin(x * 12.9898) * 0.5 + math.sin(x * 78.233) * 0.5;
    }
    return self.base + value * self.amplitude;
}

impl ShaderWave.shifted(seconds: float, offset: float) -> float {
    moved = ShaderWave(
        func=self.func,
        base=self.base,
        amplitude=self.amplitude,
        phase=self.phase + offset,
        frequency=self.frequency,
    );
    return moved.at(seconds);
}

impl stage_frame(seconds: float, frequency: float, count: int) -> int {
    return int(max(0.0, seconds) * frequency) % count if count > 0 else 0;
}

impl model_name(data: bytes, offset: int, size: int) -> str {
    require_range(data, offset, size);
    end = offset;
    while end < offset + size and data[end] != 0 {
        end += 1;
    }
    return data[offset:end].decode("utf-8");
}

impl model_count(value: int, maximum: int, label: str, minimum: int = 1) -> int {
    if value < minimum or value > maximum {
        raise ValueError("Invalid model " + label);
    }
    return value;
}

impl pose(surface: AnimatedSurface, first: int, second: int, blend: float) -> list[Vec3] {
    if first < 0 or second < 0 or first >= len(surface.frames) or second >= len(surface.frames) {
        raise ValueError("Animation frame out of range");
    }
    a = surface.frames[first].vertices;
    b = surface.frames[second].vertices;
    if len(a) != len(b) {
        raise ValueError("Animation vertex count changed");
    }
    fraction = max(0.0, min(1.0, blend));
    return [a[i].scale(1.0 - fraction).add(b[i].scale(fraction)) for i in range(len(a))];
}
