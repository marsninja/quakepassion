# hud_models

Q3's 3D status bar icons (cg_draw3dIcons 1, the default): the held
weapon's ammo box swinging, the armor spinning and the player's head glancing
about, each drawn by CG_Draw3DModel with a 30 degree view of the model alone.
Each icon renders into a small offscreen target that is then drawn into the
status bar.

## icon_projection

A symmetric perspective: fov_x = fov_y = 30 degrees, as CG_Draw3DModel sets.

## head_view

CG_DrawHead: centre a head model and back off until it nearly fills the
box, then apply its animation.cfg `headoffset` (per-model tweaking).

## HudModels.set_head

The status bar's head (the player's), placed as CG_DrawHead does.

## HudModels.draw

CG_DrawStatusBar's 3D icons over the Q3 status bar laid out by `hud`.

## HudModels.icon

CG_Draw3DModel: render `model` at `origin` turned by (yaw, pitch)
degrees, seen from the origin along +x, into the box at (x, y) of `size`.

Leave the framebuffer before EndMode3D: raylib restores the screen's
HiDPI scale only when it ends 3D mode on the window's framebuffer.

Framebuffer images are stored bottom row first.

The target owns this texture; the HUD must not unload it.
