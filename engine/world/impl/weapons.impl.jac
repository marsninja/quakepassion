impl passion_slot(game: str, slot: int) -> int {
    return PASSION_SLOT_BASE.get(game, 0) + slot;
}

impl owned_kind(rule: WeaponRule) -> str {
    return rule.item or "weapon_" + rule.key;
}

impl switch_frame(rule: ViewWeaponRule, count: int, lowering: bool, elapsed: float) -> int {
    first = rule.lower_first if lowering else rule.raise_first;
    last = rule.lower_last if lowering else rule.raise_last;
    if first < 0 or last < first {
        return -1;
    }
    frame = first + int(max(0.0, elapsed) * rule.switch_rate);
    return max(0, min(count - 1, min(last, frame)));
}

impl grenade_frame(phase: int, clock: float, thrown: float) -> int {
    if phase == 1 {
        return max(1, min(10, 1 + int((1.0 - clock) * 10.0)));
    }
    if phase == 2 {
        return 11;
    }
    if phase == 3 {
        return 12;
    }
    if thrown >= 0.0 and thrown < 0.4 {
        return min(15, 12 + int(thrown * 10.0));
    }
    return -1;
}

impl GunAnimation.ready(rule: ViewWeaponRule, seconds: float) {
    self.frame = rule.idle_first;
    self.previous = rule.idle_first;
    self.stepped_at = seconds;
    self.firing = False;
    self.swing = 0;
}

impl GunAnimation.shot(rule: ViewWeaponRule, seconds: float) {
    self.last_shot = seconds;
    if self.firing and rule.loop_first >= 0 {
        return;
    }
    self.swing = 0;
    if rule.swings {
        self.dice = (self.dice * 48271) % 2147483647;
        self.swing = rule.swings[self.dice % len(rule.swings)];
    }
    self.previous = self.frame;
    self.frame = rule.fire_first + self.swing;
    self.stepped_at = seconds;
    self.firing = True;
}

impl GunAnimation.advance(rule: ViewWeaponRule, seconds: float, held: bool) {
    cycling = held and seconds - self.last_shot <= GUN_FRAME_TIME * 1.5;
    steps = 0;
    while seconds - self.stepped_at >= GUN_FRAME_TIME - 0.000001 and steps < 100 {
        self.stepped_at += GUN_FRAME_TIME;
        self.previous = self.frame;
        self.frame = self.next_frame(rule, cycling);
        steps += 1;
    }
    if steps >= 100 {
        self.stepped_at = seconds;
    }
}

impl GunAnimation.next_frame(rule: ViewWeaponRule, cycling: bool) -> int {
    frame = self.frame;
    if self.firing {
        if rule.loop_first >= 0 {
            if cycling {
                frame += 1;
                return rule.loop_first if frame > rule.loop_last else frame;
            }
            if rule.release_idle or frame == rule.release_skip {
                self.firing = False;
                return rule.idle_first;
            }
        }
        if frame < rule.fire_last + self.swing {
            return frame + 1;
        }
        self.firing = False;
        return rule.idle_first;
    }
    if frame in rule.pause_frames {
        self.dice = (self.dice * 48271) % 2147483647;
        if (self.dice & 15) != 0 {
            return frame;
        }
    }
    if frame >= rule.idle_last or frame < rule.idle_first {
        return rule.idle_first;
    }
    return frame + 1;
}

impl GunAnimation.share(rule: ViewWeaponRule, seconds: float) -> float {
    if not rule.blend_frames {
        return 1.0;
    }
    return max(0.0, min(1.0, (seconds - self.stepped_at) / GUN_FRAME_TIME));
}
