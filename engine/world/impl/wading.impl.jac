impl ImmerseBots.begin with World entry {
    visit [here ->:HasOpponent:->];
}

impl ImmerseBots.immerse with Opponent entry {
    if not here.arena or here.dormant {
        return;
    }
    here.immerse(self.level.immersion(here.pos, here.eye_height));
    here spawn EnvironmentTick(game=self.level.bsp.game, dt=self.dt);
}
