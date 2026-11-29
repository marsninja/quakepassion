obj Arm {
    has ammo: str = "",
        per: float = 0.0,
        rate: float = 0.0;
}

glob BUDGET_ARMS: dict[str, Arm] = {
    "q1:axe": Arm(rate=40.0),
    "q1:weapon_shotgun": Arm(ammo="shells", per=24.0, rate=48.0),
    "q1:weapon_supershotgun": Arm(ammo="shells", per=28.0, rate=80.0),
    "q1:weapon_nailgun": Arm(ammo="nails", per=9.0, rate=90.0),
    "q1:weapon_supernailgun": Arm(ammo="nails", per=9.0, rate=180.0),
    "q1:weapon_grenadelauncher": Arm(ammo="rockets", per=100.0, rate=160.0),
    "q1:weapon_rocketlauncher": Arm(ammo="rockets", per=100.0, rate=125.0),
    "q1:weapon_lightning": Arm(ammo="cells", per=30.0, rate=300.0),
    "q2:weapon_blaster": Arm(rate=25.0),
    "q2:weapon_shotgun": Arm(ammo="shells", per=48.0, rate=48.0),
    "q2:weapon_supershotgun": Arm(ammo="shells", per=60.0, rate=110.0),
    "q2:weapon_machinegun": Arm(ammo="bullets", per=8.0, rate=80.0),
    "q2:weapon_chaingun": Arm(ammo="bullets", per=6.0, rate=180.0),
    "q2:weapon_grenadelauncher": Arm(ammo="grenades", per=120.0, rate=110.0),
    "q2:weapon_rocketlauncher": Arm(ammo="rockets", per=100.0, rate=125.0),
    "q2:weapon_hyperblaster": Arm(ammo="cells", per=20.0, rate=200.0),
    "q2:weapon_railgun": Arm(ammo="slugs", per=100.0, rate=70.0),
    "q2:weapon_bfg": Arm(ammo="cells", per=10.0, rate=250.0),
    "q3:weapon_gauntlet": Arm(rate=50.0),
    "q3:weapon_machinegun": Arm(ammo="bullets", per=7.0, rate=70.0),
    "q3:weapon_shotgun": Arm(ammo="shells", per=110.0, rate=110.0),
    "q3:weapon_grenadelauncher": Arm(ammo="grenades", per=100.0, rate=125.0),
    "q3:weapon_rocketlauncher": Arm(ammo="rockets", per=100.0, rate=125.0),
    "q3:weapon_lightning": Arm(ammo="lightning", per=8.0, rate=400.0),
    "q3:weapon_railgun": Arm(ammo="slugs", per=100.0, rate=67.0),
    "q3:weapon_plasmagun": Arm(ammo="cells", per=20.0, rate=200.0),
    "q3:weapon_bfg": Arm(ammo="bfg", per=100.0, rate=100.0),
};

glob BUDGET_DETOUR: float = 320.0,
     BUDGET_EXPOSURE: float = 0.5;

glob BUDGET_FOES: dict[str, list[float]] = {
    "q1:monster_army": [30.0, 6.0],
    "q1:monster_dog": [25.0, 8.0],
    "q1:monster_knight": [75.0, 8.0],
    "q1:monster_enforcer": [80.0, 8.0],
    "q1:monster_wizard": [80.0, 6.0],
    "q1:monster_zombie": [60.0, 5.0],
    "q1:monster_fish": [25.0, 6.0],
    "q1:monster_ogre": [200.0, 14.0],
    "q1:monster_demon1": [300.0, 20.0],
    "q1:monster_hell_knight": [250.0, 14.0],
    "q1:monster_shalrath": [400.0, 12.0],
    "q1:monster_tarbaby": [80.0, 10.0],
    "q1:monster_shambler": [600.0, 30.0],
    "q2:monster_soldier_light": [20.0, 5.0],
    "q2:monster_soldier": [30.0, 6.0],
    "q2:monster_soldier_ss": [40.0, 8.0],
    "q2:monster_infantry": [100.0, 10.0],
    "q2:monster_gunner": [175.0, 14.0],
    "q2:monster_berserk": [240.0, 16.0],
    "q2:monster_gladiator": [400.0, 20.0],
    "q2:monster_tank": [750.0, 25.0],
    "q2:monster_tank_commander": [1000.0, 30.0],
    "q2:monster_medic": [300.0, 10.0],
    "q2:monster_chick": [175.0, 14.0],
    "q2:monster_parasite": [175.0, 12.0],
    "q2:monster_flyer": [50.0, 6.0],
    "q2:monster_floater": [200.0, 10.0],
    "q2:monster_hover": [240.0, 12.0],
    "q2:monster_mutant": [300.0, 18.0],
    "q2:monster_brain": [300.0, 14.0],
    "q2:monster_flipper": [50.0, 6.0],
    "q2:monster_supertank": [1500.0, 35.0],
    "q3:info_player_deathmatch": [100.0, 12.0],
};
def foe_stats(game: str, classname: str) -> list[float];
def arm_of(game: str, classname: str) -> Arm | None;
def supply_of(game: str, name: str, spawnflags: int) -> list[tuple[str, float]];
def start_kit(game: str) -> Budget;

obj Budget {
    has health: float = 100.0,
        armor: float = 0.0,
        share: float = 0.0,
        ammo: dict[str, float] = {},
        weapons: list[str] = [],
        lowest: float = 100.0,
        fights: int = 0,
        melee: int = 0,
        worst: str = "",
        lines: list[str] = [];
    def take(game: str, name: str, spawnflags: int);
    def fight(game: str, name: str);
}

def budget_route(
    atlas: LevelGraph, route: list[int], collision: CollisionMap, kit: Budget
) -> Budget;
def stage_budget(atlas: LevelGraph) -> dict[int, list[float]];
def ammo_damage(kind: str) -> float;
