# weapons

Weapon descriptions shared by game rules, pickups and combat simulation.

## WeaponRule.game

Whose rules the weapon follows (its shots, sounds and models), the
number key that takes it up where several share one (a Passion
level's arsenal; 0: its slot), the inventory kind that says it is
held ("": weapon_<key>), and its slot in its own game.

## WeaponRule.muzzle

Where shots leave, from the eye: x units along the aim, y to the right
and z up in the world (Q1 weapons.qc's launch origins, Q2 p_weapon.c's
P_ProjectSource offsets, Q3 g_weapon.c CalcMuzzlePoint). With
`muzzle_level` the reach along the aim moves the muzzle sideways only
(Q1 FireBullets sets the height by itself). `muzzle_alternates` mirrors
the sideways offset on every other shot (Q1 player_nail1 and
player_nail2: W_FireSpikes(4), then (-4)). `muzzle_jitter` moves each
shot at random up to that far sideways and up or down (Q2
Chaingun_Fire), and `muzzle_orbit` carries the muzzle round a circle of
that radius, a sixth of a turn a shot (Q2 Weapon_HyperBlaster_Fire).

## ViewWeaponRule

A first-person weapon's model and animation. Frames step ten a second,
as Q1's player think functions set weaponframe and Q2's Weapon_Generic steps
ps.gunframe each server frame. `fire_first` is the first frame shown after a
shot (Q2 fires on FRAME_FIRE_FIRST and the fire function steps past it in the
same frame), `fire_last` the last before the idle frames. While the trigger
holds, a continuous weapon cycles `loop_first` to `loop_last` instead of
running on (Q1 player_nail and player_light, Q2 Machinegun_Fire, Chaingun_Fire
and Weapon_HyperBlaster_Fire); let go, Q1's goes straight back to its idle
frame (player_run), Q2's runs on to its idle frames, the chaingun skipping
from `release_skip` to them. `swings` offsets alternate attacks, one taken per
shot (Q1 W_Attack's four axe swings). The idle frames loop, holding at each of
`pause_frames` fifteen steps in sixteen (Q2's rand()&15 fidget pauses).
`blend_frames` draws each frame blended from the last over its tenth of a
second, as Q2's client lerps gun frames and Q3's hand follows the torso. A
shot kicks the Q2 view (kick_origin, kick_angles) `kick_back` units against
the aim, up to `kick_shake` units each way and `kick_twist` degrees
([pitch, yaw, roll]) at random.

## ViewWeaponRule.lower_first

The switch: frames played while the weapon lowers and while it rises,
at `switch_rate` frames a second (-1 for none).

## ViewWeaponRule.game

The game whose archive holds the model, and its slot there.

## PASSION_SLOT_BASE

Where a game's weapons are numbered in a Passion level's arsenal: each
keeps its own slot after its game's base, so no two share a number.

## owned_kind

The inventory kind that says a weapon is held.

## switch_frame

The frame of a weapon `elapsed` seconds into lowering (or raising), or -1
when it has no such frames: Q2 Weapon_Generic's WEAPON_DROPPING and
WEAPON_ACTIVATING frames, Q3 CG_MapTorsoToWeaponFrame's hand frames for
TORSO_DROP and TORSO_RAISE.

## grenade_frame

Q2 Weapon_Grenade's frames while a hand grenade is cooked and thrown:
priming 1-10 over the second before it is live, 11 held, 12 let go, then
the throw to 15 over `thrown` seconds; -1 once it is back to idling.

## GunAnimation

A first-person weapon's running animation (ViewWeaponRule): the frame
shown, the one before it and when it was stepped to. Cosmetic: it follows
the combat state's shots and trigger and never changes them.

## GunAnimation.ready

Readied at `seconds` (a switch finished, a level loaded): idling from
the first idle frame.

## GunAnimation.shot

A shot at `seconds`. A continuous weapon already cycling keeps its
cycle; anything else starts its firing frames, the axe on a swing chosen
at random (a cosmetic stream, not the game's).

## GunAnimation.advance

Step to `seconds`, a frame each tenth of a second; `held` is whether
the trigger is held.

Still shooting: a continuous weapon fires every step it cycles.

## GunAnimation.share

How far the shown frame has come from the one before, for weapons
that blend them (else all the way).
