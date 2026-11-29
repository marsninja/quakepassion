# viewweapons

Original first-person asset and animation ranges, independent of damage rules.

## view_weapons

A game's guns as held in view; a Passion level's are all three games',
numbered as its arsenal is (passion_slot).

## game_view_weapons

player.qc's weaponframes: the axe swings through 1-4 (player_axe,
player_axec) or 5-8 (player_axeb, player_axed), W_Attack choosing
one of the four at random; the shotguns (player_shot) and the
launchers (player_rocket) run 1-6; the nailguns (player_nail) cycle
1-8 and the thunderbolt (player_light) 1-4 while the trigger holds,
player_run putting the weapon back to frame 0 once it is let go.

p_weapon.c Weapon_Generic: FRAME_ACTIVATE_LAST, FRAME_FIRE_LAST,
FRAME_IDLE_LAST and FRAME_DEACTIVATE_LAST. Weapon_Grenade has no
activate or deactivate frames.

Each weapon's pause_frames; one on FRAME_IDLE_LAST never holds, as
Weapon_Generic wraps to FRAME_IDLE_FIRST first. Weapon_Grenade
pauses on 48 before wrapping.

A shot shows FRAME_FIRE_FIRST + 1: the fire function steps
past the frame it fired on.

The fire functions' kick_origin: Blaster_Fire, the shotguns and
launchers push back 2 units, the railgun 3; the machinegun and
chaingun shake 0.35 units and 0.7 degrees (the machinegun's
pitch is its climb, the weapon punch).

Machinegun_Fire alternates 4 and 5 while the trigger holds.

Chaingun_Fire spins up to 21, then cycles 15-21; let go, it
jumps from 14 to idle or winds down through 22-31.

Weapon_HyperBlaster_Fire goes back from 12 to 6.

CG_MapTorsoToWeaponFrame: the hand's frames 6-14 follow
the torso's 20 fps TORSO_DROP (5) and TORSO_RAISE (4).
