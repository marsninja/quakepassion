# models

Visual components and shared model resources attached to world entities.

## Visual

How an entity is drawn: its offset from the entity, animation frames,
spin and bob, and its MODEL_LIGHT flags (lighting.jac: Q2 RF_GLOW on bonus
items, RF_FULLBRIGHT...).

## Visual.light

The model light last built for this visual (Lighting.light_model).

## ModelDraw.entity_color

refEntity_t shaderRGBA, for rgbGen entity stages; none is black.

## PLAYER_COLOR1

cg_players.c CG_ColorFromString of the default "color1 4" and "color2 5":
the red of a player's railgun flash (CG_AddPlayerWeapon) and rail core, and
the magenta of the rail's spiral (CG_RailTrail).

## POWERUP_BODY_SHELLS

Q3 powerup shaders (cgs.media.quadShader and friends), registered as model
resources named "shader:<shader>"; each pushes the surface out by its own
deformVertexes wave. Bodies and weapons use different ones.

## powerup_shaders

CG_AddRefEntityWithPowerups (and CG_AddWeaponWithPowerups for a weapon):
the shaders one model is drawn with. An invisible player is only the
invisibility shader; otherwise the model itself ("") then a shell per
powerup, the regeneration one flashing a tenth of the time.

## AnimationClip

A Q3 animation.cfg sequence (cg_players.c animation_t): its frames, the
looping tail, seconds per frame, and whether it plays backwards.

## LerpFrame

cg_players.c lerpFrame_t: one body part's running sequence, the frames it
blends between, and the swing state of its yaw and pitch.

## WeaponKit

One weapon's world models (cg_weapons.c weaponInfo_t): the gun, its
optional spinning barrel and muzzle flash, the flash's light colour, and
whether it flashes for as long as it fires (lightning gun, gauntlet).

## KitPart

A kit's models by role: "weapon", "barrel" or "flash".

## PlayerRig

A Q3 player body drawn the way CG_Player does: legs, torso and head are
separate MD3 models, each running its own animation, joined every frame
through tag_torso and tag_head, with the held weapon on tag_weapon, its barrel
on tag_barrel and the muzzle flash on tag_flash. Angles are Quake degrees
[pitch, yaw, roll]: the legs' are absolute, the torso's relative to the legs
and the head's relative to the torso (CG_PlayerAngles).

## Wears

A rig's part models by role: "lower", "upper" and "head".

## Holds

The weapon a rig holds.

## RIG_FLASH_TIME

cg_weapons.c MUZZLE_FLASH_TIME, a little longer so a frame always shows it.

## lerp_tag

R_LerpTag: a tag between two frames. Axes are blended, not renormalized.

## Placement

CG_PositionEntityOnTag (no `local`) and CG_PositionRotatedEntityOnTag: a
child placed on its parent's tag, optionally turned first by its own axes.

## GatherModels

Collect visible models. Items spin on the shared world clock and may bob,
as every client did (Q1/Q2 autorotate, Q3 cg.autoAngles and item bobbing).

## GatherModels.blend

Where between the last two physics ticks the frame falls.

## GatherModels.begin

Only areas holding entities (most BSP leaves hold none).

## GatherModels.area

SV_BuildClientFrame and SV_AddEntitiesVisibleFromPoint: nothing is
sent from an area that closed area portals seal off from the view.

Entities removed without move_to_area leave a stale count; fix it.

## GatherModels.add_part

One model draw per powerup shader.

## GatherModels.add_rig

CG_Player: legs, torso, head, gun, barrel and flash for one rig, each
with its carrier's powerup shaders.

Dead players hold nothing (player_die drops the weapon).

Impulse flashes last MUZZLE_FLASH_TIME; the lightning gun and
gauntlet flash for as long as they fire.

CG_AddPlayerWeapon colours only the railgun's flash; the gun
itself keeps a cleared shaderRGBA outside the first-person view.

## GatherModels.entity

Lit from where the simulation holds it, which changes at most once
a tick, rather than from the drawn (interpolated, bobbing) origin
that changes every frame and would retrace its light each time.
