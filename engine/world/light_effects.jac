import math;

glob DYNAMIC_LIGHT_LIMIT: int = 8;

glob LIGHT_WHITE: Vec3 = Vec3(x=1.0, y=1.0, z=1.0);
def light_jitter(origin: Vec3, salt: float = 0.0) -> float;
def missile_light(projectile: Projectile, origin: Vec3) -> FlashLight | None;
def explosion_light(blast: Explosion, game: str) -> FlashLight | None;
def player_flash(player: Player, state: CombatState, at: Vec3) -> FlashLight | None;
def opponent_flash(enemy: Opponent, game: str, blend: TickBlend) -> FlashLight | None;
def powerup_light(actor: Player, game: str, eye: float, at: Vec3) -> FlashLight | None;
def combat_lights(
    lighting: Lighting,
    world: World,
    player: Player,
    state: CombatState,
    blend: TickBlend = TickBlend(),
);
