# rotators

Continuously moving brush models: Q2/Q3 func_rotating, Q3 func_bobbing and
func_pendulum. Each is a `Rotator` node whose pose is a function of its own
clock, so saves only need that clock and the on/off state.

Poses follow the originals: func_rotating turns at `speed` degrees a second
(g_func.c SP_func_rotating), bobbing and pendulum motion are TR_SINE
trajectories (g_mover.c SP_func_bobbing / SP_func_pendulum). Riders and what
the mover swings into are carried round its origin in their own boxes (SV_Push,
G_MoverPush, engine/world/pusher.jac). A blocked Q2 func_rotating hurts the
obstacle by `dmg` and waits, a Q3 one only waits, and bobbing and pendulum
movers kill what they meet and never stop.

## Rotator.pose

Translation and orientation at time `t` on this mover's clock.

## yaw_step

The turn of a pose about the vertical, in degrees, from `a` to `b`, the
short way round (SV_Push's amove[YAW]).

## RotatorTick.advance

G_MoverPush: bobbing and pendulum movers (TR_SINE) kill what they
meet and are never blocked.

Q2 rotating_blocked hurts what stops it; Q3's func_rotating has
no blocked function and only waits.

Q2 TOUCH_PAIN: any contact with a turning blade hurts.

## load_rotators

Default yaw; X_AXIS (4) rolls, Y_AXIS (8) pitches; REVERSE (2) in Q2.

X_AXIS (1) and Y_AXIS (2); the default bobs vertically.

SP_func_pendulum: fabs(r.mins[2]), at least 8. A model with an
origin brush stores its bounds relative to that origin.
