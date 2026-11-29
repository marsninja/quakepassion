impl Preferences.folder -> str {
    if self.home {
        return self.home;
    }
    configured = os.getenv("QP_CONFIG_DIR", "");
    return configured or os.path.expanduser("~");
}

impl Preferences.path -> str {
    return self.folder() + "/.quakepassion-settings.txt";
}

impl Preferences.bindings_path(game: str) -> str {
    return self.folder() + "/.quakepassion-" + game + "-bindings.cfg";
}

impl Preferences.exists -> bool {
    return os.path.exists(self.path());
}

impl Preferences.current -> bool {
    if not self.exists() {
        return False;
    }
    return read_save(self.path()).startswith(SETTINGS_HEADER);
}

impl Preferences.settings_text -> str {
    if not self.exists() {
        return "";
    }
    text = read_save(self.path());
    if text.startswith(SETTINGS_HEADER) {
        return text;
    }
    return legacy_settings(text);
}

impl Preferences.bindings_text(game: str) -> str {
    path = self.bindings_path(game);
    return read_save(path) if os.path.exists(path) else "";
}

impl Preferences.save(lines: list[str]) {
    write_save(
        self.path(),
        SETTINGS_HEADER
            + "\n"
                "// Engine-wide settings; each game's key bindings are in "
                ".quakepassion-<game>-bindings.cfg.\n"
            + "\n".join(lines)
            + "\n",
    );
}

impl Preferences.forget_bindings(game: str) {
    path = self.bindings_path(game);
    if os.path.exists(path) {
        os.remove(path);
    }
}

impl Preferences.save_bindings(game: str, lines: list[str]) {
    write_save(
        self.bindings_path(game),
        "// QuakePassion " + game + " key bindings\n" + "\n".join(lines) + "\n",
    );
}

impl legacy_settings(text: str) -> str {
    data = text.splitlines();
    versions = ["QUAKEPASSION SETTINGS 1", "QUAKEPASSION SETTINGS 2", "QUAKEPASSION SETTINGS 3"];
    if len(data) != 2 or data[0] not in versions {
        raise ValueError("Invalid settings version");
    }
    row = values(data[1], 8 + versions.index(data[0]));
    vertical = max(40.0, min(110.0, row[0]));
    horizontal = math.degrees(2.0 * math.atan(math.tan(math.radians(vertical) * 0.5) / 0.75));
    sensitivity = max(0.00022, min(0.011, row[1])) / math.radians(0.022);
    lines = [
        "seta fov " + legacy_number(horizontal, 10.0),
        "seta sensitivity " + legacy_number(sensitivity, 100.0),
        "seta m_pitch " + ("-0.022" if row[2] != 0.0 else "0.022"),
        "seta qp_flyspeed " + legacy_number(max(60.0, min(1920.0, row[3])), 1.0),
        "seta host_maxfps " + str(max(0, min(1000, int(row[4])))),
        "seta r_novis " + ("0" if row[5] != 0.0 else "1"),
        "seta qp_overlay " + ("1" if row[6] != 0.0 else "0"),
        "seta volume " + legacy_number(max(0.0, min(1.0, row[7])), 100.0),
    ];
    if len(row) >= 9 {
        lines.append("seta qp_god " + ("1" if row[8] != 0.0 else "0"));
    }
    if len(row) >= 10 {
        lines.append("seta skill " + str(max(0, min(4, int(row[9])))));
    }
    return "\n".join(lines) + "\n";
}

impl legacy_number(value: float, scale: float) -> str {
    rounded = float(round(value * scale)) / scale;
    if rounded == float(int(rounded)) {
        return str(int(rounded));
    }
    return str(rounded);
}
