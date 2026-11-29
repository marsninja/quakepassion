import math;

def look_at(
    renderer: Renderer,
    drawing: QuakeRenderer,
    scene: ModelScene,
    level: Level,
    world: World,
    eye: Vec3,
    target: Vec3,
    name: str,
);
def firing_spot(level: Level, breach: Turret) -> Vec3 | None;

with entry {
    renderer = Renderer();
    renderer.open_window();
    for name in ["jail1", "strike"] {
        world = World();
        level = load_level(world, game_directory("q2"), name, "q2");
        populate_opponents(world, level, game_directory("q2"));
        scene = ModelScene();
        scene.upload(world);
        drawing = QuakeRenderer();
        drawing.upload(level);
        breaches = [world ->:HasTurret:->][?:Turret];
        assert len(breaches) == 1;
        breach = breaches[0];
        bases = [breach ->:Mounts:->][?:TurretBase];
        drivers = [breach <-:Mans:<-][?:Opponent];
        print(
            "TURRET",
            name,
            "faces",
            len(breach.faces),
            "hulls",
            len(breach.hulls),
            "base faces",
            len(bases[0].faces) if bases else 0,
            "drivers",
            len(drivers),
            "yaw",
            breach.yaw,
            "muzzle",
            breach.muzzle.x,
            breach.muzzle.y,
            breach.muzzle.z,
        );
        assert breach.faces and bases and bases[0].faces and len(drivers) == 1;
        driver = drivers[0];
        spot = firing_spot(level, breach);
        assert spot is not None;
        player = Player(health=100000, god_mode=True, pos=spot);
        start_yaw = breach.yaw;
        side = turret_axes(0.0, breach.yaw)[1];
        player.pos = spot.add(side.scale(96.0));
        if level.collision.trace_point(player.pos, player.pos).start_solid {
            player.pos = spot;
        }
        eye = player.pos.add(Vec3(z=24.0));
        look_at(
            renderer,
            drawing,
            scene,
            level,
            world,
            eye,
            breach.pivot,
            "turret_" + name + "_rest.png",
        );
        rockets = 0;
        for tick in range(400) {
            world spawn TurretTick(
                bsp=level.bsp, collision=level.collision, player=player, dt=0.01
            );
            rockets = len([world ->:HasProjectile:->][?:Projectile]);
        }
        wanted = math.degrees(
            math.atan2(player.pos.y - breach.pivot.y, player.pos.x - breach.pivot.x)
        );
        print(
            "TURRET",
            name,
            "yaw",
            start_yaw,
            "->",
            breach.yaw,
            "wanted",
            wanted,
            "pitch",
            breach.pitch,
            "rockets",
            rockets,
            "driver",
            driver.pos.x,
            driver.pos.y,
            driver.pos.z,
        );
        assert rockets >= 1;
        look_at(
            renderer,
            drawing,
            scene,
            level,
            world,
            eye,
            breach.pivot,
            "turret_" + name + "_aimed.png",
        );
        damage_opponent(driver, driver.health + 1);
        for tick in range(100) {
            world spawn TurretTick(
                bsp=level.bsp, collision=level.collision, player=player, dt=0.01
            );
        }
        assert not [breach <-:Mans:<-];
        print("TURRET PASS", name);
    }
    renderer.close();
}
