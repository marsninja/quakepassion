# light_effects

The dynamic lights of one frame, as each game's client makes them.

Q1 (cl_main.c CL_RelinkEntities, cl_tent.c CL_ParseTEnt) lights are white:
EF_MUZZLEFLASH (200 + rand&31, minlight 32, a tenth of a second), EF_ROCKET
models in flight (200), EF_DIMLIGHT on the enforcer's laser and on a player
holding the quad or pentagram (200 + rand&31), and TE_EXPLOSION (350,
shrinking 300 a second, half a second). Q2 (cl_fx.c CL_ParseMuzzleFlash and
CL_ParseMuzzleFlash2, cl_ents.c CL_AddPacketEntities, cl_tent.c
CL_AddExplosions) lights are coloured: muzzle flashes by weapon, EF_ROCKET,
EF_BLASTER and EF_HYPERBLASTER yellow, EF_BFG green (with bfg_lightramp as it
bursts), explosions 350 times their fading alpha. Q3 (cg_weapons.c) has the
weapon's flash colour at 300 + rand&31, the rocket's 200 in flight, 300 for
rocket and grenade explosions held for half their life then fading, and the
quad's blue 200 + rand&31 (cg_players.c CG_PlayerPowerups).

The world and model shaders hold eight lights, so the eight nearest the
viewer are kept. Radii that the originals jitter with rand()&31 take a
cosmetic roll from the light's position, never gameplay random numbers.

## DYNAMIC_LIGHT_LIMIT

The lights the world and model shaders hold at once.

## light_jitter

rand()&31, as a cosmetic roll from where the light is.

## missile_light

The light a missile carries in flight, or None: Q1 EF_ROCKET models
(missile.mdl, lavaball.mdl) and the enforcer laser's EF_DIMLIGHT; Q2
EF_ROCKET, EF_BLASTER and EF_HYPERBLASTER, and EF_BFG (bfg_lightramp over
its burst, a frame a tenth of a second); Q3 missileDlight (the rocket).
`origin` is where the frame draws the missile.

## explosion_light

An explosion's light at its age, or None: Q1 TE_EXPLOSION's dlight (350,
decaying 300 a second, gone at half a second); Q2 CL_AddExplosions (its
light times the explosion's alpha, (16 - frame) / 16 a tenth of a second at
a time); Q3 CG_AddExplosion (full for the first half of its life, then
fading).

## player_flash

The player's muzzle flash while it shows: Q1 EF_MUZZLEFLASH from 16 up and
18 ahead of the origin; Q2 CL_ParseMuzzleFlash 18 ahead and 16 right, in its
weapon's colour (the chaingun's by how many rounds this frame fired); Q3 the
weapon's flashDlightColor at the flash.

The flash of the gun held: a Passion player's is its own game's.

The view is 22 above the origin (view_ofs); the flash 16 above it.

Passion: a warm flash ahead of the eye.

## opponent_flash

A monster's or bot's muzzle flash while it shows: Q1 EF_MUZZLEFLASH
(white), Q2 CL_ParseMuzzleFlash2 (the flash's colour), both 200 + rand&31
with minlight 32; a Q3 bot's weapon flash as the player's.

## powerup_light

A powered-up actor's own light: Q1 CheckPowerups gives the quad and the
pentagram EF_DIMLIGHT (at the origin, 200 + rand&31); Q3 the quad a blue
200 + rand&31.

## combat_lights

This frame's dynamic lights, on lit bodies where the frame draws them
(`blend` of the way through the last physics tick).

The shaders hold eight: keep the nearest the viewer.

With no lights, keep the same empty list: models keep the light they
were given (Lighting.light_model holds it while the lights stand).
