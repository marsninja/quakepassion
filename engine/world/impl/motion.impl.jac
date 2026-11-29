impl CaptureMotion.begin with World entry {
    visit [here ->:Occupied:->];
    visit [here ->:HasProjectile:->];
}

impl CaptureMotion.area with Area entry {
    visit [here <-:In:<-];
}

impl CaptureMotion.entity with Entity entry {
    here.tick_pose.capture(here.pos, here.yaw, here.pitch, self.tick);
}

impl CaptureMotion.projectile with Projectile entry {
    here.tick_pose.capture(here.pos, 0.0, 0.0, self.tick);
}
