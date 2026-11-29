# traversal

Shared swept-contact traversal, with map-defined destinations and launches.

## touches_volume

Whether a body touches a trigger volume. Triggers touch by bounding boxes
(SV_TouchLinks, with SV_LinkEdict's one-unit margin on each box); the volume's
bounds are its brushes grown by the standing player box, so a body of another
size shifts them by the difference.

## sweeps_volume

Whether a body's box, moving from `start` to `finish`, touches a trigger
volume anywhere on the way: the moving box against each volume box, as
touches_volume grows them, by the slab test.

## MONSTER_SWEEP_LIMIT

A monster moving farther than this in one tick was placed, not moved.

## monster_touches

A monster's own touch box: Q1/Q2 walkers are 32 wide up to 32 above their
origin; the large hull (and anything wider) reaches 64. The box is swept from
where the monster was last checked, so a fast monster (a leaping fiend, a
charging mutant) cannot pass through a thin trigger between two ticks.

## teleport_flash

The flash where a teleport lands (Q1 TE_TELEPORT's R_TeleportSplash, Q2
CL_TeleportParticles; see particles.jac teleport_splash).

## TraversalTick.begin

Uses open named teleporters even while the player flies, so monster
teleport-ins keep working.

## TraversalTick.touch

Q1 tele_touch: a named teleporter only works just after it is used.

Whatever occupies the ball's spot is telefragged: the boss, or the
player inside solid rock.

g_misc.c TeleportPlayer: EV_PLAYER_TELEPORT_OUT where it left.

Q1 triggers.qc teleport_touch: teleport_time = time + 0.7. Q3
g_misc.c TeleportPlayer: pm_time 160 with PMF_TIME_KNOCKBACK,
so the exit speed is not rubbed off by the ground.

Q1 spawn_tfog, Q2 EV_PLAYER_TELEPORT, Q3 TELEPORT_OUT and _IN.

Whoever already stands at the destination is telefragged.

Q3 BG_TouchJumpPad: the boing and the jump grunt once per contact;
Q1/Q2 trigger_push_touch: windfly at most every 1.5 seconds.

## TeleportMonsters

Monsters in teleporters and pushes. Q1 teleport_touch sends any living
monster (unless PLAYER_ONLY) to the destination facing its angle, alert state
kept; a named teleporter works only just after its use, when teleport_use's
force_retouch catches monsters already waiting inside. spawn_tdeath: arriving on
the player kills the monster itself, other monsters there are telefragged.
trigger_push_touch (Q1, Q2) launches monsters and grenades as it does players.

## TeleportMonsters.settle

Where each monster stands now starts its next sweep.

## TeleportMonsters.arrive

A teleported monster leaves the step it was taking behind.

tdeath_touch: a monster teleporting onto the player explodes itself.

## load_traversal

Load the level's teleporters and pushes; the trigger collision map their
volumes are cut from, whose hull graphs the level's teardown destroys
(Level.triggers).

A teleporter's `delay` only delays its own targets (SUB_UseTargets).

Passion casts Quake's teleporters (info_teleport_destination).

Q1 teleporters take monsters unless PLAYER_ONLY; Q1/Q2 pushes take
anything alive. Q2 teleporter_touch and Q3 are players-only here.

Passion's levels place Quake's destinations among the others.

Q1 play_teleport: one of five r_tele sounds at the arrival.

A jump pad (Quake III's, and Passion's that are cast as one):
aimed so the body's arc tops out at its target.
