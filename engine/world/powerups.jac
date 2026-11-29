edge Empowered: Actor --> Powerup {}

node Powerup {
    has kind: str,
        remaining: float = 0.0,
        clock: float = 0.0,
        count: int = 0;
}

obj PowerupRule {
    has kind: str,
        name: str,
        duration: float = 30.0,
        additive: bool = False,
        pickup_sound: str = "",
        warning_sound: str = "",
        warning_message: str = "",
        tint: list[int] = [];
}

def powerup_rules(game: str) -> list[PowerupRule];

def powerup_rule(game: str, kind: str) -> PowerupRule | None;
def warning_marks(game: str) -> list[float];

def protection_sound(game: str, kind: str) -> str;

def effect(actor: Actor, kind: str) -> Powerup | None;

def powerup_left(actor: Actor, kind: str) -> float;

def empowered(actor: Actor, kind: str) -> bool;

def damage_scale(actor: Actor, game: str) -> float;

def fire_interval_scale(actor: Actor) -> float;

def speed_scale(actor: Actor) -> float;

walker GrantPowerup {
    has kind: str,
        duration: float,
        additive: bool = False,
        granted: Powerup | None = None;

    can grant with Actor entry;
}

walker PowerupTick {
    has game: str,
        dt: float,
        cues: list[str] = [],
        messages: list[str] = [],
        healed: int = 0,
        drained: int = 0,
        expired: list[str] = [],
        actor: Actor | None = None;

    can begin with Actor entry;

    can advance with Powerup entry;
    def vitality_second(actor: Actor);
}

def stored_kinds(game: str) -> list[str];

def item_label(kind: str) -> str;

def owned_items(inventory: Inventory, game: str) -> list[str];

walker UseItem {
    has game: str,
        kind: str,
        used: bool = False,
        cue: str = "",
        message: str = "",
        teleport: bool = False;

    can apply with Actor entry;
}

def power_armor_save(actor: Actor, amount: int, source: Vec3 | None) -> int;
