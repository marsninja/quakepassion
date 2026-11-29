# viewweapon

Camera-relative original weapons using the shared animated model renderer.

## RAILGUN_REFIRE

The railgun's weaponTime after a shot, over which cg_weapons.c
CG_AddPlayerWeapon brings its glow back.

## ViewWeapon.light

The gun's model light, held between frames (Lighting.light_model).

## ViewWeapon.upload

Each gun from its own game's archive (a Passion level holds all three).

The powerup shaders the gun may be drawn with.

## ViewWeapon.draw

`view` places and turns the gun (each game's own rule, view_sway.jac);
`lift` raises the weapon by that fraction of the screen height, so a
weapon drawn at the bottom of the view sits above an opaque status bar.

A change the combat state announced plays its lowering and
raising; any other (a load, a respawn) just shows the weapon.

CG_AddPlayerWeapon turns each flash a random few degrees.

cg_weapons.c CG_MachinegunSpinAngle: 0.9 degrees a millisecond while
firing, coasting to a stop over a second.

Q2 WEAPON_DROPPING then WEAPON_ACTIVATING, Q3 WEAPON_DROPPING then
WEAPON_RAISING: the old weapon lowers, then the new one rises; Q1
changes at once.

The Q3 gun rides the hand's tag_weapon, between hand frames.

Compress clip-space depth to the near 30%, preserving self-occlusion.
Flush on both sides so the world and HUD retain their own projection.

Shift clip-space y by the lift (in NDC, twice the screen fraction).

Lit where the frame's view is (the gun entity's origin), as a view
weapon: Q1 at least 24, Q2 and Q3 RF_MINLIGHT.

CG_AddPlayerWeapon: the view gun's shaderRGBA is white, but a railgun
between shots (WEAPON_FIRING, weaponTime running down from 1500 ms)
glows from black back to magenta; its flash takes the player's color1.

One model pass for the gun, its barrel and flash, under this projection.

CG_AddWeaponWithPowerups: invisible, or plain plus powerup shells.

The muzzle flash on tag_flash: MUZZLE_FLASH_TIME after a shot,
or all the while the lightning gun or gauntlet fires.

## ViewWeapon.rule_for

The view rule of the weapon in `slot`, if it has one.
