impl open_film(name: str, data: bytes) -> Film {
    lowered = name.lower();
    if is_film_recipe(data) {
        return open_generated_film(data);
    }
    if lowered.endswith(".roq") {
        return open_roq(data, lowered.split("/")[-1] in HELD_FILMS);
    }
    return open_cin(data);
}

impl CinematicPlayer.play(name: str, data: bytes, audio: Feedback) {
    self.stop(audio);
    film = open_film(name, data);
    self.name = name;
    self.film = film;
    self.frame = 0;
    self.elapsed = 0.0;
    self.active = True;
    self.armed = False;
    first = self.read(audio);
    if first is None {
        self.active = False;
        return;
    }
    self.width = film.width;
    self.height = film.height;
    self.pic = first.pixels;
    self.stale = True;
    if not film.trails {
        self.elapsed = float(self.frame) / float(film.frame_rate);
    }
}

impl CinematicPlayer.show(name: str, data: bytes, audio: Feedback) {
    self.stop(audio);
    image = parse_pcx(data, name);
    self.name = name;
    self.width = image.width;
    self.height = image.height;
    self.frame = -1;
    self.elapsed = 1000000.0;
    self.pic = image.pixels;
    self.palette = b"";
    self.active = True;
    self.armed = False;
    self.stale = True;
}

impl CinematicPlayer.read(audio: Feedback) -> FilmPicture | None {
    film = self.film;
    if film is None {
        return None;
    }
    found = film.next_picture();
    if found is None {
        return None;
    }
    if found.samples {
        audio.cinematic_samples(
            found.sound_rate, found.sound_width, found.sound_channels, found.samples
        );
    }
    if found.palette != self.palette {
        self.palette = found.palette;
        self.stale = True;
    }
    self.frame = film.frame;
    return found;
}

impl CinematicPlayer.advance(dt: float, paused: bool, audio: Feedback) -> bool {
    film = self.film;
    if not self.active or film is None or self.frame == -1 or self.idle {
        return False;
    }
    rate = float(film.frame_rate);
    if paused {
        self.elapsed = float(self.frame) / rate;
        return False;
    }
    self.elapsed += dt;
    target = int(self.elapsed * rate);
    if target <= self.frame {
        return False;
    }
    if not film.trails {
        while self.frame < target {
            found = self.read(audio);
            if found is None {
                self.idle = film.holds;
                return not film.holds;
            }
            self.pic = found.pixels;
            self.stale = True;
        }
        return False;
    }
    if target > self.frame + 1 {
        self.elapsed = float(self.frame) / rate;
    }
    if self.pending {
        self.pic = self.pending;
        self.stale = True;
    }
    self.pending = b"";
    following = self.read(audio);
    if following is None {
        return True;
    }
    self.pending = following.pixels;
    return False;
}

impl CinematicPlayer.wants_skip(held: bool) -> bool {
    if not held {
        self.armed = True;
        return False;
    }
    film = self.film;
    after = film.skip_after if film is not None else 0.0;
    return self.active and self.armed and self.elapsed > after;
}

impl CinematicPlayer.escape_skips -> bool {
    film = self.film;
    return self.active and film is not None and film.escape_skips;
}

impl CinematicPlayer.draw(width: int, height: int) {
    if not self.active or not self.pic {
        return;
    }
    if self.stale {
        self.upload();
    }
    if self.texture == 0 {
        return;
    }
    rlSetTexture(u32(self.texture));
    rlBegin(i32(7));
    rlColor4ub(u8(255), u8(255), u8(255), u8(255));
    rlTexCoord2f(f32(0.0), f32(0.0));
    rlVertex2f(f32(0.0), f32(0.0));
    rlTexCoord2f(f32(0.0), f32(1.0));
    rlVertex2f(f32(0.0), f32(height));
    rlTexCoord2f(f32(1.0), f32(1.0));
    rlVertex2f(f32(width), f32(height));
    rlTexCoord2f(f32(1.0), f32(0.0));
    rlVertex2f(f32(width), f32(0.0));
    rlEnd();
    rlSetTexture(u32(0));
}

impl CinematicPlayer.upload {
    self.stale = False;
    rgba = cinematic_rgba(self.pic, self.palette) if self.palette else self.pic;
    if len(rgba) != self.width * self.height * 4 {
        return;
    }
    if self.texture != 0
        and self.texture_width == self.width
        and self.texture_height == self.height
    {
        rlUpdateTexture(
            u32(self.texture), i32(0), i32(0), i32(self.width), i32(self.height), i32(7), rgba
        );
        return;
    }
    self.release();
    self.texture = int(rlLoadTexture(rgba, i32(self.width), i32(self.height), i32(7), i32(1)));
    self.texture_width = self.width;
    self.texture_height = self.height;
    if self.texture != 0 {
        rlTextureParameters(u32(self.texture), i32(10241), i32(9729));
        rlTextureParameters(u32(self.texture), i32(10240), i32(9729));
    }
}

impl CinematicPlayer.release {
    if self.texture != 0 {
        rlUnloadTexture(u32(self.texture));
    }
    self.texture = 0;
    self.texture_width = 0;
    self.texture_height = 0;
}

impl CinematicPlayer.stop(audio: Feedback) {
    if self.film is not None {
        audio.end_cinematic();
    }
    self.active = False;
    self.film = None;
    self.idle = False;
    self.pic = b"";
    self.pending = b"";
    self.palette = b"";
    self.name = "";
    self.frame = 0;
    self.elapsed = 0.0;
}

impl CinematicPlayer.close(audio: Feedback) {
    self.stop(audio);
    self.release();
}
