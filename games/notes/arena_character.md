# arena_character

Q3 player characters: their tagged part models, animation table and sounds,
and the weapons they hold, loaded as the original client registers them.

## Q3_HELD_WEAPONS

The world models each held weapon uses, and cg_weapons.c CG_RegisterWeapon's
muzzle flash light colours.

## player_part

tr_image.c RE_RegisterSkin and tr_model.c R_LoadMD3 lowercase the
surface names on both sides ("Skirt" is skinned as "skirt").

A surface whose shader has nothing to draw (hunter's harpy feathers,
`surfaceparm nodraw` alone) is left out.

tr_mesh.c R_AddMD3Surfaces: a surface the skin does not name draws
with the default shader.

## CharacterRig

A Q3 character as CG_ParseAnimationFile reads it: the three part models,
the animation table (`animations` rows are [first, count, fps] as listed; the
clips are the client's, with legs frames shifted past the torso-only ones),
its footstep sound type, the head icon's `headoffset` and whether the legs
(`fixedlegs`) or torso (`fixedtorso`) keep still instead of turning.

## Q3_FOOTSTEP_NAMES

cg_main.c footstep sound names by animation.cfg footsteps type.

## character_rig

Legs-only sequences skip the torso-only frames lower.md3 lacks.

## AnimationSettings

What CG_ParseAnimationFile reads from animation.cfg: the keywords before
the frame table (footsteps, headoffset, sex, fixedlegs, fixedtorso) and the
frame rows as [first, count, looping, fps].

## shared_resource

The world's shared model resource for `key`, registered once.

## character_body

A body for one character, wearing its shared part models. `key` is
"q3:models/players/<model>:<skin>"; each part adds ":lower", ":upper" or
":head".

## weapon_kits

Every weapon's world models (cg_weapons.c CG_RegisterWeapon: the gun, and
its _barrel and _flash models where they exist), shared by every body.

## powerup_shells

Q3's powerup shaders (quad, regeneration and battle suit shells and the
invisibility shader, cg_main.c CG_RegisterGraphics) as model resources the
renderer draws bodies and weapons with.
