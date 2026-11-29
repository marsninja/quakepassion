# mover_ramp

Quake II's accelerated moves (g_func.c Think_AccelMove): a mover whose
accel or decel differs from its speed thinks every 0.1 s frame, ramping its
per-frame distance up by `accel` from rest and down by `decel` into its stop.
Q2 func_plat always ramps (accel and decel 5 by default); doors and
func_water only when their accel or decel is authored. Rotating doors and
trains keep a constant speed, as in the original. Distances here are units
per 0.1 s frame, as in moveinfo_t.

## MoverRamp

moveinfo_t's acceleration state for one mover.

## MoverRamp.heading

The direction this ramp was planned for (0 at rest) and the time
left in the current 0.1 s frame.

## q2_mover_ramp

SP_func_plat / SP_func_door / SP_func_water: the ramp a Q2 mover's
`accel` and `decel` ask for, or None for a constant-speed move. Plats scale
the authored values by 0.1 and default to 5; doors default to their speed,
which makes the move constant (Move_Calc's check). The same 0.1 scaling
turns a door's authored values into per-frame units.

## acceleration_distance

AccelerationDistance: how far a ramp at `rate` takes to reach `target`.

## calc_accelerated_move

plat_CalcAcceleratedMove: the top speed this move can reach and where
deceleration must begin.

## accelerate

plat_Accelerate: the per-frame distance for the coming frame.

Decelerating.

At full speed and due to start decelerating during this frame.

Accelerating.

Crossing into deceleration within this frame: average the speeds.

## accel_think

Think_AccelMove, once per frame: plan from rest, pick the next frame's
distance, and finish the move exactly when it fits in one frame (Move_Final).

## ramp_step

Units the mover travels this tick, heading `direction` (1 or -1) with
`remaining` units to go at top speed `speed` units a second. A new heading
starts a move from rest (Move_Calc), whose first think comes a frame later.

## ramp_rest

A mover at rest: the next move plans from standstill.
