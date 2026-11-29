impl StatusHead.random -> float {
    self.random_state = (self.random_state * 48271) % 2147483647;
    return float(self.random_state) / 2147483647.0;
}

impl StatusHead.pose(status: HudStatus) -> HeadPose {
    now = status.clock;
    pose = HeadPose(size=48.0 * 1.25);
    if status.damage_age >= 0.0 and status.damage_age < 0.5 {
        frac = status.damage_age / 0.5;
        pose.size = 48.0 * 1.25 * (1.5 - frac * 0.5);
        stretch = pose.size - 48.0 * 1.25;
        pose.shift = stretch * 0.5 + status.damage_x * stretch * 0.5;
        self.head_start_yaw = 180.0 + status.damage_x * 45.0;
        self.head_end_yaw = 180.0 + 20.0 * math.cos((self.random() * 2.0 - 1.0) * math.pi);
        self.head_end_pitch = 5.0 * math.cos((self.random() * 2.0 - 1.0) * math.pi);
        self.head_start_time = now;
        self.head_end_time = now + 0.1 + self.random() * 2.0;
    } elif now >= self.head_end_time {
        self.head_start_yaw = self.head_end_yaw;
        self.head_start_pitch = self.head_end_pitch;
        self.head_start_time = self.head_end_time;
        self.head_end_time = now + 0.1 + self.random() * 2.0;
        self.head_end_yaw = 180.0 + 20.0 * math.cos((self.random() * 2.0 - 1.0) * math.pi);
        self.head_end_pitch = 5.0 * math.cos((self.random() * 2.0 - 1.0) * math.pi);
    }
    if self.head_start_time > now {
        self.head_start_time = now;
    }
    span = max(0.001, self.head_end_time - self.head_start_time);
    frac = max(0.0, min(1.0, (now - self.head_start_time) / span));
    frac = frac * frac * (3.0 - 2.0 * frac);
    pose.yaw = self.head_start_yaw + (self.head_end_yaw - self.head_start_yaw) * frac;
    pose.pitch = self.head_start_pitch + (self.head_end_pitch - self.head_start_pitch) * frac;
    return pose;
}

impl loading_plaque_place(
    game: str, pic_width: int, pic_height: int, width: int, height: int, scale: float
) -> tuple[float, float] {
    bar = 48.0 * scale if game == "q1" else 0.0;
    return (
        (float(width) - float(pic_width) * scale) * 0.5,
        (float(height) - bar - float(pic_height) * scale) * 0.5,
    );
}

impl layout_tokens(layout: str) -> list[str] {
    tokens: list[str] = [];
    i = 0;
    while i < len(layout) {
        c = layout[i];
        if c in [" ", "\t", "\n", "\r"] {
            i += 1;
            continue;
        }
        word = "";
        if c == "\"" {
            i += 1;
            while i < len(layout) and layout[i] != "\"" {
                word += layout[i];
                i += 1;
            }
            i += 1;
        } else {
            while i < len(layout) and layout[i] not in [" ", "\t", "\n", "\r"] {
                word += layout[i];
                i += 1;
            }
        }
        tokens.append(word);
    }
    return tokens;
}

impl pad_number(value: int, digits: int) -> str {
    text = str(value);
    while len(text) < digits {
        text = " " + text;
    }
    return text;
}

impl HudRenderer.declare(shell: Shell) {
    self.crosshair = shell.register(self.crosshair);
    self.style = shell.register(self.style);
}

impl HudRenderer.corners -> bool {
    return self.style.integer != 0;
}

impl HudRenderer.shows_crosshair(status: HudStatus) -> bool {
    return status.crosshair and self.crosshair.integer > 0;
}

impl HudRenderer.add(name: str, texture: Texture) {
    id = 0;
    width = texture.width;
    height = texture.height;
    if texture.encoded {
        image = LoadImageFromMemory(
            sniffed_extension(texture.extension, texture.encoded),
            texture.encoded,
            i32(len(texture.encoded)),
        );
        if image.data == u64(0) {
            return;
        }
        gpu = LoadTextureFromImage(image);
        UnloadImage(image);
        id = int(gpu.id);
        width = int(gpu.width);
        height = int(gpu.height);
    } elif texture.pixels {
        id = int(
            rlLoadTexture(texture.pixels, i32(texture.width), i32(texture.height), i32(7), i32(1))
        );
    }
    if id == 0 {
        return;
    }
    rlTextureParameters(u32(id), i32(10241), i32(9728));
    rlTextureParameters(u32(id), i32(10240), i32(9728));
    self.pics[name] = HudPic(id=id, width=width, height=height);
}

impl HudRenderer.has_pic(name: str) -> bool {
    return name in self.pics;
}

impl HudRenderer.forget(name: str) {
    if name in self.pics {
        rlUnloadTexture(u32(self.pics[name].id));
        self.pics.pop(name);
    }
}

impl HudRenderer.draw_loading_plaque(width: int, height: int) {
    if "loading" not in self.pics {
        return;
    }
    plaque = self.pics["loading"];
    scale = float(max(1, int(min(float(width) / 320.0, float(height) / 240.0))))
        if self.game == "q1"
        else self.q2_scale(height);
    place = loading_plaque_place(self.game, plaque.width, plaque.height, width, height, scale);
    self.pic("loading", place[0], place[1], scale);
    rlDrawRenderBatchActive();
}

impl HudRenderer.flush {
    rlDrawRenderBatchActive();
}

impl HudRenderer.close {
    for name in self.pics.keys() {
        rlUnloadTexture(u32(self.pics[name].id));
    }
    self.pics = {};
    self.ready = False;
}

impl HudRenderer.blit(
    name: str,
    x: float,
    y: float,
    w: float,
    h: float,
    tint: list[int] = [255, 255, 255, 255],
    u0: float = 0.0,
    v0: float = 0.0,
    u1: float = 1.0,
    v1: float = 1.0,
) {
    if name not in self.pics {
        return;
    }
    pic = self.pics[name];
    rlSetTexture(u32(pic.id));
    rlBegin(i32(7));
    rlColor4ub(u8(tint[0]), u8(tint[1]), u8(tint[2]), u8(tint[3]));
    rlTexCoord2f(f32(u0), f32(v0));
    rlVertex2f(f32(x), f32(y));
    rlTexCoord2f(f32(u0), f32(v1));
    rlVertex2f(f32(x), f32(y + h));
    rlTexCoord2f(f32(u1), f32(v1));
    rlVertex2f(f32(x + w), f32(y + h));
    rlTexCoord2f(f32(u1), f32(v0));
    rlVertex2f(f32(x + w), f32(y));
    rlEnd();
    rlSetTexture(u32(0));
}

impl HudRenderer.pic(
    name: str, x: float, y: float, scale: float, tint: list[int] = [255, 255, 255, 255]
) {
    if name in self.pics {
        p = self.pics[name];
        self.blit(name, x, y, float(p.width) * scale, float(p.height) * scale, tint);
    }
}

impl HudRenderer.view_inset(game: str, width: int, height: int) -> float {
    if not self.ready or game != "q1" or self.corners() {
        return 0.0;
    }
    scale = float(max(1, int(min(float(width) / 320.0, float(height) / 240.0))));
    return 48.0 * scale;
}

impl HudRenderer.draw(status: HudStatus, width: int, height: int) {
    if not self.ready {
        return;
    }
    if status.game == "q1" {
        self.draw_q1(status, width, height);
    } elif status.game == "q2" {
        self.draw_q2(status, width, height);
    } elif status.game == "q3" {
        self.draw_q3(status, width, height);
    }
    self.draw_messages(status, width, height);
    rlDrawRenderBatchActive();
}

impl HudRenderer.chars(
    message: str,
    x: float,
    y: float,
    size: float,
    tint: list[int] = [255, 255, 255, 255],
    high: int = 0,
    tall: float = 0.0,
) {
    height = tall if tall > 0.0 else size;
    for i in range(len(message)) {
        code = (ord(message[i]) & 255) ^ high;
        if code == 32 or code == 160 {
            continue;
        }
        column = float(code % 16) / 16.0;
        row = float(code // 16) / 16.0;
        self.blit(
            "conchars",
            x + float(i) * size,
            y,
            size,
            height,
            tint,
            column,
            row,
            column + 1.0 / 16.0,
            row + 1.0 / 16.0,
        );
    }
}

impl HudRenderer.colored_chars(message: str, x: float, y: float, size: float) {
    palette: list[list[int]] = [
        [0, 0, 0, 255],
        [255, 0, 0, 255],
        [0, 255, 0, 255],
        [255, 255, 0, 255],
        [0, 0, 255, 255],
        [0, 255, 255, 255],
        [255, 0, 255, 255],
        [255, 255, 255, 255],
    ];
    tint = palette[7];
    run = "";
    start = x;
    i = 0;
    while i < len(message) {
        if message[i] == "^" and i + 1 < len(message) and message[i + 1] != "^" {
            self.chars(run, start, y, size, tint);
            start += float(len(run)) * size;
            run = "";
            tint = palette[(ord(message[i + 1]) - ord("0")) & 7];
            i += 2;
            continue;
        }
        run += message[i];
        i += 1;
    }
    self.chars(run, start, y, size, tint);
}

impl HudRenderer.draw_notify(lines: list[str], game: str, width: int, height: int) {
    if not self.has_pic("conchars") {
        return;
    }
    big = game == "q3";
    scale = float(height) / 480.0
        if big
        else float(max(1, int(min(float(width) / 320.0, float(height) / 240.0))));
    size = (16.0 if big else 8.0) * scale;
    y = 0.0;
    for line in lines {
        if big {
            self.colored_chars(line, 4.0 * scale, y, size * 0.5);
        } else {
            self.chars(line, 0.0, y, size);
        }
        y += size * (0.5 if big else 1.0);
    }
}

impl HudRenderer.draw_messages(status: HudStatus, width: int, height: int) {
    if not self.has_pic("conchars") {
        return;
    }
    big = status.game == "q3";
    scale = float(height) / 480.0
        if big
        else float(max(1, int(min(float(width) / 320.0, float(height) / 240.0))));
    size = (16.0 if big else 8.0) * scale;
    self.draw_notify(status.notify, status.game, width, height);
    if status.center {
        lines = status.center.split("\n");
        top = float(height) * (0.30 if big else 0.35);
        for line in lines {
            self.chars(line, (float(width) - float(len(line)) * size) * 0.5, top, size);
            top += size + 2.0 * scale;
        }
    }
    if big and status.ammo_warning > 0 {
        warning = "OUT OF AMMO" if status.ammo_warning == 2 else "LOW AMMO WARNING";
        self.chars(warning, (float(width) - float(len(warning)) * size) * 0.5, 64.0 * scale, size);
    }
}

impl HudRenderer.q1_number(value: int, digits: int, x: float, y: float, scale: float, alt: bool) {
    text = str(value);
    if len(text) > digits {
        text = text[len(text) - digits:];
    }
    x += float(digits - len(text)) * 24.0 * scale;
    prefix = "anum_" if alt else "num_";
    for c in text {
        self.pic(prefix + ("minus" if c == "-" else c), x, y, scale);
        x += 24.0 * scale;
    }
}

impl HudRenderer.q1_char(code: int, x: float, y: float, scale: float) {
    column = float(code % 16) / 16.0;
    row = float(code // 16) / 16.0;
    self.blit(
        "conchars",
        x,
        y,
        8.0 * scale,
        8.0 * scale,
        [255, 255, 255, 255],
        column,
        row,
        column + 1.0 / 16.0,
        row + 1.0 / 16.0,
    );
}

impl HudRenderer.q1_face(status: HudStatus) -> str {
    band = str(5 - min(4, max(0, status.health) // 20));
    if "invisibility" in status.powerups and "invulnerability" in status.powerups {
        return "face_inv2";
    }
    if "quad" in status.powerups {
        return "face_quad";
    }
    if "invisibility" in status.powerups {
        return "face_invis";
    }
    if "invulnerability" in status.powerups {
        return "face_invul2";
    }
    return ("face_p" if status.pain > 0.0 else "face") + band;
}

impl HudRenderer.q1_crosshair(status: HudStatus, width: int, height: int, scale: float) {
    if self.shows_crosshair(status) {
        self.q1_char(
            43, float(width) * 0.5 - 4.0 * scale, float(height) * 0.5 - 5.0 * scale, scale
        );
    }
}

impl HudRenderer.draw_q1_corners(status: HudStatus, width: int, height: int) {
    scale = float(max(1, int(min(float(width) / 320.0, float(height) / 240.0))));
    margin = 8.0 * scale;
    row = float(height) - margin - 24.0 * scale;
    above = row - 28.0 * scale;
    self.pic(self.q1_face(status), margin, row, scale);
    self.q1_number(status.health, 3, margin + 28.0 * scale, row, scale, status.health <= 25);
    if "invulnerability" in status.powerups {
        self.pic("disc", margin, above, scale);
        self.q1_number(666, 3, margin + 28.0 * scale, above, scale, True);
    } elif status.armor > 0 {
        armor = "sb_armor3"
            if status.armor_ratio >= 0.8
            else ("sb_armor2" if status.armor_ratio >= 0.6 else "sb_armor1");
        self.pic(armor, margin, above, scale);
        self.q1_number(status.armor, 3, margin + 28.0 * scale, above, scale, status.armor <= 25);
    }
    right = float(width) - margin;
    ammo_icons: dict[str, str] = {
        "shells": "sb_shells",
        "nails": "sb_nails",
        "rockets": "sb_rocket",
        "cells": "sb_cells",
    };
    if status.ammo_kind in ammo_icons and status.ammo >= 0 {
        self.pic(ammo_icons[status.ammo_kind], right - 24.0 * scale, row, scale);
        self.q1_number(status.ammo, 3, right - 100.0 * scale, row, scale, status.ammo <= 10);
    }
    held = right;
    shelf = row - 20.0 * scale;
    for i in range(4) {
        if status.sigils & (1 << (3 - i)) {
            held -= 8.0 * scale;
            self.pic("sb_sigil" + str(4 - i), held, shelf, scale);
        }
    }
    items = ["quad", "suit", "invulnerability", "invisibility", "key2", "key1"];
    icons = ["sb_quad", "sb_suit", "sb_invuln", "sb_invis", "sb_key2", "sb_key1"];
    for i in range(len(items)) {
        if items[i] in status.keys or items[i] in status.powerups {
            held -= 18.0 * scale;
            self.pic(icons[i], held, shelf, scale);
        }
    }
    self.q1_crosshair(status, width, height, scale);
}

impl HudRenderer.draw_q1(status: HudStatus, width: int, height: int) {
    if self.corners() {
        self.draw_q1_corners(status, width, height);
        return;
    }
    scale = float(max(1, int(min(float(width) / 320.0, float(height) / 240.0))));
    left = (float(width) - 320.0 * scale) * 0.5;
    bar = float(height) - 24.0 * scale;
    inventory = bar - 24.0 * scale;
    self.pic("ibar", left, inventory, scale);
    weapons = ["shotgun", "sshotgun", "nailgun", "snailgun", "rlaunch", "srlaunch", "lightng"];
    keys = [
        "shotgun",
        "supershotgun",
        "nailgun",
        "supernailgun",
        "grenadelauncher",
        "rocketlauncher",
        "lightning",
    ];
    for i in range(len(weapons)) {
        if keys[i] in status.weapons {
            prefix = "inv2_" if keys[i] == status.weapon else "inv_";
            self.pic(
                prefix + weapons[i], left + float(i * 24) * scale, inventory + 8.0 * scale, scale
            );
        }
    }
    ammo_kinds = ["shells", "nails", "rockets", "cells"];
    for i in range(4) {
        count = min(999, status.ammo_counts.get(ammo_kinds[i], 0));
        text = str(count);
        while len(text) < 3 {
            text = " " + text;
        }
        for j in range(3) {
            if text[j] != " " {
                self.q1_char(
                    18 + int(text[j]),
                    left + (float((6 * i + 1) * 8 - 2) + float(j * 8)) * scale,
                    inventory,
                    scale,
                );
            }
        }
    }
    items = ["key1", "key2", "invisibility", "invulnerability", "suit", "quad"];
    icons = ["sb_key1", "sb_key2", "sb_invis", "sb_invuln", "sb_suit", "sb_quad"];
    for i in range(len(items)) {
        if items[i] in status.keys or items[i] in status.powerups {
            self.pic(icons[i], left + float(192 + i * 16) * scale, inventory + 8.0 * scale, scale);
        }
    }
    for i in range(4) {
        if status.sigils & (1 << i) {
            self.pic(
                "sb_sigil" + str(i + 1),
                left + float(320 - 32 + i * 8) * scale,
                inventory + 8.0 * scale,
                scale,
            );
        }
    }
    self.pic("sbar", left, bar, scale);
    if "invulnerability" in status.powerups {
        self.q1_number(666, 3, left + 24.0 * scale, bar, scale, True);
        self.pic("disc", left, bar, scale);
    } elif status.armor > 0 {
        self.q1_number(status.armor, 3, left + 24.0 * scale, bar, scale, status.armor <= 25);
        armor = "sb_armor3"
            if status.armor_ratio >= 0.8
            else ("sb_armor2" if status.armor_ratio >= 0.6 else "sb_armor1");
        self.pic(armor, left, bar, scale);
    }
    self.pic(self.q1_face(status), left + 112.0 * scale, bar, scale);
    self.q1_number(status.health, 3, left + 136.0 * scale, bar, scale, status.health <= 25);
    ammo_icons: dict[str, str] = {
        "shells": "sb_shells",
        "nails": "sb_nails",
        "rockets": "sb_rocket",
        "cells": "sb_cells",
    };
    if status.ammo_kind in ammo_icons {
        self.pic(ammo_icons[status.ammo_kind], left + 224.0 * scale, bar, scale);
    }
    if status.ammo >= 0 {
        self.q1_number(status.ammo, 3, left + 248.0 * scale, bar, scale, status.ammo <= 10);
    }
    self.q1_crosshair(status, width, height, scale);
}

impl HudRenderer.q1_text(text: str, x: float, y: float, scale: float) {
    for c in text {
        if c != " " {
            self.q1_char(ord(c) & 255, x, y, scale);
        }
        x += 8.0 * scale;
    }
}

impl HudRenderer.draw_q1_scores(
    kills: int,
    total: int,
    secrets: int,
    total_secrets: int,
    seconds: int,
    title: str,
    width: int,
    height: int,
) {
    if not self.ready or self.game != "q1" {
        return;
    }
    scale = float(max(1, int(min(float(width) / 320.0, float(height) / 240.0))));
    left = (float(width) - 320.0 * scale) * 0.5;
    bar = float(height) - 24.0 * scale;
    self.pic("scorebar", left, bar, scale);
    self.q1_text(
        "Monsters:" + pad_number(kills, 3) + " /" + pad_number(total, 3),
        left + 8.0 * scale,
        bar + 4.0 * scale,
        scale,
    );
    self.q1_text(
        "Secrets :" + pad_number(secrets, 3) + " /" + pad_number(total_secrets, 3),
        left + 8.0 * scale,
        bar + 12.0 * scale,
        scale,
    );
    self.q1_text(
        "Time :"
            + pad_number(seconds // 60, 3)
            + ":"
            + str((seconds % 60) // 10)
            + str(seconds % 10),
        left + 184.0 * scale,
        bar + 4.0 * scale,
        scale,
    );
    self.q1_text(
        title, left + (232.0 - float(len(title)) * 4.0) * scale, bar + 12.0 * scale, scale
    );
    rlDrawRenderBatchActive();
}

impl HudRenderer.draw_q1_intermission(
    seconds: int, secrets: int, total_secrets: int, kills: int, total: int, width: int, height: int
) {
    if not self.ready or self.game != "q1" {
        return;
    }
    scale = float(max(1, int(min(float(width) / 320.0, float(height) / 200.0))));
    left = (float(width) - 320.0 * scale) * 0.5;
    top = (float(height) - 200.0 * scale) * 0.5;
    self.pic("complete", left + 64.0 * scale, top + 24.0 * scale, scale);
    self.pic("inter", left, top + 56.0 * scale, scale);
    self.q1_number(seconds // 60, 3, left + 160.0 * scale, top + 64.0 * scale, scale, False);
    self.pic("num_colon", left + 234.0 * scale, top + 64.0 * scale, scale);
    self.pic("num_" + str((seconds % 60) // 10), left + 246.0 * scale, top + 64.0 * scale, scale);
    self.pic("num_" + str(seconds % 10), left + 266.0 * scale, top + 64.0 * scale, scale);
    self.q1_number(secrets, 3, left + 160.0 * scale, top + 104.0 * scale, scale, False);
    self.pic("num_slash", left + 232.0 * scale, top + 104.0 * scale, scale);
    self.q1_number(total_secrets, 3, left + 240.0 * scale, top + 104.0 * scale, scale, False);
    self.q1_number(kills, 3, left + 160.0 * scale, top + 144.0 * scale, scale, False);
    self.pic("num_slash", left + 232.0 * scale, top + 144.0 * scale, scale);
    self.q1_number(total, 3, left + 240.0 * scale, top + 144.0 * scale, scale, False);
    rlDrawRenderBatchActive();
}

impl HudRenderer.q2_field(value: int, digits: int, x: float, y: float, scale: float, alt: bool) {
    text = str(value);
    if len(text) > digits {
        text = text[len(text) - digits:];
    }
    x += (2.0 + 16.0 * float(digits - len(text))) * scale;
    prefix = "anum_" if alt else "num_";
    for c in text {
        self.pic(prefix + ("minus" if c == "-" else c), x, y, scale);
        x += 16.0 * scale;
    }
}

impl HudRenderer.q2_scale(height: int) -> float {
    return float(max(1, int(float(height) / 360.0)));
}

impl HudRenderer.draw_layout(layout: str, width: int, height: int) {
    if not self.ready {
        return;
    }
    scale = self.q2_scale(height);
    x = 0.0;
    y = 0.0;
    tokens = layout_tokens(layout);
    i = 0;
    while i < len(tokens) {
        token = tokens[i];
        argument = tokens[i + 1] if i + 1 < len(tokens) else "";
        i += 2;
        if token == "xl" {
            x = float(int(argument)) * scale;
        } elif token == "xr" {
            x = float(width) + float(int(argument)) * scale;
        } elif token == "xv" {
            x = float(width) * 0.5 + float(int(argument) - 160) * scale;
        } elif token == "yt" {
            y = float(int(argument)) * scale;
        } elif token == "yb" {
            y = float(height) + float(int(argument)) * scale;
        } elif token == "yv" {
            y = float(height) * 0.5 + float(int(argument) - 120) * scale;
        } elif token == "picn" {
            self.pic(argument, x, y, scale);
        } elif token in ["string", "string2"] {
            self.chars(argument, x, y, 8.0 * scale, high=128 if token == "string2" else 0);
        } elif token in ["cstring", "cstring2"] {
            self.hud_string(argument, x, y, scale, 128 if token == "cstring2" else 0);
        } else {
            i -= 1;
        }
    }
    rlDrawRenderBatchActive();
}

impl HudRenderer.hud_string(text: str, x: float, y: float, scale: float, high: int) {
    for line in text.split("\n") {
        left = x + float((320 - len(line) * 8) // 2) * scale;
        self.chars(line, left, y, 8.0 * scale, high=high);
        y += 8.0 * scale;
    }
}

impl HudRenderer.draw_q2_inventory(
    rows: list[InventoryRow], clock: float, width: int, height: int
) {
    if not self.ready or self.game != "q2" {
        return;
    }
    scale = self.q2_scale(height);
    x = float(width) * 0.5 - 128.0 * scale;
    y = float(height) * 0.5 - 120.0 * scale;
    self.pic("inventory", x, y + 8.0 * scale, scale);
    y += 24.0 * scale;
    x += 24.0 * scale;
    size = 8.0 * scale;
    self.chars("hotkey ### item", x, y, size);
    self.chars("------ --- ----", x, y + size, size);
    y += 2.0 * size;
    selected = 0;
    for i in range(len(rows)) {
        if rows[i].selected {
            selected = i;
        }
    }
    top = selected - 8;
    if len(rows) - top < 17 {
        top = len(rows) - 17;
    }
    top = max(0, top);
    for i in range(top, min(len(rows), top + 17)) {
        row = rows[i];
        bind = row.bind;
        while len(bind) < 6 {
            bind = " " + bind;
        }
        line = bind + " " + pad_number(row.count, 3) + " " + row.name;
        if row.selected {
            if int(clock * 10.0) & 1 {
                self.chars(chr(15), x - size, y, size);
            }
            self.chars(line, x, y, size);
        } else {
            self.chars(line, x, y, size, high=128);
        }
        y += size;
    }
    rlDrawRenderBatchActive();
}

impl HudRenderer.draw_q2(status: HudStatus, width: int, height: int) {
    scale = self.q2_scale(height);
    left = float(width) * 0.5 - 160.0 * scale;
    low = float(height) - 24.0 * scale;
    blink = int(status.clock * 5.0) % 2 == 1;
    if status.flashes & 1 {
        self.pic("field_3", left, low, scale);
    }
    self.q2_field(status.health, 3, left, low, scale, status.health <= 25 and blink);
    self.pic("i_health", left + 50.0 * scale, low, scale);
    ammo_icons: dict[str, str] = {
        "shells": "a_shells",
        "bullets": "a_bullets",
        "grenades": "a_grenades",
        "rockets": "a_rockets",
        "cells": "a_cells",
        "slugs": "a_slugs",
    };
    if status.ammo >= 0 and status.ammo_kind in ammo_icons {
        self.q2_field(status.ammo, 3, left + 100.0 * scale, low, scale, status.ammo <= 5 and blink);
        self.pic(ammo_icons[status.ammo_kind], left + 150.0 * scale, low, scale);
    }
    if status.armor > 0 {
        if status.flashes & 2 {
            self.pic("field_3", left + 200.0 * scale, low, scale);
        }
        self.q2_field(status.armor, 3, left + 200.0 * scale, low, scale, False);
        armor = "i_bodyarmor"
            if status.armor_ratio >= 0.8
            else ("i_combatarmor" if status.armor_ratio >= 0.6 else "i_jacketarmor");
        if status.armor_icon {
            armor = status.armor_icon;
        }
        self.pic(armor, left + 250.0 * scale, low, scale);
    }
    if status.selected_icon {
        self.pic(status.selected_icon, left + 296.0 * scale, low, scale);
    }
    if status.pickup_icon and status.pickup_fade > 0.0 {
        self.pic(status.pickup_icon, left, float(height) - 50.0 * scale, scale);
        if status.pickup_name and self.has_pic("conchars") {
            self.chars(
                status.pickup_name, left + 26.0 * scale, float(height) - 42.0 * scale, 8.0 * scale
            );
        }
    }
    if status.help_unread and int(status.clock * 10.0) & 8 {
        self.pic("i_help", left + 148.0 * scale, float(height) - 50.0 * scale, scale);
    } elif status.weapon and self.has_pic("w_" + status.weapon) {
        self.pic("w_" + status.weapon, left + 148.0 * scale, float(height) - 50.0 * scale, scale);
    }
    timers: dict[str, str] = {
        "quad": "p_quad",
        "invulnerability": "p_invulnerability",
        "suit": "p_envirosuit",
        "breather": "p_rebreather",
    };
    for power in status.powerups {
        if power in timers and status.powerup_time > 0.0 {
            self.q2_field(
                int(status.powerup_time),
                2,
                left + 262.0 * scale,
                float(height) - 50.0 * scale,
                scale,
                False,
            );
            self.pic(timers[power], left + 296.0 * scale, float(height) - 50.0 * scale, scale);
            break;
        }
    }
    if self.shows_crosshair(status) and self.has_pic("ch1") {
        p = self.pics["ch1"];
        self.pic(
            "ch1",
            float(width) * 0.5 - float(p.width) * scale * 0.5,
            float(height) * 0.5 - float(p.height) * scale * 0.5,
            scale,
        );
    }
}

impl HudRenderer.q3_field(
    value: int, digits: int, x: float, y: float, scale: float, tint: list[int]
) {
    text = str(value);
    if len(text) > digits {
        text = text[len(text) - digits:];
    }
    names = ["zero", "one", "two", "three", "four", "five", "six", "seven", "eight", "nine"];
    x += (2.0 + 32.0 * float(digits - len(text))) * scale;
    for c in text {
        name = "minus" if c == "-" else names[int(c)];
        self.blit(name, x, y, 32.0 * scale, 48.0 * scale, tint);
        x += 32.0 * scale;
    }
}

impl HudRenderer.draw_q3(status: HudStatus, width: int, height: int) {
    scale = float(height) / 480.0;
    left = (float(width) - 640.0 * scale) * 0.5;
    y = float(height) - 48.0 * scale;
    normal = [255, 176, 0, 255];
    low = [255, 51, 51, 255];
    grey = [128, 128, 128, 255];
    white = [255, 255, 255, 255];
    if status.ammo >= 0 {
        self.q3_field(status.ammo, 3, left, y, scale, grey if status.firing else normal);
        icon = "ammo_" + status.weapon;
        if self.has_pic(icon) and not self.three_d {
            self.blit(icon, left + 100.0 * scale, y, 48.0 * scale, 48.0 * scale);
        }
    }
    tint = white
        if status.health > 100
        else (
            normal if status.health > 25 else (low if int(status.clock * 4.0) % 2 == 0 else normal)
        );
    self.q3_field(status.health, 3, left + 185.0 * scale, y, scale, tint);
    if self.has_pic("head") and not self.three_d {
        self.blit("head", left + 285.0 * scale, y, 48.0 * scale, 48.0 * scale);
    }
    if status.armor > 0 {
        self.q3_field(
            status.armor, 3, left + 370.0 * scale, y, scale, white if status.armor > 100 else normal
        );
        if not self.three_d {
            self.blit("armor", left + 470.0 * scale, y, 48.0 * scale, 48.0 * scale);
        }
    }
    if status.pickup_icon and status.pickup_fade > 0.0 and self.has_pic(status.pickup_icon) {
        fade = [255, 255, 255, int(255.0 * min(1.0, status.pickup_fade))];
        top = float(height) - 96.0 * scale;
        self.blit(status.pickup_icon, left + 8.0 * scale, top, 48.0 * scale, 48.0 * scale, fade);
        if status.pickup_name and self.has_pic("conchars") {
            self.chars(
                status.pickup_name, left + 64.0 * scale, top + 17.0 * scale, 14.0 * scale, fade
            );
        }
    }
    if self.shows_crosshair(status) and self.has_pic("crosshair") {
        size = 24.0 * scale;
        self.blit(
            "crosshair",
            float(width) * 0.5 - size * 0.5,
            float(height) * 0.5 - size * 0.5,
            size,
            size,
        );
    }
}
