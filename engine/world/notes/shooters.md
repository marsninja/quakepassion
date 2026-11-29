# shooters

Map traps that launch world-owned projectiles.

Q1 trap_spikeshooter fires when used and trap_shooter repeats every `wait`
(misc.qc): spikes at 500 u/s for 9 damage, superspikes 18, enforcer lasers at
600 u/s for 15. Q1 misc_fireball lobs lava balls (20 damage) at random
intervals up to five seconds. Q3 shooter_grenade/rocket/plasma fire when used,
with the `random` spread of g_misc.c Use_Shooter.

## move_direction

SetMovedir: angle -1 is up, -2 is down, otherwise `mangle` or `angle`.

## load_shooters

g_target.c SP_target_blaster: 1000 u/s, 15 damage by default.
