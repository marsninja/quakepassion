impl Speaker.crandom -> float {
    self.random_state = (self.random_state * 48271) % 2147483647;
    return float(self.random_state) / 2147483647.0 * 2.0 - 1.0;
}

impl SpeakerTick.begin with World entry {
    visit [here ->:HasSpeaker:->];
}

impl SpeakerTick.update with Speaker entry {
    if here.activation.killed {
        here.playing = False;
        here.requests = 0;
        return;
    }
    if here.repeat_spread > 0.0 and self.dt > 0.0 {
        here.repeat_clock -= self.dt;
        if here.repeat_clock <= 0.0 {
            here.requests += 1;
            here.repeat_clock = here.repeat_wait + here.repeat_spread * here.crandom();
        }
    }
    if here.activation.pending > 0 {
        if here.looping {
            if here.activation.pending % 2 != 0 {
                here.playing = not here.playing;
            }
        } else {
            here.requests += here.activation.pending;
        }
        here.activation.pending = 0;
    }
}

impl load_speakers(world: World, bsp: Bsp) {
    if bsp.game not in ["q2", "q3"] {
        return;
    }
    for index in range(len(bsp.entities)) {
        fields = bsp.entities[index].fields;
        if fields.get("classname", "") != "target_speaker" {
            continue;
        }
        path = fields.get("noise", "");
        if not path {
            continue;
        }
        flags = atoi(fields.get("spawnflags", "0"));
        q3 = bsp.game == "q3";
        activator = q3 and flags & 8 != 0;
        if path.startswith("*") {
            path = "player/" + ("male/" if bsp.game == "q2" else "sarge/") + path[1:];
            activator = q3;
        }
        if ".wav" not in path.lower() {
            path += ".wav";
        }
        if not path.startswith("sound/") {
            path = "sound/" + path;
        }
        parts = fields.get("origin", "0 0 0").split();
        if len(parts) != 3 {
            raise ValueError("Invalid speaker origin");
        }
        looping = flags & 3 != 0;
        volume = 1.0;
        attenuation = 1.0;
        if not q3 and not looping {
            volume = atof(fields.get("volume", "1"));
            if volume == 0.0 {
                volume = 1.0;
            }
            attenuation = atof(fields.get("attenuation", "1"));
            if attenuation == 0.0 {
                attenuation = 1.0;
            } elif attenuation == -1.0 {
                attenuation = 0.0;
            }
        } elif not q3 {
            attenuation = 3.0;
        }
        delay = atof(fields.get("wait", "0")) if q3 else 0.0;
        spread = atof(fields.get("random", "0")) if q3 else 0.0;
        speaker = Speaker(
            path=path,
            origin=Vec3(x=float(parts[0]), y=float(parts[1]), z=float(parts[2])),
            volume=max(0.0, min(1.0, volume)),
            attenuation=max(0.0, attenuation),
            global_sound=q3 and flags & 4 != 0,
            activator_sound=activator,
            looping=looping,
            playing=flags & 1 != 0,
            activation=Signal(entities=[index]),
            repeat_wait=float(int(delay * 10.0)) / 10.0,
            repeat_spread=float(int(spread * 10.0)) / 10.0,
            random_state=index + 1,
        );
        world +>:HasSpeaker:+> speaker;
        world +>:HasSignal:+> speaker.activation;
    }
}
