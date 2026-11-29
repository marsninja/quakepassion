impl ViewWeapon.upload(game: str, directory: str, rules: list[ViewWeaponRule]) {
    self.close();
    if not rules {
        return;
    }
    catalog = AssetCatalog(game=game, directory=directory);
    try {
        if game == "q3" or len([rule for rule in rules if rule.game == "q3"]) > 0 {
            arena = catalog.source("q3");
            for shader in [POWERUP_INVISIBLE, "powerups/quadWeapon", "powerups/battleWeapon"] {
                stages = arena.pk3.model_stages(shader);
                if stages {
                    shell = ModelRenderer();
                    shell.upload(
                        AnimatedModel(surfaces=[AnimatedSurface(name=shader, stages=stages)]),
                        [stages[0].texture],
                    );
                    self.shells[shader] = shell;
                }
            }
        }
        for rule in rules {
            library = catalog.source(rule.game or game);
            renderer = ModelRenderer();
            asset = ViewAsset(rule=rule, drawing=renderer);
            self.assets[rule.slot] = asset;
            loaded = library.model(rule.model);
            renderer.upload(loaded.model, loaded.skins);
            if rule.hand {
                path = rule.hand;
                if path.lower() not in library.pk3.canonical_names {
                    path = "models/weapons2/shotgun/shotgun_hand.md3";
                }
                asset.hand = library.model(path).model;
                assert asset.hand.tags;
                barrel_path = rule.model[:-4] + "_barrel.md3";
                if barrel_path.lower() in library.pk3.canonical_names {
                    barrel = library.model(barrel_path);
                    asset.barrel.upload(barrel.model, barrel.skins);
                }
                flash_path = rule.model[:-4] + "_flash.md3";
                if flash_path.lower() in library.pk3.canonical_names {
                    flash = library.model(flash_path);
                    asset.flash.upload(flash.model, flash.skins);
                }
            }
        }
    } except Exception {
        self.close();
        raise;
    } finally {
        catalog.close();
    }
}

impl ViewWeapon.draw(
    player: Player,
    state: CombatState,
    seconds: float,
    lighting: Lighting,
    view: ViewPlacement,
    lift: float = 0.0,
) {
    if player.health <= 0 or state.weapon not in self.assets {
        return;
    }
    if self.selected != state.weapon or self.switches != state.switches {
        announced = self.switches != state.switches and self.selected >= 0;
        self.selected = state.weapon;
        self.switches = state.switches;
        self.shots = state.shots;
        self.fired_at = -100.0;
        self.switched_at = seconds;
        self.holstered = state.holstered if announced else -1;
        self.lowering = state.lowering if announced else 0.0;
        self.raising = state.raising if announced else 0.0;
        self.animation.ready(
            self.assets[state.weapon].rule, seconds + self.lowering + self.raising
        );
    }
    rule = self.assets[state.weapon].rule;
    if self.shots != state.shots {
        self.shots = state.shots;
        self.fired_at = seconds;
        self.animation.shot(rule, seconds);
        self.flash_roll = math.sin(seconds * 7919.0) * 10.0;
    }
    firing = seconds - self.fired_at < 0.2;
    delta = max(0.0, seconds - self.barrel_time) * 1000.0;
    spin = self.barrel_angle + delta * 0.9;
    if not self.barrel_spinning {
        coast = min(delta, 1000.0);
        spin = self.barrel_angle + coast * 0.5 * (0.9 + (1000.0 - coast) / 1000.0);
    }
    if self.barrel_spinning != firing {
        self.barrel_time = seconds;
        self.barrel_angle = spin % 360.0;
        self.barrel_spinning = firing;
    }
    since = seconds - self.switched_at;
    shown = state.weapon;
    lowering = since < self.lowering and self.holstered in self.assets;
    if lowering {
        shown = self.holstered;
    }
    raising = not lowering and since < self.lowering + self.raising;
    asset = self.assets[shown];
    frames = len(asset.hand.tags)
        if asset.hand.tags
        else len(asset.drawing.model.surfaces[0].frames);
    self.animation.advance(rule, seconds, state.firing);
    frame = self.animation.frame;
    before = self.animation.previous;
    share = self.animation.share(rule, seconds);
    held = self.assets[shown].rule if shown in self.assets else rule;
    if (held.game or state.game) == "q2" and (held.game_slot or shown) == 11 {
        cooked = grenade_frame(state.grenade_phase, state.grenade_clock, seconds - self.fired_at);
        if cooked >= 0 {
            frame = cooked;
            share = 1.0;
        }
    }
    if lowering or raising {
        turning = switch_frame(
            asset.rule, frames, lowering, since if lowering else since - self.lowering
        );
        if turning >= 0 {
            frame = turning;
            share = 1.0;
        }
    }
    frame = max(0, min(frames - 1, frame));
    before = frame if share >= 1.0 else max(0, min(frames - 1, before));
    basis = model_basis(view.gun_yaw, view.gun_pitch, view.gun_roll);
    origin = view.gun;
    model_frame = frame;
    model_before = before;
    if asset.hand.tags {
        tag = lerp_tag(asset.hand, before, frame, share, "tag_weapon");
        if tag is not None {
            origin = origin.add(basis.apply(tag.origin));
            basis = Basis(
                forward=basis.apply(tag.axes[0]),
                left=basis.apply(tag.axes[1]),
                up=basis.apply(tag.axes[2]),
            );
        }
        model_frame = 0;
        model_before = 0;
    }
    rlDrawRenderBatchActive();
    projection = rlGetMatrixProjection();
    weapon_projection = rlGetMatrixProjection();
    weapon_projection.m2 = f32(0.3 * float(projection.m2) - 0.7 * float(projection.m3));
    weapon_projection.m6 = f32(0.3 * float(projection.m6) - 0.7 * float(projection.m7));
    weapon_projection.m10 = f32(0.3 * float(projection.m10) - 0.7 * float(projection.m11));
    weapon_projection.m14 = f32(0.3 * float(projection.m14) - 0.7 * float(projection.m15));
    if lift > 0.0 {
        shift = 2.0 * lift;
        weapon_projection.m1 = f32(float(projection.m1) + shift * float(projection.m3));
        weapon_projection.m5 = f32(float(projection.m5) + shift * float(projection.m7));
        weapon_projection.m9 = f32(float(projection.m9) + shift * float(projection.m11));
        weapon_projection.m13 = f32(float(projection.m13) + shift * float(projection.m15));
    }
    rlSetMatrixProjection(weapon_projection);
    illumination = lighting.light_model(
        view.eye, math.degrees(view.yaw), MODEL_LIGHT_VIEW, self.light
    );
    railgun = (asset.rule.game or state.game) == "q3" and "railgun" in asset.rule.model;
    gun_color = [1.0, 1.0, 1.0, 1.0];
    recharge = (seconds - self.fired_at) / RAILGUN_REFIRE;
    if railgun and 0.0 <= recharge < 1.0 {
        gun_color = [recharge, 0.0, recharge, 0.0];
    }
    open_model_pass();
    try {
        powers = [
            power.kind
            for power in [player ->:Empowered:->][?:Powerup]
            if power.remaining != 0.0
        ];
        shaders = powerup_shaders(powers, seconds, True);
        for shader in shaders {
            shell = self.shells[shader] if shader in self.shells else None;
            if shader and shell is None {
                continue;
            }
            asset.drawing.draw(
                origin,
                view.gun_yaw,
                first=model_before,
                second=model_frame,
                blend=share,
                eye=view.eye,
                seconds=seconds,
                illumination=illumination,
                basis=basis,
                overlay=shell,
                entity_color=gun_color,
            );
        }
        if asset.barrel.stages and asset.drawing.model.tags {
            for tag in asset.drawing.model.tags[0].tags {
                if tag.name == "tag_barrel" {
                    turned = model_basis(0.0, 0.0, math.radians(spin % 360.0));
                    mount = Basis(forward=tag.axes[0], left=tag.axes[1], up=tag.axes[2]);
                    barrel_basis = Basis(
                        forward=basis.apply(mount.apply(turned.forward)),
                        left=basis.apply(mount.apply(turned.left)),
                        up=basis.apply(mount.apply(turned.up)),
                    );
                    for shader in shaders {
                        shell = self.shells[shader] if shader in self.shells else None;
                        if shader and shell is None {
                            continue;
                        }
                        asset.barrel.draw(
                            origin.add(basis.apply(tag.origin)),
                            view.gun_yaw,
                            eye=view.eye,
                            seconds=seconds,
                            illumination=illumination,
                            basis=barrel_basis,
                            overlay=shell,
                        );
                    }
                    break;
                }
            }
        }
        continuous = (asset.rule.game_slot or shown) in [1, 6]
            and firing
            and not (lowering or raising);
        if asset.flash.stages
            and asset.drawing.model.tags
            and (seconds - self.fired_at < 0.03 or continuous)
        {
            for tag in asset.drawing.model.tags[0].tags {
                if tag.name == "tag_flash" {
                    turned = model_basis(0.0, 0.0, math.radians(self.flash_roll));
                    mount = Basis(forward=tag.axes[0], left=tag.axes[1], up=tag.axes[2]);
                    asset.flash.draw(
                        origin.add(basis.apply(tag.origin)),
                        view.gun_yaw,
                        eye=view.eye,
                        seconds=seconds,
                        basis=Basis(
                            forward=basis.apply(mount.apply(turned.forward)),
                            left=basis.apply(mount.apply(turned.left)),
                            up=basis.apply(mount.apply(turned.up)),
                        ),
                        entity_color=PLAYER_COLOR1 if railgun else MODEL_ENTITY_COLOR,
                    );
                    break;
                }
            }
        }
        rlDrawRenderBatchActive();
    } finally {
        end_model_pass();
        rlSetMatrixProjection(projection);
    }
}

impl ViewWeapon.rule_for(slot: int) -> ViewWeaponRule | None {
    if slot in self.assets {
        return self.assets[slot].rule;
    }
    return None;
}

impl ViewWeapon.close {
    for asset in self.assets.values() {
        asset.drawing.close();
        asset.barrel.close();
        asset.flash.close();
    }
    for shell in self.shells.values() {
        shell.close();
    }
    self.shells = {};
    self.assets = {};
    self.selected = -1;
    self.shots = -1;
}
