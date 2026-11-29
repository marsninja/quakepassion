impl powerup_shaders(powers: list[str], seconds: float, weapon: bool = False) -> list[str] {
    if "invisibility" in powers {
        return [POWERUP_INVISIBLE];
    }
    shaders = [""];
    shells = POWERUP_WEAPON_SHELLS if weapon else POWERUP_BODY_SHELLS;
    for kind in ["quad", "regen", "battlesuit"] {
        if kind in powers and kind in shells {
            if kind == "regen" and int(seconds * 10.0) % 10 != 1 {
                continue;
            }
            shaders.append(shells[kind]);
        }
    }
    return shaders;
}

impl lerp_tag(model: AnimatedModel, first: int, second: int, blend: float, name: str) -> ModelTag
    | None {
    count = len(model.tags);
    if count == 0 {
        return None;
    }
    a = model.tags[max(0, min(first, count - 1))].tags;
    b = model.tags[max(0, min(second, count - 1))].tags;
    for i in range(min(len(a), len(b))) {
        if a[i].name == name {
            return ModelTag(
                name=name,
                origin=a[i].origin.lerp(b[i].origin, blend),
                axes=[a[i].axes[k].lerp(b[i].axes[k], blend) for k in range(3)],
            );
        }
    }
    return None;
}

impl Placement.on_tag(tag: ModelTag, local: Basis | None = None) -> Placement {
    mount = Basis(forward=tag.axes[0], left=tag.axes[1], up=tag.axes[2]);
    if local is not None {
        mount = Basis(
            forward=mount.apply(local.forward),
            left=mount.apply(local.left),
            up=mount.apply(local.up),
        );
    }
    return Placement(
        origin=self.origin.add(self.basis.apply(tag.origin)),
        basis=Basis(
            forward=self.basis.apply(mount.forward),
            left=self.basis.apply(mount.left),
            up=self.basis.apply(mount.up),
        ),
    );
}

impl GatherModels.begin with World entry {
    visit [here ->:Occupied:->];
}

impl GatherModels.area with Area entry {
    for zone in [here ->:Within:->][?:MapArea] {
        if zone.sealed {
            return;
        }
    }
    inside = [here <-:In:<-];
    here.occupants = len(inside);
    if not inside {
        index_occupancy(here);
    }
    visit inside;
}

impl GatherModels.add_part(draw: ModelDraw, shaders: list[str]) {
    for shader in shaders {
        if not shader {
            self.draws.append(draw);
            continue;
        }
        self.draws.append(
            ModelDraw(
                resource=draw.resource,
                origin=draw.origin,
                yaw=draw.yaw,
                first=draw.first,
                second=draw.second,
                blend=draw.blend,
                basis=draw.basis,
                light_origin=draw.light_origin,
                light=draw.light,
                shader="shader:" + shader,
            ),
        );
    }
}

impl GatherModels.add_rig(rig: PlayerRig, origin: Vec3, powers: list[str] = []) {
    body = powerup_shaders(powers, self.seconds) if powers else [""];
    arms = powerup_shaders(powers, self.seconds, True) if powers else [""];
    links = [edge rig ->:Wears:->];
    models = [rig ->:Wears:->][?:ModelResource];
    lower: ModelResource | None = None;
    upper: ModelResource | None = None;
    head: ModelResource | None = None;
    for i in range(min(len(links), len(models))) {
        role = links[i].role;
        if role == "lower" {
            lower = models[i];
        } elif role == "upper" {
            upper = models[i];
        } elif role == "head" {
            head = models[i];
        }
    }
    if lower is None or upper is None {
        return;
    }
    legs = Placement(origin=origin, basis=quake_basis(rig.legs_angles));
    legs_blend = 1.0 - rig.legs.backlerp;
    torso_blend = 1.0 - rig.torso.backlerp;
    self.add_part(
        ModelDraw(
            resource=lower,
            origin=legs.origin,
            yaw=0.0,
            first=rig.legs.old_frame,
            second=rig.legs.frame,
            blend=legs_blend,
            basis=legs.basis,
            light_origin=origin,
            light=rig.light,
        ),
        body,
    );
    mount = lerp_tag(lower.model, rig.legs.old_frame, rig.legs.frame, legs_blend, "tag_torso");
    if mount is None {
        return;
    }
    torso = legs.on_tag(mount, quake_basis(rig.torso_angles));
    self.add_part(
        ModelDraw(
            resource=upper,
            origin=torso.origin,
            yaw=0.0,
            first=rig.torso.old_frame,
            second=rig.torso.frame,
            blend=torso_blend,
            basis=torso.basis,
            light_origin=origin,
            light=rig.light,
        ),
        body,
    );
    if head is not None {
        neck = lerp_tag(upper.model, rig.torso.old_frame, rig.torso.frame, torso_blend, "tag_head");
        if neck is not None {
            top = torso.on_tag(neck, quake_basis(rig.head_angles));
            self.add_part(
                ModelDraw(
                    resource=head,
                    origin=top.origin,
                    yaw=0.0,
                    first=0,
                    second=0,
                    blend=0.0,
                    basis=top.basis,
                    light_origin=origin,
                    light=rig.light,
                ),
                body,
            );
        }
    }
    kits = [rig ->:Holds:->][?:WeaponKit] if rig.alive else [];
    if not kits {
        return;
    }
    hand = lerp_tag(upper.model, rig.torso.old_frame, rig.torso.frame, torso_blend, "tag_weapon");
    if hand is None {
        return;
    }
    parts = [edge kits[0] ->:KitPart:->];
    pieces = [kits[0] ->:KitPart:->][?:ModelResource];
    gun: ModelResource | None = None;
    barrel: ModelResource | None = None;
    flash: ModelResource | None = None;
    for i in range(min(len(parts), len(pieces))) {
        if parts[i].role == "weapon" {
            gun = pieces[i];
        } elif parts[i].role == "barrel" {
            barrel = pieces[i];
        } elif parts[i].role == "flash" {
            flash = pieces[i];
        }
    }
    if gun is None {
        return;
    }
    held = torso.on_tag(hand);
    self.add_part(
        ModelDraw(
            resource=gun,
            origin=held.origin,
            yaw=0.0,
            first=0,
            second=0,
            blend=0.0,
            basis=held.basis,
            light_origin=origin,
            light=rig.light,
        ),
        arms,
    );
    if barrel is not None {
        spindle = lerp_tag(gun.model, 0, 0, 0.0, "tag_barrel");
        if spindle is not None {
            spun = held.on_tag(spindle, quake_basis(Vec3(z=rig.barrel_roll)));
            self.add_part(
                ModelDraw(
                    resource=barrel,
                    origin=spun.origin,
                    yaw=0.0,
                    first=0,
                    second=0,
                    blend=0.0,
                    basis=spun.basis,
                    light_origin=origin,
                    light=rig.light,
                ),
                arms,
            );
        }
    }
    if flash is not None
        and (rig.clock - rig.flash_time < RIG_FLASH_TIME or (rig.firing and kits[0].continuous))
    {
        muzzle = lerp_tag(gun.model, 0, 0, 0.0, "tag_flash");
        if muzzle is not None {
            lit = held.on_tag(muzzle, quake_basis(Vec3(z=rig.flash_roll)));
            self.draws.append(
                ModelDraw(
                    resource=flash,
                    origin=lit.origin,
                    yaw=0.0,
                    first=0,
                    second=0,
                    blend=0.0,
                    basis=lit.basis,
                    light_origin=origin,
                    light=rig.light,
                    entity_color=PLAYER_COLOR1 if kits[0].key == "railgun" else [],
                ),
            );
        }
    }
}

impl GatherModels.entity with Entity entry {
    for visual in [here ->:HasVisual:->][?:Visual] {
        if not visual.visible {
            continue;
        }
        origin = self.blend.place(here.tick_pose, here.pos).add(visual.offset);
        if isinstance(visual, PlayerRig) {
            powers: list[str] = [];
            if isinstance(here, Actor) {
                powers = [
                    power.kind
                    for power in [here ->:Empowered:->][?:Powerup]
                    if power.remaining != 0.0
                ];
            }
            self.add_rig(visual, origin, powers);
            continue;
        }
        lit_from = here.pos
            if visual.offset.x == 0.0 and visual.offset.y == 0.0 and visual.offset.z == 0.0
            else here.pos.add(visual.offset);
        yaw = self.blend.turn(here.tick_pose, here.pos, here.yaw);
        if visual.spin != 0.0 {
            yaw = math.radians((visual.spin * self.seconds) % 360.0);
        }
        if visual.bob != 0.0 {
            origin = origin.add(
                Vec3(z=visual.bob + math.cos((self.seconds + 1.0) * visual.bob_rate) * visual.bob)
            );
        }
        for resource in [visual ->:UsesModel:->][?:ModelResource] {
            self.draws.append(
                ModelDraw(
                    resource=resource,
                    origin=origin,
                    yaw=yaw,
                    first=visual.first,
                    second=visual.second,
                    blend=visual.blend,
                    pitch=visual.pitch,
                    roll=visual.roll,
                    light_origin=lit_from,
                    light_flags=visual.light_flags,
                    light=visual.light,
                ),
            );
        }
    }
}

impl attach_model(entity: Entity, resource: ModelResource) -> Visual {
    visual = Visual();
    entity +>:HasVisual:+> visual;
    visual +>:UsesModel:+> resource;
    return visual;
}
