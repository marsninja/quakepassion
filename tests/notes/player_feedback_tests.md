# player_feedback_tests

The player's own weapons, damage and movement: knockback, rocket jumps,
jumping, falling, weapon handling, trails, explosions and view feedback.

## test knockback follows each game's rules

Q1 T_Damage: a monster's hit pushes the player dir * damage * 8.

Q1 monsters are not pushed by the player's shots.

Q2 fire_rail: kick 250 on a 100-mass soldier is 1250 u/s.

Q3 G_Damage: a 100 point rail pushes a bot 500 u/s along the shot.

## test own rockets launch the player: Q2 1600 per mass, Q3 before halving

A rocket bursting on the floor under the player's feet.

120 - 0.5 * 24, halved: 54 points, * 8.

Inside the box: all 100 points push 500 u/s; damage is halved.

## test Q2 PMF_TIME_LAND holds off a jump just after a hard landing

Holding jump through the wait jumps once it runs out.

## test picked-up weapons switch per game; empty weapons refuse; cycling skips them

From the shotgun forward: the rocket launcher lacks ammo, so the axe.

## test Q1 Thunderbolt discharges under water; beams and rails leave trails

CL_RailTrail is particles: the blue spiral round a grey core.

## test missiles burst into each game's explosion

Q3's burst sounds with CG_MissileHitWall's hit, not the explosion.

## test a player killed past the gib health gibs with each game's sound

Just past zero is an ordinary death.

Q1 GibPlayer: a telefrag's own sound.
