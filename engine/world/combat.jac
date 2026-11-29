import math;

edge HasOpponent: World --> Opponent {}

node Opponent(MonsterBody) {
    has sound_prefix: str = "",
        activation: Signal = Signal(),
        dormant: bool = False,
        spawn_wait: float = -1.0,
        modeled: bool = False,
        home: Vec3 = Vec3(),
        attack_wait: float = 0.7,
        attack_flash: float = 0.0,
        attack_clock: float = -1.0,
        attack_event: int = 0,
        burst_count: int = 1,
        attack_melee: bool = False,
        alternate_melee: bool = False,
        attack_profile: int = -1,
        attack_target: Vec3 = Vec3(),
        attack_speaker: Speaker | None = None,
        melee_speaker: Speaker | None = None,
        speakers: list[Speaker] = [],
        speaker_paths: list[str] = [],
        shot_random: int = 1,
        respawn_wait: float = 0.0,
        arena: bool = False,
        visual: Visual = Visual(),
        animation: list[int] = [],
        idle_animation: list[int] = [],
        attack_animation: list[int] = [],
        melee_animation: list[int] = [],
        alternate_melee_animation: list[int] = [],
        profile_animations: list[list[int]] = [],
        pain_animation: list[int] = [],
        pain_animations: list[list[int]] = [],
        duck_animation: list[int] = [],
        knockdown_animation: list[int] = [],
        death_animation: list[int] = [],
        death_animations: list[list[int]] = [],
        death_variant: int = 0,
        death_burst: int = 0,
        profiles: list[AttackProfile] = [],
        pain_wait: float = 0.0,
        duck_wait: float = 0.0,
        pain_cooldown: float = 0.0,
        pain_rested: float = 1000.0,
        pain_variant: int = 0,
        pain_down: bool = False,
        leaping: bool = False,
        pending_explosion: bool = False,
        successor: Opponent | None = None,
        sighted: bool = False,
        pose_name: str = "",
        last_seen: Vec3 = Vec3(),
        last_seen_height: float = 22.0,
        alert: float = 0.0,
        steering: Vec3 = Vec3(),
        animation_time: float = 0.0,
        decision_wait: float = 0.0,
        support_wait: float = 0.0,
        rest_serial: int = -1,
        rest_pos: Vec3 = Vec3(),
        pursuing: bool = False,
        arena_origin: Vec3 = Vec3(),
        arena_goal: Vec3 | None = None,
        arena_goal_wait: float = 0.0,
        route: list[Vec3] = [],
        route_launches: list[Vec3] = [],
        route_areas: list[int] = [],
        route_search: RouteSearch | None = None,
        route_wait: float = 0.0,
        navigation_needed: bool = False,
        route_target: Vec3 = Vec3(),
        boss_phase: int = 0,
        boss_time: float = 0.0,
        foe: Player | None = None,
        roam_goal: Vec3 | None = None,
        game: str = "",
        skill: int = 1,
        ambush: bool = False,
        kind: str = "",
        resume_hunt: bool = False,
        gib_rule: GibRule | None = None,
        gibbed: bool = False,
        remains: int = 0,
        pending_gibs: int = -1,
        patrol_goal: Vec3 | None = None,
        holding: bool = False,
        patrol_wait: float = 0.0,
        walk_animation: list[int] = [],
        walk_animations: list[list[int]] = [],
        walk_cycle: int = 0,
        character: BotCharacter | None = None,
        bot_state: BotState = BotState(),
        weapon_slot: int = 2,
        weapon_wait: float = 0.0,
        weapon_change: float = 1.0,
        enemy_sight: float = 0.0,
        enemy_sample: float = 0.0,
        enemy_origin: Vec3 = Vec3(),
        enemy_velocity: Vec3 = Vec3(),
        aim_target: Vec3 = Vec3(),
        think_wait: float = 0.0,
        throttle_wait: float = 0.0,
        throttle_shoot: float = 0.0,
        strafe: float = 1.0,
        strafe_wait: float = 0.0,
        jump_wait: float = 0.0,
        fighting: bool = False,
        weapon_visual: Visual | None = None,
        shown_weapon: str = "",
        trail_stamp: float = 0.0,
        idle_wait: float = -1.0,
        tend_wait: float = 0.0,
        revived: bool = False,
        power_cells: int = -1,
        wounded: bool = False,
        healthy_skin: ModelResource | None = None,
        heard: bool = True,
        foe_wait: float = -1.0,
        touch_origin: Vec3 | None = None,
        readied: int = -1,
        struck: Vec3 | None = None,
        flash_origin: Vec3 = Vec3(),
        flash_color: Vec3 = Vec3(),
        flash_clock: float = -1.0,
        hunted: Player | None = None,
        walk_goal: Vec3 | None = None,
        lost_sight: bool = False,
        pursuit_last_seen: bool = False,
        pursue_next: bool = False,
        pursue_temp: bool = False,
        saved_goal: Vec3 = Vec3(),
        searching: bool = False,
        search_left: float = 0.0;
}

def rest_disturbed(enemy: Opponent, collision: CollisionMap) -> bool;
def solid_actor(actor: Opponent) -> bool;
def actor_overlap(body: Vec3, top_drop: float, actor: Opponent) -> Vec3 | None;

def box_overlap(
    body: Vec3, top_drop: float, origin: Vec3, width: float, bottom: float, top: float
) -> Vec3 | None;

walker ClearActors {
    has player: Player,
        collision: CollisionMap;

    can begin with World entry;

    can shove with Opponent entry;
}

edge Bloodied: Opponent --> ModelResource {}

def show_wounds(enemy: Opponent, wounded: bool);

edge Drops: Opponent --> Pickup {}

edge Mends: Opponent --> Opponent {}

walker FindPatient {
    has medic: Opponent,
        collision: CollisionMap,
        best: Opponent | None = None;

    can begin with World entry;

    can consider with Opponent entry;
}

def raise_patient(patient: Opponent, medic: Opponent, hunted: Player | None);
def cable_event(
    world: World,
    medic: Opponent,
    patient: Opponent,
    profile: AttackProfile,
    at: float,
    collision: CollisionMap,
    hunted: Player | None,
);

glob WEAPON_SWITCH_TIME: float = 0.45;

glob BOT_STANDOFF: float = 180.0;
def arm_bot(bot: Opponent);
def notices(watcher: Opponent, target: Vec3, distance: float, hostile: bool) -> bool;
def skips_attack_waits(enemy: Opponent) -> bool;
def attack_pause(enemy: Opponent, melee: bool = False) -> float;
def attack_chance(enemy: Opponent, distance: float, melee: bool) -> float;
def attack_roll(enemy: Opponent, distance: float, melee: bool) -> bool;

obj CombatState {
    has cooldown: float = 0.0,
        flash: float = 0.0,
        hit_flash: float = 0.0,
        kills: int = 0,
        shots: int = 0,
        weapon: int = 1,
        target: Vec3 = Vec3(),
        impact_model: int = -1,
        game: str = "",
        rules: list[WeaponRule] = [],
        random_state: int = 1,
        impacts: list[WeaponImpact] = [],
        fallback: list[int] = [],
        grenade_phase: int = 0,
        grenade_clock: float = 0.0,
        grenade_remaining: float = 0.0,
        route_credit: float = 1.0,
        noise: float = 0.0,
        sighter: Opponent | None = None,
        sight_wait: float = 0.0,
        navigation: RouteQueue = RouteQueue(),
        navmesh: NavMesh | None = None,
        navmesh_checked: bool = False,
        rail_streak: int = 0,
        awards: list[str] = [],
        accuracy_shots: int = 0,
        accuracy_hits: int = 0,
        turns: dict[str, int] = {},
        spin: int = 0,
        charge: float = 0.0,
        climb: int = 0,
        punch: float = 0.0,
        punch_time: float = 0.0,
        punch_left: float = 0.0,
        cues: list[str] = [],
        messages: list[str] = [],
        quiet: bool = False,
        firing: bool = False,
        hits: int = 0,
        holstered: int = -1,
        lowering: float = 0.0,
        raising: float = 0.0,
        switches: int = 0;

    def random -> float;
}

def actor_fraction(
    start: Vec3,
    finish: Vec3,
    eye: Vec3,
    height: float,
    top_drop: float = 0.0,
    width: float = 16.0,
    bottom: float = -24.0,
    top: float = 32.0,
) -> float;
def opponent_fraction(start: Vec3, finish: Vec3, enemy: Opponent) -> float;
def ensure_profiles(enemy: Opponent);

def melee_order(enemy: Opponent, index: int) -> int;
def select_profile(enemy: Opponent, index: int);

def profile_frames(enemy: Opponent, index: int) -> list[int];

def speaker_for(enemy: Opponent, path: str) -> Speaker | None;

def profile_speaker(enemy: Opponent) -> Speaker | None;

def request_sound(enemy: Opponent, path: str);

def body_class(enemy: Opponent) -> str;
def provoked(victim: Opponent, attacker: Opponent) -> bool;
def react_to_damage(victim: Opponent, attacker: Opponent);
def gibbable_corpse(enemy: Opponent) -> bool;
def brutal_toward(enemy: Opponent, foe: Player) -> bool;
def corpse_attack(enemy: Opponent) -> int;
def in_void(victim: Opponent) -> bool;

def burst(victim: Opponent, overkill: int);
def pain_sequence(enemy: Opponent) -> Reaction | None;
def death_sequence(enemy: Opponent) -> Reaction | None;
def reaction_length(sequence: Reaction) -> float;
def frame_sounds(enemy: Opponent, events: list[FrameEvent], pose: float, reached: float);

def pain_length(enemy: Opponent) -> float;
def choose_reaction(
    enemy: Opponent,
    sequences: list[Reaction],
    damage: int,
    airborne: bool = False,
    head_shot: bool = False,
) -> int;
def pain_cry(victim: Opponent);
def knock_down(victim: Opponent);
def dying_solid(actor: Opponent) -> bool;
def lying_down(actor: Opponent) -> bool;
def feel_pain(victim: Opponent, taken: int);
def begin_death(victim: Opponent, taken: int, point: Vec3 | None);
def select_death(victim: Opponent);
def dying_shot(
    world: World,
    enemy: Opponent,
    event: FrameEvent,
    profile: AttackProfile,
    collision: CollisionMap,
    person: Player,
    tally: CombatState | None,
);
def death_events(
    world: World,
    enemy: Opponent,
    sequence: Reaction,
    advance: float,
    collision: CollisionMap,
    person: Player,
    tally: CombatState | None,
) -> float;

edge Sheds: Opponent --> Fixture {}

def leaving_of(enemy: Opponent) -> Fixture | None;
def place_leaving(enemy: Opponent, spot: Vec3, yaw: float, clock: float);
def leave_behind(enemy: Opponent, leaves: Leaving);
def corpse_settled(enemy: Opponent) -> bool;
def drop_due(enemy: Opponent) -> bool;

obj InstagibState {
    has on: bool = False;
}

glob _instagib: InstagibState = InstagibState();

def instagib_on -> bool;

def set_instagib(on: bool);

def damage_opponent(
    victim: Opponent,
    amount: int,
    inventory: Inventory | None = None,
    state: CombatState | None = None,
    bypass_armor: bool = False,
    attacker: Player | None = None,
    means: str = "",
    tally: CombatState | None = None,
    bypass_protection: bool = False,
) -> int;

glob Q2_MASSES: dict[str, float] = {
    "monster_soldier_light": 100.0,
    "monster_soldier": 100.0,
    "monster_soldier_ss": 100.0,
    "monster_flipper": 100.0,
    "monster_flyer": 50.0,
    "monster_hover": 150.0,
    "monster_berserk": 250.0,
    "monster_parasite": 250.0,
    "monster_mutant": 300.0,
    "monster_floater": 300.0,
    "misc_insane": 300.0,
    "monster_gladiator": 400.0,
    "monster_medic": 400.0,
    "monster_brain": 400.0,
    "misc_explobox": 400.0,
    "monster_tank": 500.0,
    "monster_tank_commander": 500.0,
    "monster_makron": 500.0,
    "monster_supertank": 800.0,
    "monster_boss2": 1000.0,
    "monster_jorg": 1000.0,
};
def knock_back(actor: Player, game: str, direction: Vec3, amount: float, self_hit: bool = False);
def strike(
    target: Player,
    amount: int,
    attacker: Opponent,
    source: Vec3 | None = None,
    means: str = "",
    tally: CombatState | None = None,
    kick: int = -1,
) -> int;

walker Aim {
    has start: Vec3,
        finish: Vec3,
        height: float,
        fraction: float = 1.0,
        target: Opponent | None = None,
        ignore: Opponent | None = None,
        corpse: Corpse | None = None;

    can begin with World entry;

    can test_corpse with Corpse entry;

    can test_target with Opponent entry;
}

obj LineHit {
    has actor: Player | None = None,
        fraction: float = 1.0,
        corpse: Corpse | None = None;
}

def line_of_fire(
    world: World,
    shooter: Opponent,
    person: Player | None,
    start: Vec3,
    finish: Vec3,
    collision: CollisionMap,
    limit: float,
) -> LineHit;

obj WeaponImpact {
    has model: int = -1,
        amount: int = 0,
        origin: Vec3 = Vec3(),
        splash: int = 0,
        radius: float = 0.0,
        energy_burst: bool = False;
}

glob Q3_MISSILE_MEANS: dict[str, str] = {
    "q3_grenade": "grenadelauncher",
    "q3_rocket": "rocketlauncher",
    "q3_plasma": "plasmagun",
    "q3_bfg": "bfg",
};

edge HasProjectile: World --> Projectile {}

node Projectile {
    has pos: Vec3,
        velocity: Vec3,
        damage: int,
        splash: int = 0,
        radius: float = 0.0,
        gravity: bool = False,
        remaining: float = 5.0,
        lead: float = 0.0;

    has beam_damage: int = 0,
        beam_radius: float = 0.0,
        burst_damage: int = 0,
        burst_radius: float = 0.0,
        beam_wait: float = 0.1,
        burst_wait: float = 0.0,
        phase: int = 0,
        beams: list[Vec3] = [],
        effect: str = "",
        age: float = 0.0,
        kick: int = -1,
        hostile: bool = False,
        trap: bool = False,
        homing: float = 0.0,
        homing_wait: float = 0.0,
        owner: Opponent | None = None,
        quarry: Player | None = None,
        tick_pose: TickPose = TickPose(),
        game: str = "",
        base: Vec3 | None = None;
}

def selected_weapon(state: CombatState) -> WeaponRule;
def shot_game(state: CombatState, rule: WeaponRule) -> str;
def weapon_cue(state: CombatState, game: str, path: str) -> str;

def owns_weapon(player: Player, rule: WeaponRule) -> bool;

def select_weapon(player: Player, state: CombatState, slot: int) -> bool;
def muzzle_point(player: Player, game: str) -> Vec3;
def launch_point(
    player: Player, rule: WeaponRule, direction: Vec3, collision: CollisionMap, state: CombatState
) -> Vec3;
def discharge_lightning(
    world: World, player: Player, collision: CollisionMap, state: CombatState, rule: WeaponRule
);

def fire_weapon(world: World, player: Player, collision: CollisionMap, state: CombatState) -> bool;
def throw_hand_grenade(
    world: World,
    player: Player,
    collision: CollisionMap,
    state: CombatState,
    rule: WeaponRule,
    held: bool,
) -> bool;
def release_live_grenade(
    world: World, player: Player, collision: CollisionMap, state: CombatState
) -> bool;
def bfg_wind_up(
    world: World,
    player: Player,
    collision: CollisionMap,
    state: CombatState,
    rule: WeaponRule,
    dt: float,
) -> bool;
def chaingun_frame(
    world: World,
    player: Player,
    collision: CollisionMap,
    state: CombatState,
    rule: WeaponRule,
    held: bool,
) -> bool;
def out_of_ammo(player: Player, state: CombatState);
def weapon_rule(state: CombatState, slot: int) -> WeaponRule | None;

def has_ammo_for(player: Player, rule: WeaponRule) -> bool;
def swap_weapon(state: CombatState, rule: WeaponRule);
def change_weapon(player: Player, state: CombatState, slot: int) -> bool;
def change_role(player: Player, state: CombatState, role: int) -> bool;
def cycle_weapon(player: Player, state: CombatState, step: int) -> bool;
def pickup_switch(player: Player, state: CombatState, key: str, fresh: bool) -> bool;

def fallback_weapon(player: Player, state: CombatState) -> bool;

def weapon_input(
    world: World, player: Player, collision: CollisionMap, state: CombatState, held: bool, dt: float
) -> bool;

def blast_actors(
    world: World,
    origin: Vec3,
    splash: int,
    radius: float,
    hostile: bool,
    player: Player,
    collision: CollisionMap,
    state: CombatState,
    direct: Player | None = None,
    attacker: Opponent | None = None,
    game: str = "",
) -> bool;
def missile_knock(projectile: Projectile, victim: Player, game: str);

def projectile_blast(
    world: World,
    projectile: Projectile,
    player: Player,
    collision: CollisionMap,
    state: CombatState,
    direct: Player | None = None,
);
def death_explosion(
    world: World, enemy: Opponent, player: Player, collision: CollisionMap, state: CombatState
);

def projectile_beams(
    world: World,
    projectile: Projectile,
    player: Player,
    collision: CollisionMap,
    state: CombatState,
);
def projectile_energy_burst(
    world: World,
    projectile: Projectile,
    player: Player,
    collision: CollisionMap,
    state: CombatState,
);

walker ProjectileTick {
    has player: Player,
        collision: CollisionMap,
        state: CombatState,
        dt: float,
        world: World | None = None;

    can start with World entry;

    can move with Projectile entry;
}

def load_opponent_signals(world: World, bsp: Bsp);
def current_profile(enemy: Opponent) -> AttackProfile;

def melee_reach(enemy: Opponent) -> float;

def attack_times(enemy: Opponent) -> list[float];

def attack_duration(enemy: Opponent) -> float;

def attack_event_count(enemy: Opponent) -> int;

def attack_event_time(enemy: Opponent) -> float;

glob Q1_ATTACK_STATE_CHECKS: list[str] = [
    "monster_ogre",
    "monster_shambler",
    "monster_demon1",
    "monster_dog",
    "monster_wizard",
];
def faces_to_attack(enemy: Opponent) -> bool;
def facing_ideal(enemy: Opponent, target: Vec3) -> bool;
def ready_attack(enemy: Opponent, index: int, target: Vec3);
def draw_burst(enemy: Opponent, profile: AttackProfile);

def begin_attack(enemy: Opponent, index: int, target: Vec3);
def attack_pose_at(enemy: Opponent, clock: float) -> float;

def attack_pose_time(enemy: Opponent) -> float;
def attack_clock_at(enemy: Opponent, authored: float) -> float;
def choose_attack(enemy: Opponent, distance: float, turns: dict[str, int] | None = None) -> int;

def rotate_yaw(direction: Vec3, degrees: float) -> Vec3;
def muzzle_origin(
    enemy: Opponent, profile: AttackProfile, index: int, collision: CollisionMap | None = None
) -> Vec3;
def flash_muzzle(enemy: Opponent, profile: AttackProfile, origin: Vec3);

glob MUZZLE_FLASH_TIME: float = 0.1;
def muzzle_flash_age(enemy: Opponent) -> float;

def opponent_aim(
    enemy: Opponent, player: Player, profile: AttackProfile, start: Vec3 | None = None
) -> Vec3;
def opponent_shot(
    world: World,
    enemy: Opponent,
    player: Player,
    collision: CollisionMap,
    profile: AttackProfile | None = None,
    yaw_offset: float = 0.0,
    person: Player | None = None,
    tally: CombatState | None = None,
    event: int = 0,
    origin: Vec3 | None = None,
    heading: Vec3 | None = None,
);
def opponent_beam(
    world: World,
    enemy: Opponent,
    player: Player,
    collision: CollisionMap,
    profile: AttackProfile,
    amount: int,
    person: Player | None = None,
    tally: CombatState | None = None,
);

def launch_missile(
    world: World,
    enemy: Opponent,
    direction: Vec3,
    profile: AttackProfile,
    quarry: Player,
    start: Vec3 | None = None,
);

def launch_leap(enemy: Opponent, player: Player, profile: AttackProfile);

def event_damage(enemy: Opponent, profile: AttackProfile, index: int) -> int;
def monster_collision(collision: CollisionMap, enemy: Opponent) -> CollisionMap;
def striding(enemy: Opponent) -> bool;
def monster_random(enemy: Opponent) -> float;
def seed_steps(enemy: Opponent);
def walk_gait(enemy: Opponent) -> Gait;
def walk_frames(enemy: Opponent) -> list[int];
def choose_walk(enemy: Opponent);
def frame_step(enemy: Opponent) -> float;
def monster_body_key(enemy: Opponent) -> str;
def bucket_key(x: int, y: int) -> str;

obj StepField {
    has neighbors: dict[str, list[Opponent]] = {},
        widest: float = 0.0,
        player: Player | None = None,
        player_height: float = 22.0,
        player_drop: float = 0.0,
        liquids: LiquidProbe | None = None;

    def file(body: Opponent);
    def space(opponent: Opponent, foe: Player | None, dist: float, view: CollisionMap) -> StepSpace;
}

obj BodyStop {
    has fraction: float = 1.0,
        other: Player | None = None,
        box: AABB | None = None;
}

def body_stop(field: StepField, opponent: Opponent, start: Vec3, finish: Vec3) -> BodyStop;
def body_sweep(field: StepField, opponent: Opponent, start: Vec3, finish: Vec3) -> float;
def stands_clear(
    enemy: Opponent, collision: CollisionMap, foe: Player | None, field: StepField | None
) -> bool;
def sequence_space(
    enemy: Opponent,
    collision: CollisionMap,
    foe: Player | None,
    dist: float,
    field: StepField | None,
) -> StepSpace;
def frames_begun(enemy: Opponent, count: int, pose: float, reached: float) -> list[int];
def sequence_steps(enemy: Opponent) -> bool;
def sequence_step(
    enemy: Opponent,
    collision: CollisionMap,
    yaw: float,
    dist: float,
    seconds: float,
    foe: Player | None = None,
    field: StepField | None = None,
    still: bool = False,
) -> bool;
def pain_stagger(
    enemy: Opponent,
    collision: CollisionMap,
    dt: float,
    blocker: Player | None = None,
    field: StepField | None = None,
);
def death_stride(
    enemy: Opponent, collision: CollisionMap, dt: float, field: StepField | None = None
);
def attack_charge(
    enemy: Opponent,
    player: Player,
    collision: CollisionMap,
    dt: float,
    field: StepField | None = None,
);
def advance_attack_segment(
    world: World,
    enemy: Opponent,
    player: Player,
    collision: CollisionMap,
    dt: float,
    person: Player | None = None,
    tally: CombatState | None = None,
    field: StepField | None = None,
);
def refires(
    enemy: Opponent, player: Player, collision: CollisionMap, profile: AttackProfile
) -> bool;
def seek_attack(enemy: Opponent, clock: float);
def advance_attack(
    world: World,
    enemy: Opponent,
    player: Player,
    collision: CollisionMap,
    dt: float,
    person: Player | None = None,
    tally: CombatState | None = None,
    field: StepField | None = None,
);

def pain_pose_time(enemy: Opponent) -> float;
def pain_pose_at(enemy: Opponent, seconds: float) -> float;

walker KillBox {
    has mover: Player,
        origin: Vec3,
        game: str = "",
        bystander: Player | None = None,
        bystander_height: float = 22.0,
        tally: CombatState | None = None,
        victims: int = 0;

    def overlaps(actor: Player, height: float) -> bool;

    can begin with World entry;

    can strike with Opponent entry;
}

def duck_length(enemy: Opponent) -> float;

def duck_pose_time(enemy: Opponent) -> float;
def crouching(enemy: Opponent) -> bool;

walker Dodge {
    has shooter: Player,
        roll: float,
        choice: float,
        grenade_roll: float = 0.0,
        world: World | None = None,
        ducked: bool = False;

    can duck with Opponent entry;
}

def check_dodge(
    world: World, player: Player, direction: Vec3, collision: CollisionMap, state: CombatState
) -> Opponent | None;

walker CombatTick {
    has player: Player,
        collision: CollisionMap,
        state: CombatState,
        dt: float,
        active: bool = True,
        arena_live: bool = False,
        world: World | None = None,
        body_collision: CollisionMap | None = None,
        bodies: dict[str, CollisionMap] = {},
        navmesh: NavMesh | None = None,
        decisions: int = 0,
        liquids: LiquidProbe | None = None,
        field: StepField = StepField(),
        bumped: Player | None = None,
        bump_speed: float = 0.0,
        walk_profile: MovementProfile = MovementProfile(),
        bot_profile: MovementProfile = movement_profile("q3");

    def nearby(pos: Vec3) -> list[Opponent];
    def stride_heading(opponent: Opponent) -> Vec3;
    def stride_frame(opponent: Opponent, foe: Player, patient: Opponent | None, view: CollisionMap);
    def pursue(opponent: Opponent, target: Vec3, dist: float, space: StepSpace, near: AABB);
    def carry(opponent: Opponent, view: CollisionMap);
    def stop_at_bodies(opponent: Opponent, before: Vec3, view: CollisionMap);
    def tend(medic: Opponent) -> Opponent | None;
    def clear_shot(shooter: Opponent, target: Player, profile: AttackProfile) -> bool;
    def run_start(enemy: Opponent, foe: Player);
    def trigger_start(enemy: Opponent, foe: Player, trigger: str);
    def select_foe(bot: Opponent) -> Player;
    def other_bodies(bot: Opponent) -> list[Vec3];
    def sees(bot: Opponent, other: Player) -> bool;
    def pose_body(bot: Opponent, rig: PlayerRig, wish: Vec3);

    can begin with World entry;

    can think with Opponent entry;
}
