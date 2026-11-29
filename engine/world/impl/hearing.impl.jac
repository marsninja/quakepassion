impl hearing_rule(game: str) -> HearingRule | None {
    return HEARING_RULES.get(game, None);
}

impl SoundReach.begin with World entry {
    bsp = self.level.bsp;
    feet = bsp.leaves[self.level.locate(self.origin)];
    self.origin_cluster = feet.cluster;
    self.origin_area = feet.area;
    self.eye_area = bsp.leaves[self.level.locate(self.eye)].area;
    self.eye_clusters = self.level.view_clusters(self.eye, self.rule.fat);
    visit [here ->:HasSpeaker:->];
    visit [here ->:HasExplosion:->];
    visit [here ->:HasImpactSound:->];
    visit [here ->:HasProjectile:->];
}

impl SoundReach.hears(leaf: int, how: str) -> bool {
    if not how {
        return True;
    }
    return self.framed(leaf) if how == "frame" else self.sent(leaf, how);
}

impl SoundReach.sent(leaf: int, how: str) -> bool {
    if self.origin_cluster < 0 {
        return True;
    }
    source = self.level.bsp.leaves[leaf];
    chart = self.level.area_map;
    if chart is not None and not chart.connected(source.area, self.origin_area) {
        return False;
    }
    return self.level.cluster_reaches(source.cluster, self.origin_cluster, how == "phs");
}

impl SoundReach.framed(leaf: int) -> bool {
    if not self.eye_clusters or max(self.eye_clusters) < 0 {
        return True;
    }
    source = self.level.bsp.leaves[leaf];
    chart = self.level.area_map;
    if chart is not None and not chart.connected(self.eye_area, source.area) {
        return False;
    }
    for cluster in self.eye_clusters {
        if self.level.cluster_reaches(cluster, source.cluster) {
            return True;
        }
    }
    return False;
}

impl SoundReach.speaker with Speaker entry {
    if here.global_sound or here.activator_sound {
        here.audible = True;
        return;
    }
    if not here.looping and here.requests == 0 {
        return;
    }
    if here.leaf < 0 or here.origin.sub(here.leaf_origin).length() > 0.0 {
        here.leaf = self.level.locate(here.origin);
        here.leaf_origin = here.origin.add(Vec3());
    }
    if here.looping {
        here.audible = self.hears(here.leaf, self.rule.loops);
        if not here.audible {
            here.requests = 0;
        }
        return;
    }
    if here.attenuation > 0.0 and not here.no_phs and not self.hears(here.leaf, self.rule.started) {
        here.requests = 0;
    }
}

impl SoundReach.blast with Explosion entry {
    if not here.heard and not self.hears(self.level.locate(here.pos), self.rule.blasts) {
        here.heard = True;
    }
}

impl SoundReach.impact with ImpactSound entry {
    if not here.heard and not self.hears(self.level.locate(here.pos), self.rule.impacts) {
        here.heard = True;
    }
}

impl SoundReach.missile with Projectile entry {
    if not self.hears(self.level.locate(here.pos), self.rule.loops) {
        self.silenced.append(here);
    }
}
