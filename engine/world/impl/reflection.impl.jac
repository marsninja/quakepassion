impl player_body(rig: PlayerRig) -> PlayerBody {
    body = PlayerBody(body=rig);
    body +>:HasVisual:+> rig;
    rig.visible = False;
    return body;
}

impl pose_player_body(
    body: PlayerBody,
    player: Player,
    eye_height: float,
    weapon: str,
    seconds: float,
    hurt: bool = False,
    shots: int = -1,
) {
    rig = body.body;
    body.pos = player.pos.sub(Vec3(z=eye_height));
    body.yaw = player.yaw;
    held = weapon if player.health > 0 else "";
    if held != rig.weapon {
        links = [edge body ->:Carries:->];
        arms = [body ->:Carries:->][?:WeaponKit];
        chosen: WeaponKit | None = None;
        for i in range(min(len(links), len(arms))) {
            if links[i].key == held {
                chosen = arms[i];
            }
        }
        hold_kit(rig, chosen);
    }
    dt = seconds - body.seconds if body.seconds >= 0.0 else 0.0;
    body.seconds = seconds;
    flat = Vec3(x=player.velocity.x, y=player.velocity.y);
    posed = rig spawn PoseRig(
        dt=max(0.0, min(0.25, dt)),
        grounded=player.grounded,
        velocity=player.velocity,
        wish=flat.normalized() if flat.length() > 10.0 else Vec3(),
        yaw=player.yaw,
        pitch=player.pitch,
        water_depth=player.water_depth,
        crouched=player.crouched,
        alive=player.health > 0 or death_pending(player),
        health=player.health,
        hurt=hurt,
        shots=shots,
        gibbed=q3_gibbed(player),
    );
    body.cues.extend([rig_sound(rig, cue) for cue in posed.sounds]);
}

impl follow_body(
    world: World,
    player: Player,
    eye_height: float,
    weapon: str,
    seconds: float,
    hurt: bool = False,
    shots: int = -1,
) -> list[str] {
    bodies = [world ->:HasBody:->][?:PlayerBody];
    if not bodies {
        return [];
    }
    body = bodies[0];
    pose_player_body(body, player, eye_height, weapon, seconds, hurt, shots);
    heard = body.cues;
    body.cues = [];
    return heard;
}

impl show_body(
    world: World,
    player: Player,
    eye_height: float,
    weapon: str,
    seconds: float,
    shown: bool,
    area: Area | None = None,
    shots: int = -1,
) -> PlayerBody | None {
    bodies = [world ->:HasBody:->][?:PlayerBody];
    if not bodies {
        return None;
    }
    body = bodies[0];
    rig = body.body;
    rig.visible = shown and not q3_gibbed(player);
    if not shown {
        return body;
    }
    if area is not None {
        move_to_area(body, area);
    }
    pose_player_body(body, player, eye_height, weapon, seconds, shots=shots);
    return body;
}
