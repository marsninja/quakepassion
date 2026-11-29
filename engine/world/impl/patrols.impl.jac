impl touches_corner(enemy: Opponent, corner: TrackPoint) -> bool {
    origin = enemy.pos.sub(Vec3(z=enemy.eye_height));
    gap = corner.origin.sub(origin);
    reach = enemy.rule.width + 8.0;
    return abs(gap.x) < reach and abs(gap.y) < reach and gap.z > -32.0 and gap.z < 48.0;
}

impl pass_corner(enemy: Opponent, corner: TrackPoint) -> TrackPoint | None {
    if enemy.game == "q2" {
        corner.activation spawn Fire();
        if corner.hold_time > 0.0 {
            enemy.patrol_wait = corner.hold_time;
        }
    }
    following = [corner ->:TrackNext:->][?:TrackPoint];
    if following {
        return following[0];
    }
    return None;
}

impl PatrolTick.begin with World entry {
    visit [here ->:HasOpponent:->];
}

impl PatrolTick.walk with Opponent entry {
    here.patrol_goal = None;
    here.holding = False;
    if here.arena or here.health <= 0 or here.dormant or here.rule.decoration {
        return;
    }
    if here.alert > 0.0 {
        holds = [here ->:Holds:->][?:TrackPoint];
        if not holds {
            return;
        }
        point = holds[0];
        if touches_corner(here, point) {
            for link in [edge here ->:Holds:->] {
                del link;
            }
            following = pass_corner(here, point);
            if following is not None {
                here +>:Holds:+> following;
            }
            return;
        }
        here.patrol_goal = point.origin.add(Vec3(z=here.eye_height));
        here.holding = True;
        return;
    }
    corners = [here ->:Patrols:->][?:TrackPoint];
    if not corners {
        return;
    }
    if here.patrol_wait > 0.0 {
        here.patrol_wait = max(0.0, here.patrol_wait - self.dt);
        return;
    }
    corner = corners[0];
    if touches_corner(here, corner) {
        for patrol_link in [edge here ->:Patrols:->] {
            del patrol_link;
        }
        following = pass_corner(here, corner);
        if following is None {
            return;
        }
        here +>:Patrols:+> following;
        corner = following;
        if here.patrol_wait > 0.0 {
            return;
        }
    }
    here.patrol_goal = corner.origin.add(Vec3(z=here.eye_height));
}
