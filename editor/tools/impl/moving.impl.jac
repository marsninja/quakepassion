impl MovingPictures.commands -> list[tuple[str, str, str]] {
    return [
        (
            "ed_animate",
            "ed_animate [on|off]",
            "play the materials that move in the browser: a row of frames at its game's pace, and "
            "liquids warping",
        ),
    ];
}

impl MovingPictures.little(host: dyn ToolHost, material: str) -> Texture | None {
    if material in self.small {
        return self.small[material];
    }
    whole = host.picture(material);
    if whole is None {
        return None;
    }
    made = small_picture(whole, 64);
    self.small[material] = made;
    return made;
}

impl MovingPictures.still(host: dyn ToolHost) {
    for material in self.changed {
        plain = self.little(host, material);
        if plain is not None {
            host.show_picture(material, plain.width, plain.height, plain.rgba);
        }
    }
    self.changed = [];
}

impl MovingPictures.command(host: dyn ToolHost, scene: Scene, args: list[str]) -> bool {
    if args[0] != "ed_animate" {
        return False;
    }
    word = args[1] if len(args) > 1 else "";
    if word not in ["", "on", "off"] {
        host.say("ed_animate [on|off]");
        return True;
    }
    self.playing = word == "on" or (not word and not self.playing);
    self.since = 1.0;
    if not self.playing {
        self.still(host);
        self.moving_now = 0;
        self.warping_now = 0;
    }
    host.say(
        "Materials that move are played in the browser: rows of frames, and liquids warping"
            if self.playing
            else "Materials are shown still",
    );
    return True;
}

impl MovingPictures.tick(host: dyn ToolHost, dt: float) {
    if not self.playing {
        return;
    }
    self.clock += dt;
    self.since += dt;
    if self.since < 0.1 {
        return;
    }
    self.since = 0.0;
    self.turns += 1;
    moving = 0;
    waves = 0;
    learned = 0;
    for material in host.materials_shown() {
        if material not in self.rows {
            if learned >= 24 {
                continue;
            }
            learned += 1;
            self.rows[material] = host.frames_of(material);
            self.warping[material] = host.warps(material);
        }
        row = self.rows[material];
        shown: Texture | None = None;
        if self.warping[material] {
            plain = self.little(host, material);
            if plain is not None {
                shown = Texture(
                    name=material,
                    width=plain.width,
                    height=plain.height,
                    rgba=warped(plain.rgba, plain.width, plain.height, self.clock),
                );
                waves += 1;
            }
        } elif len(row) > 1 {
            lead = row.index(material) if material in row else 0;
            shown = self.little(
                host, row[frame_now(len(row), self.clock, frames_rate(material), lead)]
            );
            moving += 1;
        }
        if shown is not None {
            host.show_picture(material, shown.width, shown.height, shown.rgba);
            if material not in self.changed {
                self.changed.append(material);
            }
        }
    }
    self.moving_now = moving;
    self.warping_now = waves;
}

impl MovingPictures.draw_through(host: dyn ToolHost, scene: Scene) {}

impl MovingPictures.dump_lines(host: dyn ToolHost, scene: Scene) -> list[str] {
    if not self.playing {
        return [];
    }
    return [
        "studio: moving on=1 rows=" + str(self.moving_now) + " warping=" + str(self.warping_now),
    ];
}

impl MovingPictures.settings_lines(host: dyn ToolHost) -> list[str] {
    return [];
}
