# weapon_tests

## holding_weapon

A player holding `game`'s weapon `key` with ammunition for it.

## missile_start

Where the missile of one shot of `game`'s `key` starts, from the eye of a
player looking along +x: [ahead, to the right, up].

## test missiles leave each game's own muzzle, not the eye

Q1 weapons.qc: W_FireRocket 8 ahead and 16 above the origin (6 below
the eye), W_FireGrenade the origin itself, W_FireSpikes 4 to the right
and then 4 to the left, W_FireSuperSpikes neither.

Q2 p_weapon.c P_ProjectSource: 8 to the right and 8 below the eye; the
blaster 24 ahead, the launchers and the BFG 8.

Weapon_HyperBlaster_Fire carries the bolt round a 4-unit circle.

Q3 g_weapon.c CalcMuzzlePoint: 14 ahead of the eye for every weapon.

## test a Q3 missile starts 50 ms into its flight and a walled-off muzzle fires from the eye

MISSILE_PRESTEP_TIME: 900 units a second for 10 + 50 ms from the muzzle.

A wall between the eye and the muzzle: the rocket starts at the eye and
goes off against the wall.

## test Q2 bullets and slugs are traced from the gun, beside and below the eye

fire_rail from P_ProjectSource's (0, 7, viewheight - 8): the slug runs
parallel to the aim and strikes 7 to the right and 8 below it.
