glob Q3_HELD_WEAPONS: dict[str, str] = {
         "gauntlet": "models/weapons2/gauntlet/gauntlet.md3",
         "machinegun": "models/weapons2/machinegun/machinegun.md3",
         "shotgun": "models/weapons2/shotgun/shotgun.md3",
         "grenadelauncher": "models/weapons2/grenadel/grenadel.md3",
         "rocketlauncher": "models/weapons2/rocketl/rocketl.md3",
         "lightning": "models/weapons2/lightning/lightning.md3",
         "railgun": "models/weapons2/railgun/railgun.md3",
         "plasmagun": "models/weapons2/plasma/plasma.md3",
         "bfg": "models/weapons2/bfg/bfg.md3",
     },
     Q3_FLASH_LIGHTS: dict[str, Vec3] = {
         "gauntlet": Vec3(x=0.6, y=0.6, z=1.0),
         "machinegun": Vec3(x=1.0, y=1.0, z=0.0),
         "shotgun": Vec3(x=1.0, y=1.0, z=0.0),
         "grenadelauncher": Vec3(x=1.0, y=0.7, z=0.0),
         "rocketlauncher": Vec3(x=1.0, y=0.75, z=0.0),
         "lightning": Vec3(x=0.6, y=0.6, z=1.0),
         "railgun": Vec3(x=1.0, y=0.5, z=0.0),
         "plasmagun": Vec3(x=0.6, y=0.6, z=1.0),
         "bfg": Vec3(x=1.0, y=0.7, z=1.0),
     };

def player_part(
    library: AssetLibrary, part: str, character: str = "sarge", skin: str = "default"
) -> ModelAsset;

obj CharacterRig {
    has lower: ModelAsset,
        upper: ModelAsset,
        head: ModelAsset,
        animations: list[list[int]],
        clips: list[AnimationClip] = [],
        footsteps: str = "step",
        sex: str = "m",
        offset: int = 0,
        head_offset: Vec3 = Vec3(),
        fixed_legs: bool = False,
        fixed_torso: bool = False;
}

glob Q3_FOOTSTEP_NAMES: dict[str, str] = {
    "default": "step",
    "normal": "step",
    "boot": "boot",
    "flesh": "flesh",
    "mech": "mech",
    "energy": "energy",
};

def character_rig(
    library: AssetLibrary, character: str = "sarge", skin: str = "default"
) -> CharacterRig;

obj AnimationSettings {
    has frames: list[list[float]] = [],
        footsteps: str = "step",
        sex: str = "m",
        head_offset: Vec3 = Vec3(),
        fixed_legs: bool = False,
        fixed_torso: bool = False;
}

def animation_settings(text: str) -> AnimationSettings;
def shared_resource(
    world: World, resources: dict[str, ModelResource], key: str, asset: ModelAsset
) -> ModelResource;
def character_body(
    world: World, resources: dict[str, ModelResource], rig: CharacterRig, key: str, seed: int = 1
) -> PlayerRig;
def weapon_kits(
    world: World,
    library: AssetLibrary,
    resources: dict[str, ModelResource],
    kits: dict[str, WeaponKit],
) -> dict[str, WeaponKit];
def powerup_shells(world: World, library: AssetLibrary, resources: dict[str, ModelResource]);
