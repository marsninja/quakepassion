import math;

walker Damage {
    has amount: int,
        bypass_armor: bool = False,
        bypass_protection: bool = False,
        energy: bool = False,
        means: str = "",
        source: Vec3 | None = None,
        attacker: Actor | None = None,
        dealt: int = 0,
        absorbed: int = 0,
        shielded: int = 0,
        protected: bool = False,
        killed: bool = False,
        overkill: int = 0;

    can apply with Actor entry;
}

def energy_protection(normal: float) -> float;

walker Heal {
    has amount: int,
        cap: int = 0,
        restored: int = 0;

    can apply with Actor entry;
}

def blast_strength(
    game: str, amount: int, radius: float, distance: float, energy_burst: bool = False
) -> float;
