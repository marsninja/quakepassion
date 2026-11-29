# map_mechanics_tests

## test directional triggers only fire for players facing along them

InitTrigger: angle 0 means no facing; 90 requires facing +Y.

## test repeatable shootable triggers keep damage and rearm after their wait

Q1 e1m1's planet: a health 1 trigger_multiple raises a bridge that sinks
again after three seconds, so it must fire every time it is shot.

T_Damage: damage short of a kill is not healed.

multi_trigger: no damage until multi_wait restores the health.

## test Q2 targets explode, quake, update the help computer and fire lasers

Use_Target_Help is silent; the news beeps on the level's next frame
that is a multiple of 64 (tests/q2_presentation_tests.jac).

## test cross-level flags persist through a unit and gate their targets

Keys survive a single-player unit change; only Q1 strips them.
