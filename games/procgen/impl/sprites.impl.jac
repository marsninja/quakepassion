impl sprite_picture(name: str, w: int, h: int, phase: float) -> Picture {
    lower = name.lower();
    seed = hash_label(18, lower);
    noise = fbm(w, h, 4, 4, 0.55, seed + int(phase * 16.0));
    made = Picture(w=w, h=h, a=[0.0] * (w * h));
    fire = [hex_rgb("3b0700"), hex_rgb("b33b07"), hex_rgb("ff9b2b"), hex_rgb("ffefa3")];
    if "bfg" in lower {
        fire = [hex_rgb("033b07"), hex_rgb("1bb33b"), hex_rgb("7bff7b"), hex_rgb("efffef")];
    } elif "bubble" in lower or "water" in lower {
        fire = [hex_rgb("0b1b2b"), hex_rgb("3b6b9b"), hex_rgb("9bcbff"), hex_rgb("ffffff")];
    }
    for y in range(h) {
        for x in range(w) {
            u = (float(x) + 0.5) / float(w) * 2.0 - 1.0;
            v = (float(y) + 0.5) / float(h) * 2.0 - 1.0;
            d = math.sqrt(u * u + v * v);
            i = y * w + x;
            heat = 0.0;
            if "bubble" in lower {
                heat = max(0.0, 1.0 - abs(d - 0.7) * 6.0);
            } elif "light" in lower or "flash" in lower or "flare" in lower {
                star = max(0.0, 1.0 - min(abs(u), abs(v)) * 8.0) * max(0.0, 1.0 - d);
                heat = max(star, max(0.0, 1.0 - d * 1.6));
            } else {
                radius = 0.35 + 0.65 * phase;
                edge_noise = (noise.v[i] - 0.5) * 0.5;
                heat = max(0.0, (radius - d + edge_noise) / max(0.1, radius)) * (1.0 - phase * 0.7);
                heat = heat * (0.6 + noise.v[i] * 0.8);
            }
            heat = max(0.0, min(1.0, heat));
            if heat > 0.02 {
                made.put(i, along(fire, heat));
                made.a[i] = min(1.0, heat * 2.0);
            }
        }
    }
    return made;
}

impl spr_bytes(header: bytes, frames: list[tuple[int, int, int, int, bytes]]) -> bytes {
    wide = 0;
    tall = 0;
    for (w, h, ox, oy, pixels) in frames {
        wide = max(wide, w);
        tall = max(tall, h);
    }
    made = bytearray(header[:8]);
    made.extend(header[8:16]);
    made.extend(struct.pack("<iii", wide, tall, len(frames)));
    made.extend(header[28:36]);
    for (w, h, ox, oy, pixels) in frames {
        made.extend(struct.pack("<iiiii", 0, -ox, h - oy, w, h));
        made.extend(pixels);
    }
    return bytes(made);
}

impl sp2_bytes(frames: list[tuple[int, int, int, int, str]]) -> bytes {
    made = bytearray(b"IDS2");
    made.extend(struct.pack("<ii", 2, len(frames)));
    for (w, h, x, y, name) in frames {
        made.extend(struct.pack("<iiii", w, h, x, y));
        raw = name.encode("latin-1")[:63];
        made.extend(raw + bytes(64 - len(raw)));
    }
    return bytes(made);
}
