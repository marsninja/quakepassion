import math;

edge Arms: Opponent --> WeaponKit {
    has key: str = "";
}

def hold_weapon(bot: Opponent, key: str);

glob IDEAL_ATTACKDIST: float = 140.0,
     ATTACK_RANGE: float = 40.0;

glob Q3_FIRE_SOUNDS: list[str] = [
    "sound/weapons/melee/fstatck.wav",
    "sound/weapons/machinegun/machgf1b.wav",
    "sound/weapons/shotgun/sshotf1b.wav",
    "sound/weapons/grenade/grenlf1a.wav",
    "sound/weapons/rocket/rocklf1a.wav",
    "sound/weapons/lightning/lg_fire.wav",
    "sound/weapons/railgun/railgf1a.wav",
    "sound/weapons/plasma/hyprbf1a.wav",
    "sound/weapons/bfg/bfg_fire.wav",
];

def bot_random(bot: Opponent) -> float;

def bot_crandom(bot: Opponent) -> float;

def armed_with(bot: Opponent, rule: WeaponRule) -> bool;
def choose_weapon(bot: Opponent, mind: BotCharacter, inventory: list[int]) -> int;

def rule_named(rules: list[WeaponRule], key: str) -> WeaponRule | None;

def rule_for(rules: list[WeaponRule], slot: int) -> WeaponRule | None;

def foe_height(foe: Player, collision: CollisionMap) -> float;
def turn_between(a: float, b: float) -> float;
def aim_point(
    bot: Opponent, mind: BotCharacter, rule: WeaponRule, foe: Player, collision: CollisionMap
) -> Vec3;
def view_delta(a: float, b: float) -> float;
def look_at(bot: Opponent, target: Vec3);
def change_view(state: BotState, mind: BotCharacter, enemy: bool, seconds: float);

glob BOT_VIEW_FRAME: float = 0.05;

glob PITCH_CLAMP: float = 16000.0 * 360.0 / 65536.0;
def steer_view(bot: Opponent, mind: BotCharacter, enemy: bool, dt: float);
def look_ahead(bot: Opponent);
def spread_direction(bot: Opponent, forward: Vec3, rule: WeaponRule) -> Vec3;
def bot_fire(
    world: World,
    bot: Opponent,
    rule: WeaponRule,
    human: Player,
    collision: CollisionMap,
    state: CombatState,
);
def ready_to_fire(
    bot: Opponent, mind: BotCharacter, rule: WeaponRule, foe: Player, collision: CollisionMap
) -> bool;
def walk_in_direction(
    bot: Opponent,
    direction: Vec3,
    collision: CollisionMap,
    liquids: LiquidProbe | None = None,
    jump: bool = False,
) -> int;
def can_step(
    bot: Opponent, direction: Vec3, collision: CollisionMap, liquids: LiquidProbe | None = None
) -> bool;
def attack_move(
    bot: Opponent,
    mind: BotCharacter,
    foe: Player,
    collision: CollisionMap,
    liquids: LiquidProbe | None = None,
);
def act_bot(
    world: World,
    bot: Opponent,
    mind: BotCharacter,
    human: Player,
    collision: CollisionMap,
    state: CombatState,
    rules: list[WeaponRule],
    dt: float,
);
