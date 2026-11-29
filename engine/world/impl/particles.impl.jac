impl rail_trail(world: World, start: Vec3, finish: Vec3, kind: str = "rail") {
    if kind == "q2_rail" {
        quake2_rail_trail(particle_field(world), start, finish);
        return;
    }
    life = 0.2;
    if kind == "q3_rail" {
        life = 0.6 + finish.sub(start).length() / 2000.0;
    }
    if len([world ->:HasTrail:->]) < 64 {
        world +>:HasTrail:+> ShotTrail(
            start=start.add(Vec3()), finish=finish, kind=kind, remaining=life, lifetime=life
        );
    }
}

impl beam_trail(world: World, start: Vec3, finish: Vec3, kind: str, width: float = 4.0) {
    if len([world ->:HasTrail:->]) < 64 {
        world +>:HasTrail:+> ShotTrail(
            start=start.add(Vec3()),
            finish=finish,
            kind=kind,
            remaining=0.15,
            lifetime=0.15,
            width=width,
        );
    }
}

impl impact_spray(world: World, origin: Vec3, normal: Vec3, blood: bool = False, weapon: str = "") {
    field = particle_field(world);
    if field.game == "q1" {
        quake_particle_effect(
            field,
            origin,
            normal.scale(4.0) if blood else Vec3(),
            73 if blood else 0,
            8 if blood else 20,
        );
    } elif field.game == "q2" {
        quake2_particle_effect(field, origin, normal, 232 if blood else 0, 60 if blood else 40);
    } elif field.game == "q3" {
        if blood and weapon != "railgun" {
            quake3_bleed(world, origin);
        }
    } else {
        spark_spray(field, origin, normal, 11146255 if blood else 13810065, 8);
    }
}

impl missile_impact_particles(world: World, game: str, effect: str, origin: Vec3, normal: Vec3) {
    field = particle_field(world, game);
    if game == "q1" {
        looks = {
            "q1_nail": (0, 10),
            "q1_supernail": (0, 20),
            "q1_wizspike": (20, 30),
            "q1_knightspike": (226, 20),
            "q1_laser": (0, 20),
        };
        if effect in looks {
            look = looks[effect];
            quake_particle_effect(field, origin, Vec3(), look[0], look[1]);
        }
    } elif game == "q2" and effect in ["q2_bolt", "q2_hyperbolt"] {
        quake2_blaster_particles(field, origin, normal);
    }
}

impl teleport_splash(world: World, origin: Vec3) {
    field = particle_field(world);
    if field.game == "q1" {
        quake_teleport_splash(field, origin);
    } elif field.game == "q2" {
        quake2_teleport_particles(field, origin);
    } elif field.game == "q3" {
        spawn_effect(world, origin);
    } else {
        spark_spray(field, origin, Vec3(z=1.0), 13421772, 24);
    }
}

impl MarkSurfaces.fragments(points: list[Vec3], projection: Vec3) -> list[list[Vec3]] {
    return [points];
}

impl impact_roll(origin: Vec3, salt: float = 0.0) -> float {
    value = math.sin(origin.x * 12.9898 + origin.y * 78.233 + origin.z * 37.719 + salt)
        * 43758.5453;
    return value - math.floor(value);
}

impl impact_mark(
    world: World,
    shader: str,
    origin: Vec3,
    normal: Vec3,
    radius: float,
    color: Vec3 = Vec3(x=1.0, y=1.0, z=1.0),
    alpha_fade: bool = False,
) {
    angle = impact_roll(origin, 3.0) * 2.0 * math.pi;
    facing = normal.normalized();
    fragments = mark_fragments(world, origin, facing, angle, radius);
    if not fragments {
        return;
    }
    marks = [world ->:HasMark:->][?:ImpactMark];
    polys = sum([len(mark.fragments) for mark in marks]);
    while marks and polys + len(fragments) > MAX_MARK_POLYS {
        oldest = marks[0];
        for mark in marks {
            if mark.age > oldest.age {
                oldest = mark;
            }
        }
        polys -= len(oldest.fragments);
        marks.remove(oldest);
        world del --> oldest;
    }
    world +>:HasMark:+> ImpactMark(
        pos=origin.add(Vec3()),
        normal=facing,
        shader=shader,
        radius=radius,
        angle=angle,
        color=color,
        alpha_fade=alpha_fade,
        fragments=fragments,
    );
}

impl mark_fragments(
    world: World, origin: Vec3, facing: Vec3, angle: float, radius: float
) -> list[list[Vec3]] {
    axes = mark_axes(facing, angle);
    square = [
        origin.sub(axes[1].scale(radius)).sub(axes[0].scale(radius)),
        origin.add(axes[1].scale(radius)).sub(axes[0].scale(radius)),
        origin.add(axes[1].scale(radius)).add(axes[0].scale(radius)),
        origin.sub(axes[1].scale(radius)).add(axes[0].scale(radius)),
    ];
    fragments = [square];
    for surfaces in [world ->:HasMarkSurfaces:->][?:MarkSurfaces] {
        fragments = surfaces.fragments(square, facing.scale(-20.0));
    }
    return fragments;
}

impl mark_axes(normal: Vec3, angle: float) -> list[Vec3] {
    helper = Vec3(z=1.0) if abs(normal.z) < 0.9 else Vec3(x=1.0);
    first = normal.cross(helper).normalized();
    second = normal.cross(first).normalized();
    across = first.scale(math.cos(angle)).add(second.scale(math.sin(angle)));
    along = normal.cross(across).normalized();
    return [across, along];
}

impl impact_sound(world: World, origin: Vec3, sound: str) {
    if sound and len([world ->:HasImpactSound:->]) < 16 {
        world +>:HasImpactSound:+> ImpactSound(pos=origin.add(Vec3()), sound=sound);
    }
}

impl ricochet_sound(game: str, weapon: str, roll: float) -> str {
    if game == "q1" {
        if weapon in ["q1_nail", "q1_supernail"] {
            if roll < 0.8 {
                return "sound/weapons/tink1.wav";
            }
            pick = int((roll - 0.8) / 0.2 * 4.0);
            return "sound/weapons/ric"
                + ("1" if pick == 1 else ("2" if pick == 2 else "3"))
                + ".wav";
        }
        return {
            "q1_laser": "sound/enforcer/enfstop.wav",
            "q1_wizspike": "sound/wizard/hit.wav",
            "q1_knightspike": "sound/hknight/hit.wav",
        }.get(weapon, "");
    }
    if game == "q2" {
        if weapon in ["machinegun", "chaingun", "bullet"] {
            pick = int(roll * 16.0);
            return "sound/world/ric" + str(pick) + ".wav" if pick in [1, 2, 3] else "";
        }
        return "sound/weapons/lashit.wav" if weapon in ["q2_bolt", "q2_hyperbolt"] else "";
    }
    if game == "q3" {
        pick = int(roll * 4.0);
        if weapon == "machinegun" {
            return "sound/weapons/machinegun/ric"
                + ("1" if pick == 0 else ("2" if pick == 1 else "3"))
                + ".wav";
        }
        if weapon == "lightning" {
            return "sound/weapons/lightning/lg_hit"
                + ("2" if pick < 2 else ("" if pick == 2 else "3"))
                + ".wav";
        }
        if weapon in ["q3_rocket", "q3_grenade", "q3_bfg"] {
            return "sound/weapons/rocket/rocklx1a.wav";
        }
        if weapon in ["q3_plasma", "railgun"] {
            return "sound/weapons/plasma/plasmx1a.wav";
        }
    }
    return "";
}

impl mark_look(game: str, weapon: str) -> MarkLook {
    if game != "q3" {
        return MarkLook();
    }
    if weapon == "machinegun" {
        return MarkLook(shader="gfx/damage/bullet_mrk", radius=8.0);
    }
    if weapon == "shotgun" {
        return MarkLook(shader="gfx/damage/bullet_mrk", radius=4.0);
    }
    if weapon == "lightning" {
        return MarkLook(shader="gfx/damage/hole_lg_mrk", radius=12.0);
    }
    if weapon in ["q3_rocket", "q3_grenade"] {
        return MarkLook(shader="gfx/damage/burn_med_mrk", radius=64.0);
    }
    if weapon == "q3_bfg" {
        return MarkLook(shader="gfx/damage/burn_med_mrk", radius=32.0);
    }
    if weapon == "q3_plasma" {
        return MarkLook(shader="gfx/damage/plasma_mrk", radius=16.0, alpha_fade=True);
    }
    if weapon == "railgun" {
        return MarkLook(shader="gfx/damage/plasma_mrk", radius=24.0, alpha_fade=True);
    }
    return MarkLook();
}

impl wall_impact(
    world: World,
    game: str,
    weapon: str,
    origin: Vec3,
    normal: Vec3,
    surface: int = 0,
    model: int = 0,
) {
    if surface >= 2 {
        return;
    }
    if game == "q3" {
        quake3_missile_hit_wall(world, weapon, origin, normal, surface == 0 and model <= 0);
        return;
    }
    impact_sound(world, origin, ricochet_sound(game, weapon, impact_roll(origin)));
    missile_impact_particles(world, game, weapon, origin, normal);
}

impl quake3_blast(weapon: str) -> Quake3Blast {
    if weapon in ["machinegun", "shotgun"] {
        return Quake3Blast(kind="q3_bullet_explosion");
    }
    if weapon == "q3_plasma" {
        return Quake3Blast(kind="q3_plasma_explosion");
    }
    if weapon == "railgun" {
        return Quake3Blast(kind="q3_rail_explosion");
    }
    if weapon == "q3_grenade" {
        return Quake3Blast(kind="q3_grenade_explosion", sprite=True, light=300.0);
    }
    if weapon == "q3_rocket" {
        return Quake3Blast(
            kind="q3_rocket_explosion",
            sprite=True,
            duration=1.0,
            light=300.0,
            light_color=Vec3(x=1.0, y=0.75),
        );
    }
    if weapon == "q3_bfg" {
        return Quake3Blast(kind="q3_bfg_explosion", sprite=True);
    }
    return Quake3Blast();
}

impl quake3_local_explosion(
    world: World,
    kind: str,
    origin: Vec3,
    direction: Vec3,
    duration: float,
    skew: bool = True,
    light: float = 0.0,
    light_color: Vec3 = Vec3(),
) {
    blasts = [world ->:HasExplosion:->][?:Explosion];
    if len(blasts) >= QUAKE3_LOCAL_ENTITIES {
        oldest = blasts[0];
        for blast in blasts {
            if blast.lifetime - blast.age < oldest.lifetime - oldest.age {
                oldest = blast;
            }
        }
        world del --> oldest;
    }
    world +>:HasExplosion:+> Explosion(
        pos=origin.add(Vec3()),
        kind=kind,
        lifetime=duration,
        age=float(int(impact_roll(origin, 5.0) * 64.0)) / 1000.0 if skew else 0.0,
        light=light_color,
        light_radius=light,
        direction=direction.normalized(),
        rotation=float(int(impact_roll(origin, 7.0) * 360.0)),
    );
}

impl quake3_missile_hit_wall(
    world: World, weapon: str, origin: Vec3, direction: Vec3, marked: bool = True
) {
    impact_sound(world, origin, ricochet_sound("q3", weapon, impact_roll(origin)));
    blast = quake3_blast(weapon);
    if blast.kind {
        at = origin.add(direction.normalized().scale(16.0)) if blast.sprite else origin;
        quake3_local_explosion(
            world,
            blast.kind,
            at,
            direction,
            blast.duration,
            light=blast.light,
            light_color=blast.light_color,
        );
    }
    look = mark_look("q3", weapon);
    if look.shader and marked {
        impact_mark(
            world,
            look.shader,
            origin,
            direction,
            look.radius,
            RAIL_MARK_COLOR if weapon == "railgun" else Vec3(x=1.0, y=1.0, z=1.0),
            look.alpha_fade,
        );
    }
}

impl quake3_missile_hit_player(
    world: World, weapon: str, origin: Vec3, direction: Vec3, viewer: bool = False
) {
    if not viewer {
        quake3_bleed(world, origin);
    }
    if weapon in ["q3_grenade", "q3_rocket"] {
        quake3_missile_hit_wall(world, weapon, origin, direction);
    }
}

impl quake3_bleed(world: World, origin: Vec3) {
    quake3_local_explosion(world, "q3_blood", origin, Vec3(z=1.0), 0.5, skew=False);
}

impl missile_hit_flesh(
    world: World, game: str, weapon: str, origin: Vec3, direction: Vec3, viewer: bool = False
) {
    if game == "q3" {
        quake3_missile_hit_player(world, weapon, origin, direction, viewer);
    }
}

impl blast_look(kind: str) -> BlastLook {
    if kind == "q1_explosion" {
        return BlastLook(
            lifetime=0.6,
            light=Vec3(x=1.0, y=0.6, z=0.3),
            light_radius=350.0,
            sound="sound/weapons/r_exp3.wav",
            sparks=48,
        );
    }
    if kind == "q2_explosion" {
        return BlastLook(
            lifetime=1.4,
            light=Vec3(x=1.0, y=0.5, z=0.5),
            light_radius=350.0,
            sound="sound/weapons/ROCKLX1A.WAV",
            sparks=32,
        );
    }
    if kind == "q2_grenade_explosion" {
        return BlastLook(
            lifetime=1.8,
            light=Vec3(x=1.0, y=0.5, z=0.5),
            light_radius=350.0,
            sound="sound/weapons/GRENLX1A.WAV",
            sparks=32,
        );
    }
    return BlastLook(lifetime=0.5, sparks=24);
}

impl blast_kind(game: str, effect: str) -> str {
    if game == "q2" {
        if effect == "q2_bfg" {
            return "";
        }
        return "q2_grenade_explosion" if "grenade" in effect else "q2_explosion";
    }
    if game == "q3" {
        return "";
    }
    return "q1_explosion" if game == "q1" else "blast";
}

impl spawn_effect(world: World, origin: Vec3) {
    world +>:HasExplosion:+> Explosion(
        pos=origin.sub(Vec3(z=24.0)), kind=SPAWN_EFFECT_KIND, lifetime=SPAWN_EFFECT_TIME
    );
}

impl explode(world: World, origin: Vec3, kind: str) {
    if not kind {
        return;
    }
    if kind == "q1_lavasplash" {
        quake_lava_splash(particle_field(world), origin);
        return;
    }
    blasts = [world ->:HasExplosion:->];
    if len(blasts) >= 32 {
        return;
    }
    look = blast_look(kind);
    world +>:HasExplosion:+> Explosion(
        pos=origin.add(Vec3()),
        kind=kind,
        lifetime=look.lifetime,
        light=look.light,
        light_radius=look.light_radius,
        sound=look.sound,
        variant=len(blasts) + int(abs(origin.x + origin.y)),
    );
    field = particle_field(world);
    if kind == "q1_explosion" {
        quake_particle_explosion(field, origin);
    } elif kind.startswith("q2_") {
        quake2_explosion_particles(field, origin);
    } elif look.sparks > 0 {
        spark_spray(field, origin, Vec3(z=1.0), 16756800, look.sparks);
    }
}

impl ParticleTick.begin with World entry {
    self.world = here;
    visit [here ->:HasParticles:->];
    visit [here ->:HasTrail:->];
    visit [here ->:HasExplosion:->];
    visit [here ->:HasMark:->];
    visit [here ->:HasImpactSound:->];
}

impl ParticleTick.wear with ImpactMark entry {
    here.age += self.dt;
    if here.age >= MARK_TOTAL_TIME and self.world is not None {
        self.world del --> here;
    }
}

impl ParticleTick.fade_sound with ImpactSound entry {
    here.remaining -= self.dt;
    if here.remaining <= 0.0 and self.world is not None {
        self.world del --> here;
    }
}

impl ParticleTick.burn with Explosion entry {
    here.age += self.dt;
    if here.age >= here.lifetime and self.world is not None {
        self.world del --> here;
    }
}

impl ParticleTick.fade with ShotTrail entry {
    here.remaining -= self.dt;
    here.age += self.dt;
    if here.remaining <= 0.0 and self.world is not None {
        self.world del --> here;
    }
}

impl ParticleTick.advance with ParticleField entry {
    here.clock += self.dt;
    if here.puffs and here.puffs[0].born + here.puffs[0].life < here.clock {
        here.puffs = [puff for puff in here.puffs if puff.born + puff.life >= here.clock];
    }
}
