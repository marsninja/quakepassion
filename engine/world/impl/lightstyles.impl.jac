impl letter_scale(letter: str, game: str = "q2") -> float {
    step = max(0, ord(letter) - 97);
    if game == "q1" {
        return float(step * 22) / 256.0;
    }
    return float(step) / 12.0;
}

impl LightStyles.refresh {
    changed = False;
    for (style, pattern) in self.patterns.items() {
        value = letter_scale(pattern[self.frame % len(pattern)], self.game) if pattern else 1.0;
        if style not in self.values or self.values[style] != value {
            self.values[style] = value;
            changed = True;
        }
    }
    if changed {
        self.serial += 1;
    }
}

impl LightStyleTick.begin with World entry {
    visit [here ->:HasLightStyles:->];
}

impl LightStyleTick.play with LightStyles entry {
    here.clock += self.dt;
    flipped = False;
    for lamp in [here ->:Switches:->][?:LightSwitch] {
        if lamp.activation.pending > 0 {
            if lamp.activation.pending % 2 == 1 {
                lamp.on = not lamp.on;
                if lamp.style >= 0 {
                    here.patterns[lamp.style] = "m" if lamp.on else "a";
                    flipped = True;
                }
            }
            lamp.activation.pending = 0;
        }
    }
    for ramp in [here ->:Ramps:->][?:LightRamp] {
        if ramp.activation.pending > 0 {
            ramp.activation.pending = 0;
            if ramp.toggle and ramp.clock >= ramp.speed {
                swap = ramp.first;
                ramp.first = ramp.last;
                ramp.last = swap;
            }
            ramp.clock = 0.0;
        }
        if ramp.clock >= 0.0 {
            ramp.clock = min(ramp.speed, ramp.clock + self.dt);
            share = ramp.clock / ramp.speed if ramp.speed > 0.0 else 1.0;
            letter = int(float(ramp.first) + float(ramp.last - ramp.first) * share + 0.5);
            here.patterns[ramp.style] = chr(97 + max(0, min(25, letter)));
            flipped = True;
        }
    }
    frame = int(here.clock * 10.0);
    if frame != here.frame or flipped {
        here.frame = frame;
        here.refresh();
    }
}

impl load_light_styles(world: World, bsp: Bsp) -> LightStyles | None {
    if bsp.game not in ["q1", "q2", "passion"] {
        return None;
    }
    styles = LightStyles(game=bsp.game);
    for index in range(len(STYLE_PATTERNS)) {
        styles.patterns[index] = STYLE_PATTERNS[index];
    }
    styles.patterns[63] = "a";
    for index in range(len(bsp.entities)) {
        fields = bsp.entities[index].fields;
        if not fields.get("classname", "").startswith("light") or not fields.get("targetname", "") {
            continue;
        }
        style = int(atof(fields.get("style", "0")));
        start_off = atoi(fields.get("spawnflags", "0")) & 1 != 0;
        switchable = style >= 32 and style <= 62;
        lamp = LightSwitch(
            style=style if switchable else -1, on=not start_off, activation=Signal(entities=[index])
        );
        if switchable {
            styles.patterns[style] = "a" if start_off else "m";
        }
        world +>:HasSignal:+> lamp.activation;
        styles +>:Switches:+> lamp;
    }
    for index in range(len(bsp.entities)) {
        fields = bsp.entities[index].fields;
        if fields.get("classname", "") != "target_lightramp" {
            continue;
        }
        message = fields.get("message", "");
        if len(message) != 2 or not message.isalpha() {
            continue;
        }
        target = fields.get("target", "");
        style = -1;
        for other in bsp.entities {
            if other.fields.get("targetname", "") == target
                and other.fields.get("classname", "").startswith("light")
            {
                style = int(atof(other.fields.get("style", "0")));
            }
        }
        if style < 32 {
            continue;
        }
        ramp = LightRamp(
            style=style,
            first=ord(message[0].lower()) - 97,
            last=ord(message[1].lower()) - 97,
            speed=atof(fields.get("speed", "1")),
            toggle=atoi(fields.get("spawnflags", "0")) & 1 != 0,
            activation=Signal(entities=[index]),
        );
        world +>:HasSignal:+> ramp.activation;
        styles +>:Ramps:+> ramp;
    }
    styles.frame = 0;
    styles.refresh();
    world +>:HasLightStyles:+> styles;
    return styles;
}
