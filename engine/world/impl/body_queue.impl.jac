impl load_no_drop(world: World, bsp: Bsp) {
    if bsp.game != "q3" or not bsp.models {
        return;
    }
    space = NoDropSpace();
    for index in bsp.models[0].brushes {
        brush = bsp.brushes[index];
        if brush.contents & CONTENTS_NODROP == 0 or not brush.planes {
            continue;
        }
        normals: list[Vec3] = [];
        distances: list[float] = [];
        for plane in brush.planes {
            normals.append(bsp.planes[plane].normal);
            distances.append(bsp.planes[plane].distance);
        }
        space.volume.add_brush(normals, distances, Vec3(), Vec3(), Vec3());
    }
    if space.volume.hulls {
        space.volume.reindex();
        world +>:HasNoDrop:+> space;
    }
}

impl in_no_drop(world: World, point: Vec3) -> bool {
    for space in [world ->:HasNoDrop:->][?:NoDropSpace] {
        if space.volume.trace(point, point).start_solid {
            return True;
        }
    }
    return False;
}

impl copy_lerp_frame(frame: LerpFrame) -> LerpFrame {
    return LerpFrame(
        animation=frame.animation,
        toggle=frame.toggle,
        old_frame=frame.old_frame,
        frame=frame.frame,
        old_time=frame.old_time,
        frame_time=frame.frame_time,
        start_time=frame.start_time,
        backlerp=frame.backlerp,
        yaw=frame.yaw,
        yawing=frame.yawing,
        pitch=frame.pitch,
        pitching=frame.pitching,
    );
}

impl leave_corpse(
    world: World,
    actor: Entity,
    rig: PlayerRig,
    remains: int = 0,
    gibs: GibRule | None = None,
    burst_sound: Speaker | None = None,
    eye_height: float = 26.0,
) -> Corpse | None {
    if not rig.visible or rig.alive {
        return None;
    }
    areas = [actor ->:In:->][?:Area];
    if not areas {
        return None;
    }
    if in_no_drop(world, actor.pos.sub(Vec3(z=eye_height))) {
        return None;
    }
    copy = PlayerRig(
        offset=rig.offset.add(Vec3()),
        clips=rig.clips,
        clock=rig.clock,
        legs=copy_lerp_frame(rig.legs),
        torso=copy_lerp_frame(rig.torso),
        legs_angles=rig.legs_angles.add(Vec3()),
        torso_angles=rig.torso_angles.add(Vec3()),
        head_angles=rig.head_angles.add(Vec3()),
        legs_anim=rig.legs_anim,
        legs_toggle=rig.legs_toggle,
        torso_anim=rig.torso_anim,
        torso_toggle=rig.torso_toggle,
        alive=False,
        character=rig.character,
        voice=rig.voice,
        footsteps=rig.footsteps,
        head_offset=rig.head_offset,
        fixed_legs=rig.fixed_legs,
        fixed_torso=rig.fixed_torso,
    );
    links = [edge rig ->:Wears:->];
    parts = [rig ->:Wears:->][?:ModelResource];
    for i in range(min(len(links), len(parts))) {
        copy +>:Wears(role=links[i].role):+> parts[i];
    }
    bodies = [world ->:HasCorpse:->][?:Corpse];
    newest = 0;
    for body in bodies {
        newest = max(newest, body.order + 1);
    }
    if len(bodies) >= BODY_QUEUE_SIZE {
        oldest = bodies[0];
        for body in bodies {
            if body.order < oldest.order {
                oldest = body;
            }
        }
        remove_corpse(world, oldest);
    }
    corpse = Corpse(
        pos=actor.pos.add(Vec3()),
        yaw=actor.yaw,
        body=copy,
        order=newest,
        eye_height=eye_height,
        remains=remains,
        seed=newest * 7919 + 1,
        burst_sound=burst_sound,
    );
    if gibs is not None and not gibs_at(gibs, remains) {
        corpse.gibs = gibs;
        cuts = [edge actor ->:GibsInto:->];
        pieces = [actor ->:GibsInto:->][?:ModelResource];
        for i in range(min(len(cuts), len(pieces))) {
            corpse +>:GibsInto(count=cuts[i].count, head=cuts[i].head):+> pieces[i];
        }
    }
    corpse +>:HasVisual:+> copy;
    move_to_area(corpse, areas[0]);
    world +>:HasCorpse:+> corpse;
    return corpse;
}

impl remove_corpse(world: World, corpse: Corpse) {
    corpse.body.visible = False;
    for link in [edge corpse ->:In:->] {
        del link;
    }
    world del ->:HasCorpse:-> corpse;
}

impl damage_corpse(world: World, corpse: Corpse, amount: int) -> bool {
    rule = corpse.gibs;
    if rule is None or amount <= 0 {
        return False;
    }
    corpse.remains -= amount;
    if not gibs_at(rule, corpse.remains) {
        return False;
    }
    throw_gibs(
        world, corpse, rule, corpse.pos.sub(Vec3(z=corpse.eye_height)), -corpse.remains, corpse.seed
    );
    speaker = corpse.burst_sound;
    if speaker is not None {
        speaker.origin = corpse.pos.add(Vec3());
        speaker.requests += 1;
    }
    corpse.gibs = None;
    remove_corpse(world, corpse);
    return True;
}

impl shootable(corpse: Corpse) -> bool {
    return corpse.gibs is not None and corpse.body.visible;
}

impl CorpseTick.begin with World entry {
    self.world = here;
    visit [here ->:HasCorpse:->];
}

impl CorpseTick.settle with Corpse entry {
    here.age += self.dt;
    here.body spawn PoseRig(dt=self.dt, alive=False, yaw=here.yaw);
    if here.age > 5.0 {
        here.pos = here.pos.sub(Vec3(z=10.0 * self.dt));
    }
    world = self.world;
    if here.age > 6.5 and world is not None {
        remove_corpse(world, here);
    }
}
