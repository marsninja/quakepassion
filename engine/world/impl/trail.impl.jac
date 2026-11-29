impl trail_of(world: World) -> PlayerTrail {
    found = [world ->:HasTrail:->][?:PlayerTrail];
    if found {
        return found[0];
    }
    trail = PlayerTrail();
    world +>:HasTrail:+> trail;
    return trail;
}

impl TrailTick.begin with World entry {
    self.lay(trail_of(here));
}

impl TrailTick.follow with PlayerTrail entry {
    self.lay(here);
}

impl TrailTick.lay(trail: PlayerTrail) {
    trail.clock += self.dt;
    trail.frame_wait -= self.dt;
    if trail.frame_wait > 0.0 {
        return;
    }
    trail.frame_wait = trail.frame_wait + 0.1 if trail.frame_wait > -0.1 else 0.1;
    if self.player.health <= 0 {
        return;
    }
    marks = [trail ->:Crumb:->][?:TrailMark];
    newest: TrailMark | None = None;
    for mark in marks {
        if newest is None or mark.stamp > newest.stamp {
            newest = mark;
        }
    }
    if newest is not None
        and self.collision.trace_point(
            self.player.pos, newest.pos.sub(Vec3(z=self.collision.eye_height))
        ).fraction
            == 1.0
    {
        return;
    }
    heading = 0.0;
    if newest is not None {
        came = self.player.pos.sub(newest.pos);
        if came.x != 0.0 or came.y != 0.0 {
            heading = float(int(math.degrees(math.atan2(came.y, came.x))));
            if heading < 0.0 {
                heading += 360.0;
            }
        }
    }
    trail +>:Crumb:+> TrailMark(pos=self.player.pos.add(Vec3()), stamp=trail.clock, yaw=heading);
    if len(marks) + 1 > TRAIL_LENGTH {
        oldest = marks[0];
        for mark in marks {
            if mark.stamp < oldest.stamp {
                oldest = mark;
            }
        }
        trail del --> oldest;
    }
}

impl next_crumb(world: World, since: float) -> TrailMark | None {
    found = [world ->:HasTrail:->][?:PlayerTrail];
    if not found {
        return None;
    }
    best: TrailMark | None = None;
    oldest: TrailMark | None = None;
    for mark in [found[0] ->:Crumb:->][?:TrailMark] {
        if mark.stamp > since and (best is None or mark.stamp < best.stamp) {
            best = mark;
        }
        if oldest is None or mark.stamp < oldest.stamp {
            oldest = mark;
        }
    }
    return best if best is not None else oldest;
}

impl first_crumb(world: World, since: float, eye: Vec3, collision: CollisionMap) -> TrailMark
    | None {
    marker = next_crumb(world, since);
    if marker is None {
        return None;
    }
    down = Vec3(z=collision.eye_height);
    if collision.trace_point(eye, marker.pos.sub(down)).fraction == 1.0 {
        return marker;
    }
    previous: TrailMark | None = None;
    newest: TrailMark | None = None;
    for mark in [trail_of(world) ->:Crumb:->][?:TrailMark] {
        if mark.stamp < marker.stamp and (previous is None or mark.stamp > previous.stamp) {
            previous = mark;
        }
        if mark is not marker and (newest is None or mark.stamp > newest.stamp) {
            newest = mark;
        }
    }
    if previous is None {
        previous = newest;
    }
    if previous is not None and collision.trace_point(eye, previous.pos.sub(down)).fraction == 1.0 {
        return previous;
    }
    return marker;
}

impl trail_clock(world: World) -> float {
    found = [world ->:HasTrail:->][?:PlayerTrail];
    return found[0].clock if found else 0.0;
}
