# hud_art

Load each game's original status bar art into the HUD renderer.

## load_q1_art

Sbar_IntermissionOverlay's plaques and the console background
(Draw_ConsoleBackground) live outside the WAD.
SCR_DrawLoading's plaque is another.

## load_q2_art

Pickup and selected-item icons, and the console characters.

The help computer and inventory backgrounds, the status bar's damage
flash field, help and power armor icons, and crosshair 1.
SCR_DrawLoading's plaque is pics/loading.pcx.

## load_q3_art

The console shader's two stages (a missing .tga loads as .jpg, as
R_FindImageFile does).

The scoreboard's tabs and bot skill marks (cg_main.c), the medals, and
the postgame menu's font and buttons (ui_sppostgame.c).

## Q3_MEDAL_ART

The medal art for each award.

## load_character_icons

Each character's scoreboard icon (cg_players.c: icon_<skin>.tga, or the
default skin's), as the pic "icon:<key>" for a body keyed
"q3:models/players/<model>:<skin>".

## load_levelshot

cg_info.c CG_DrawInformation's pictures for the arena about to load: its
levelshot (menu/art/unknownmap when it has none) and the levelShotDetail
shader's texture laid over it. A .tga that is missing loads as .jpg, as
R_FindImageFile does.

## load_hud_art

Fill `hud` with the art of `game`; leaves it unready when the art is missing.

## Q3_AMMO_MODELS

bg_misc.c ammo world models by weapon.

## load_q3_models

The models for Q3's 3D status bar icons: each weapon's ammo box, the yellow
armor (cgs.media.armorModel) and Sarge's head.
