glob Q2_WEAPON_PICS: dict[str, str] = {
    "blaster": "w_blaster",
    "shotgun": "w_shotgun",
    "supershotgun": "w_sshotgun",
    "machinegun": "w_machinegun",
    "chaingun": "w_chaingun",
    "grenadelauncher": "w_glauncher",
    "rocketlauncher": "w_rlauncher",
    "hyperblaster": "w_hyperblaster",
    "railgun": "w_railgun",
    "bfg": "w_bfg",
    "handgrenade": "w_hgrenade",
};

glob Q3_AMMO_ICONS: dict[str, str] = {
    "machinegun": "machinegun",
    "shotgun": "shotgun",
    "grenadelauncher": "grenade",
    "rocketlauncher": "rocket",
    "lightning": "lightning",
    "railgun": "railgun",
    "plasmagun": "plasma",
    "bfg": "bfg",
};

def encoded(library: AssetLibrary, path: str) -> Texture | None;

def load_q1_art(hud: HudRenderer, library: AssetLibrary);

def load_q2_art(hud: HudRenderer, library: AssetLibrary);

def load_q3_art(hud: HudRenderer, library: AssetLibrary);

glob Q3_MEDAL_ART: dict[str, str] = {
    "accuracy": "accuracy",
    "impressive": "impressive",
    "excellent": "excellent",
    "gauntlet": "gauntlet",
    "frags": "frags",
    "perfect": "victory",
};
def load_character_icons(hud: HudRenderer, library: AssetLibrary, keys: list[str]);
def load_levelshot(hud: HudRenderer, library: AssetLibrary, map_name: str);
def load_hud_art(hud: HudRenderer, library: AssetLibrary, game: str);

glob Q3_AMMO_MODELS: dict[str, str] = {
    "machinegun": "models/powerups/ammo/machinegunam.md3",
    "shotgun": "models/powerups/ammo/shotgunam.md3",
    "grenadelauncher": "models/powerups/ammo/grenadeam.md3",
    "rocketlauncher": "models/powerups/ammo/rocketam.md3",
    "lightning": "models/powerups/ammo/lightningam.md3",
    "railgun": "models/powerups/ammo/railgunam.md3",
    "plasmagun": "models/powerups/ammo/plasmaam.md3",
    "bfg": "models/powerups/ammo/bfgam.md3",
};
def load_q3_models(models: HudModels, library: AssetLibrary);
