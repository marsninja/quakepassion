impl CrashLand.land with Player entry {
    if here.health <= 0 or self.speed <= 0.0 {
        return;
    }
    amount = 0;
    if self.game == "q1" {
        if self.speed <= 300.0 {
            return;
        }
        if self.water_depth > 0 and here.liquid_kind == 1 {
            self.cue = "sound/player/h2ojump.wav";
            return;
        }
        if self.speed > 650.0 {
            amount = 5;
            self.cue = "sound/player/land2.wav";
        } else {
            self.cue = "sound/player/land.wav";
        }
    } elif self.game == "q2" {
        delta = self.speed * self.speed * 0.0001;
        if self.water_depth >= 3 {
            return;
        }
        if self.water_depth == 2 {
            delta *= 0.25;
        } elif self.water_depth == 1 {
            delta *= 0.5;
        }
        if delta < 15.0 {
            return;
        }
        self.kick = min(40.0, delta * 0.5);
        if delta > 30.0 {
            amount = max(1, int((delta - 30.0) * 0.5));
            self.cue = "sound/player/male/fall1.wav"
                if delta >= 55.0
                else "sound/player/male/fall2.wav";
        } else {
            self.cue = "sound/player/land1.wav";
        }
    } elif self.game == "q3" {
        delta = self.speed * self.speed * 0.0001;
        if here.crouched {
            delta *= 2.0;
        }
        if self.water_depth >= 3 {
            return;
        }
        if self.water_depth == 2 {
            delta *= 0.25;
        } elif self.water_depth == 1 {
            delta *= 0.5;
        }
        if delta > 60.0 {
            amount = 10;
            self.drop = 16.0;
            self.cue = "sound/player/sarge/fall1.wav";
        } elif delta > 40.0 {
            amount = 5;
            self.drop = 16.0;
            self.cue = "sound/player/sarge/fall1.wav";
        } elif delta > 7.0 {
            self.drop = 8.0;
            self.cue = "sound/player/land1.wav";
        }
    }
    if amount > 0 {
        result = here spawn Damage(amount=amount, means="fall");
        self.dealt = result.dealt;
    }
}

impl Voice.pick(count: int) -> int {
    self.roll = (self.roll * 48271) % 2147483647;
    return self.roll % count;
}

impl voice_of(player: Player) -> Voice {
    found = [player ->:HasVoice:->][?:Voice];
    if found {
        return found[0];
    }
    voice = Voice(water_depth=player.water_depth, health=player.health);
    player +>:HasVoice:+> voice;
    return voice;
}

impl q3_gibbed(body: Player) -> bool {
    if body.health > 0 {
        return False;
    }
    for fallen in [body ->:HasMortality:->][?:Mortality] {
        return fallen.dead and fallen.gibbed;
    }
    return body.death_overkill >= 40;
}

impl VoiceTick.listen with Player entry {
    voice = voice_of(here);
    voice.pain_wait = max(0.0, voice.pain_wait - self.dt);
    voice.burn_wait = max(0.0, voice.burn_wait - self.dt);
    before = voice.water_depth;
    now = here.water_depth;
    hurt = here.health < voice.health;
    held = voice.air_used;
    voice.air_used = voice.air_used + self.dt if now >= 3 else 0.0;
    if self.game == "q1" {
        self.q1(here, voice, before, now, hurt, held);
    } elif self.game == "q2" {
        self.q2(here, voice, before, now, hurt, held);
    } elif self.game == "q3" {
        if before == 0 and now > 0 {
            self.cues.append("sound/player/watr_in.wav");
        } elif before > 0 and now == 0 {
            self.cues.append("sound/player/watr_out.wav");
        }
        if before < 3 and now >= 3 {
            self.cues.append("sound/player/watr_un.wav");
        }
        if q3_gibbed(here) and not voice.burst {
            self.cues.append("sound/player/gibsplt1.wav");
        }
        voice.burst = q3_gibbed(here);
    }
    if here.health > 0 {
        voice.burst = False;
    }
    voice.water_depth = now;
    voice.health = here.health;
    voice.dead = here.health <= 0;
}

impl VoiceTick.q1(body: Player, voice: Voice, before: int, now: int, hurt: bool, held: float) {
    if body.health > 0 {
        if self.jumped {
            self.cues.append("sound/player/plyrjmp8.wav");
        }
        if before > 0 and now == 0 {
            self.cues.append("sound/misc/outwater.wav");
        } elif before == 0 and now > 0 {
            splash = {
                1: "sound/player/inh2o.wav",
                2: "sound/player/slimbrn2.wav",
                3: "sound/player/inlava.wav",
            };
            self.cues.append(splash.get(body.liquid_kind, "sound/player/inh2o.wav"));
        }
        if before >= 3 and now < 3 {
            if held > 12.0 {
                self.cues.append("sound/player/gasp2.wav");
            } elif held > 3.0 {
                self.cues.append("sound/player/gasp1.wav");
            }
        }
    }
    if body.health <= 0 {
        if not voice.dead {
            if body.death_overkill > 40 {
                if body.death_means == "telefrag" {
                    self.cues.append("sound/player/teledth1.wav");
                } else {
                    self.cues.append(
                        "sound/player/gib.wav" if voice.pick(2) == 0 else "sound/player/udeath.wav"
                    );
                }
            } elif now >= 3 {
                self.cues.append("sound/player/h2odeath.wav");
            } else {
                self.cues.append("sound/player/death" + str(1 + voice.pick(5)) + ".wav");
            }
        }
        return;
    }
    if not hurt {
        return;
    }
    if now >= 3 and body.liquid_kind == 1 {
        self.cues.append("sound/player/drown" + str(1 + voice.pick(2)) + ".wav");
        return;
    }
    if now > 0 and body.liquid_kind in [2, 3] {
        self.cues.append("sound/player/lburn" + str(1 + voice.pick(2)) + ".wav");
        return;
    }
    if voice.pain_wait > 0.0 {
        return;
    }
    voice.pain_wait = 0.5;
    self.cues.append("sound/player/pain" + str(1 + voice.pick(6)) + ".wav");
}

impl VoiceTick.q2(body: Player, voice: Voice, before: int, now: int, hurt: bool, held: float) {
    if body.health > 0 and self.jumped and now == 0 {
        self.cues.append("sound/player/male/jump1.wav");
    }
    if before == 0 and now > 0 {
        self.cues.append(
            "sound/player/lava_in.wav" if body.liquid_kind == 3 else "sound/player/watr_in.wav"
        );
    } elif before > 0 and now == 0 {
        self.cues.append("sound/player/watr_out.wav");
    }
    if before < 3 and now >= 3 {
        self.cues.append("sound/player/watr_un.wav");
    }
    if before >= 3 and now < 3 {
        if held > 12.0 {
            self.cues.append("sound/player/gasp1.wav");
        } elif held > 1.0 {
            self.cues.append("sound/player/gasp2.wav");
        }
    }
    if body.health > 0 and now > 0 and body.liquid_kind == 3 and voice.burn_wait <= 0.0 and hurt {
        voice.burn_wait = 1.0;
        voice.pain_wait = 1.0;
        self.cues.append("sound/player/burn" + str(1 + voice.pick(2)) + ".wav");
        return;
    }
    if body.health <= 0 {
        burst = body.death_overkill > 40;
        if burst and not voice.burst {
            self.cues.append("sound/misc/udeath.wav");
        } elif not voice.dead and not burst {
            self.cues.append("sound/player/male/death" + str(1 + voice.pick(4)) + ".wav");
        }
        voice.burst = burst;
        return;
    }
    if not hurt {
        return;
    }
    if now >= 3 and held > 12.0 {
        self.cues.append(
            "sound/player/drown1.wav"
                if body.health <= 10
                else "sound/player/male/gurp" + str(1 + voice.pick(2)) + ".wav",
        );
        voice.pain_wait = 1.0;
        return;
    }
    if voice.pain_wait > 0.0 or empowered(body, "invulnerability") {
        return;
    }
    voice.pain_wait = 0.7;
    level = 100;
    if body.health < 25 {
        level = 25;
    } elif body.health < 50 {
        level = 50;
    } elif body.health < 75 {
        level = 75;
    }
    self.cues.append("sound/player/male/pain" + str(level) + "_" + str(1 + voice.pick(2)) + ".wav");
}
