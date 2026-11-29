impl Damage.apply with Actor entry {
    if self.amount <= 0 {
        return;
    }
    if here.health <= 0 {
        if isinstance(here, Player) and body_struck(here) {
            here.death_overkill += self.amount;
        }
        return;
    }
    if isinstance(here, Player) and here.god_mode {
        return;
    }
    if not self.bypass_protection {
        shield = effect(here, "invulnerability");
        if shield is not None and shield.remaining > 0.0 {
            self.protected = True;
            shield.count += 1;
            return;
        }
        suit = effect(here, "battlesuit");
        if suit is not None and suit.remaining > 0.0 {
            self.protected = True;
            suit.count += 1;
            if self.means in ["splash", "fall", "environment", "drown"] {
                return;
            }
            self.amount = max(1, self.amount // 2);
        }
    }
    if not self.bypass_armor {
        self.shielded = power_armor_save(here, self.amount, self.source);
        self.amount -= self.shielded;
        if self.amount <= 0 {
            return;
        }
    }
    if not self.bypass_armor {
        ratio = here.armor_ratio;
        if self.energy {
            ratio = energy_protection(ratio);
        }
        self.absorbed = min(
            here.armor, int(math.ceil(float(self.amount) * max(0.0, min(1.0, ratio))))
        );
        here.armor -= self.absorbed;
    }
    attacker = self.attacker;
    here.hurt_by = attacker;
    here.hurt_means = self.means;
    if attacker is not None and attacker is not here {
        attacker.hits_landed += 1;
    }
    self.dealt = min(here.health, self.amount - self.absorbed);
    self.overkill = self.amount - self.absorbed - self.dealt;
    here.health -= self.dealt;
    if isinstance(here, Player) {
        here.damage_blood += self.amount - self.absorbed;
        here.damage_armor += self.absorbed + self.shielded;
        if self.source is not None {
            here.damage_from = self.source;
        }
    }
    self.killed = here.health == 0;
    if self.killed {
        here.killer = self.attacker;
        here.death_means = self.means;
        here.death_overkill = self.overkill;
    }
}

impl energy_protection(normal: float) -> float {
    if normal >= 0.8 {
        return 0.6;
    }
    if normal >= 0.6 {
        return 0.3;
    }
    return 0.0;
}

impl Heal.apply with Actor entry {
    if self.amount <= 0 or here.health <= 0 {
        return;
    }
    limit = here.max_health if self.cap <= 0 else self.cap;
    self.restored = min(self.amount, max(0, limit - here.health));
    here.health += self.restored;
}

impl blast_strength(
    game: str, amount: int, radius: float, distance: float, energy_burst: bool = False
) -> float {
    if amount <= 0 or radius <= 0.0 or distance >= radius {
        return 0.0;
    }
    distance = max(0.0, distance);
    if energy_burst {
        return float(amount) * (1.0 - math.sqrt(distance / radius));
    }
    if game == "q3" {
        return float(amount) * (1.0 - distance / radius);
    }
    return max(0.0, float(amount) - distance * 0.5);
}
