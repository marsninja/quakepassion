# hud

The original status bars, drawn from each game's own 2D art.

Quake: sbar.c's 320-wide status and inventory bars (gfx.wad), with the face,
armor, health and ammo numbers, weapon and ammo inventory, keys, sigils and
powerups. Quake II: the single-player statusbar layout (g_spawn.c) with its
pics/*.pcx fields and icons. Quake III: cg_draw.c's status bar: ammo, health
with the player's head, armor and the crosshair, with 3D model icons
(hud_models.jac) or, without them, the 2D icons (cg_draw3dIcons 0). Each layout is scaled up by a whole factor and
centred, as source ports draw the original virtual screens.

## HudStatus

What the status bar shows, gathered by the game each frame.

## HeadPose

The status bar head's box and angles for one frame: its size in
virtual-screen units, how far left of its slot a damage kick moves it, and
its yaw and pitch in degrees.

## StatusHead

CG_DrawStatusBarHead's glancing state (cg.headStartYaw and the rest).

## StatusHead.pose

CG_DrawStatusBarHead's pose for this frame: glance to a new angle
every 0.1-2.1 s, easing there. For half a second after real damage
(cg.damageTime, which CG_DamageFeedback sets and the spawn health's
count down never does) the head swells from 1.5 times its size and
kicks toward the side the hit came from (cg.damageX).

"if the server was frozen for a while we may have a bad head start
time" (and a new level restarts the clock).

## InventoryRow

One line of Q2's inventory screen (cl_inv.c CL_DrawInventory): the key
bound to "use <item>", the count and the item's pickup name.

## loading_plaque_place

Where a loading plaque of `pic_width` by `pic_height` goes on a screen
drawn at `scale`. Quake centres it in what is left above the status bar's
48 rows ((vid.width - w) / 2, (vid.height - 48 - h) / 2); Quake II in the
whole screen.

## layout_tokens

The tokens of a Q2 layout program (COM_Parse): words split on blanks, with
double-quoted strings kept whole.

## pad_number

A number right-aligned in `digits` columns, as printf's %3i.

## HudRenderer.style

Quake's HUD: 0 is the status bar of sbar.c across the bottom, 1 the
corner HUD of the re-release and the modern ports, which leaves the
view clear: health and armor at the lower left, ammo at the lower
right.

## HudRenderer.corners

Whether Quake draws its corner HUD rather than the status bar.

## HudRenderer.shows_crosshair

SCR_DrawCrosshair's test: the game asks for one and the crosshair cvar
is set.

## HudRenderer.add

Nearest filtering keeps the original pixel art crisp when scaled.

## HudRenderer.forget

Forget one picture (a levelshot gives way to the next arena's).

## HudRenderer.draw_loading_plaque

Q1 gl_screen.c SCR_DrawLoading and Q2 cl_scrn.c SCR_DrawLoading: the
game's loading plaque in the middle of the screen.

## HudRenderer.flush

Draw what is batched before the render state changes.

## HudRenderer.blit

Draw a picture region at screen position and size, with a tint.

## HudRenderer.pic

A picture at its own size in virtual units.

## HudRenderer.view_inset

Screen pixels the status bars cover at the bottom of the view, which
the view weapon is raised by so the bars do not hide it. Quake's status
bar is 48 units of two bars (sbar.c sb_lines 48); its corner HUD and the
later games' HUDs lie over the view and cover none of it.

## HudRenderer.chars

A line in the game's character sheet (Q1/Q2 conchars, Q3 bigchars):
a 16 by 16 grid of cells, `size` pixels wide on screen and `tall` pixels
high (square when 0; Q3's console draws its 8 by 16 small chars).

## HudRenderer.colored_chars

Q3 text with its color escapes (CG_DrawStringExt): `^` and a character
sets the color from g_color_table by its low three bits and takes no
room; `^^` is a caret.

## HudRenderer.draw_notify

The notify lines at the top left (Con_DrawNotify, CG_DrawNotify): Q3's
in its console's small characters with their colour codes. Q3 draws them
over the intermission's menus too.

## HudRenderer.draw_messages

Printed messages where the games put them: the notify lines at the top
left (Con_DrawNotify, CG_DrawNotify), centre prints a third of the way
down (SCR_DrawCenterString, CG_DrawCenterString), and Q3's ammo warning
(CG_DrawAmmoWarning) near the top.

## HudRenderer

---- Quake (sbar.c) ----

---- Quake II (single_statusbar) ----

---- Quake III (cg_draw.c CG_DrawStatusBar, 2D icons) ----

## HudRenderer.q1_number

Sbar_DrawNum: right-aligned big digits, 24 units each; the alternate
(red) set when `alt`.

## HudRenderer.q1_char

A conchars character (8x8 cell of the 16x16 sheet).

## HudRenderer.q1_face

Sbar_DrawFace: the face for the health band, its pain frame, or a
powerup's.

## HudRenderer.q1_crosshair

SCR_DrawCrosshair / Draw_Character: the conchars '+'. The 3D view
fills the whole window, so the glyph's own centre, pixel (4, 5) of its
cell, sits on the aim.

## HudRenderer.draw_q1_corners

The corner HUD: sbar.c's own art and numbers with no bars behind them.
Lower left, the face and health, with the armor above them when there is
any; lower right, the ammo of the weapon in hand, with the keys, powerups
and runes held above it.

What is held, from the right edge leftward: runes, then powerups
and keys.

## HudRenderer.draw_q1

Weapons: selected in the bright set, owned in the normal set.

Ammo counts in the small yellow digits (conchars 18-27).

Keys, powerups and sigils along the right of the inventory bar.

## HudRenderer.q1_text

Draw_String with the conchars sheet.

## HudRenderer.draw_q1_scores

Sbar_SoloScoreboard over sb_scorebar (shown while scores are held or the
player is dead): monsters, secrets, time and the level name.

## HudRenderer.draw_q1_intermission

Sbar_IntermissionOverlay: the level-complete plaque with the time,
secrets and monsters in the big digits, on a centred 320x200 screen.

## HudRenderer.q2_field

SCR_DrawField: right-aligned 16-unit digits of num_ (or anum_).

## HudRenderer.q2_scale

The whole-number scale of Q2's 320x240 virtual screen.

## HudRenderer.draw_layout

cl_scrn.c SCR_ExecuteLayoutString: run a layout program (the help
computer). xl/xr/xv and yt/yb/yv place the cursor from
the left, the right, or the centred 320x240 screen; picn draws a picture;
string/cstring draw conchars text, left-aligned or centred in 320 units
per line; the "2" forms use the alternate (high-bit) characters.

## HudRenderer.hud_string

DrawHUDString: each line centred in 320 virtual units from `x`.

## HudRenderer.draw_q2_inventory

cl_inv.c CL_DrawInventory: inventory.pcx over the view with a
"hotkey ### item" list of what is carried, scrolled to keep the selected
item in view. Other rows use the alternate characters; the selected one
is plain with a blinking cursor beside it.

DISPLAY_ITEMS 17.

## HudRenderer.draw_q2

STAT_FLASHES (P_DamageFeedback): field_3 behind the health number
after a hit to health, behind the armor number after armor took it.

Health: flashes in the alternate digits at 25 or less.

G_SetStats: running power armor shows its cells with i_powershield
(armor_icon), taking turns with worn armor.

STAT_SELECTED_ICON and the picked-up item's icon and name
(STAT_PICKUP_ICON/STRING) for three seconds.

STAT_HELPICON: i_help blinks (level.framenum & 8) while the help
computer has news; otherwise the selected weapon's icon sits there.

A running powerup shows its seconds left and icon (the timer field).

SCR_DrawCrosshair: pics/ch1 centred on the view.

## HudRenderer.q3_field

CG_DrawField: right-aligned 32x48 digits in the given colour.

## HudRenderer.draw_q3

With 3D icons (HudModels) the models take these boxes instead.

CG_DrawPickupItem: the icon and name above the lower left, fading
over three seconds.

The default crosshair (cg_drawCrosshair 4), 24 units square.
