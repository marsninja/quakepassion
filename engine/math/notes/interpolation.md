# interpolation

Render interpolation between fixed physics ticks.

The simulation advances in fixed ticks (App.physics_clock, 120 a second)
while frames are drawn as fast as the display allows, so a frame usually
falls between two ticks. Drawing each body where the last tick left it makes
everything judder; instead every moving body remembers where it stood when
the tick in progress began (`TickPose`, captured at each tick boundary by
engine/world/motion.jac CaptureMotion) and a frame draws it `alpha` of the way
from there to where the tick left it (`TickBlend`), one tick behind the
simulation. The originals draw between their last two updates the same way:
Q1 CL_RelinkEntities (cl.lerpfrac), Q2 CL_AddPacketEntities (backlerp) and
Q3 CG_InterpolateEntityPosition (cg.frameInterpolation).

A body that moved further in one tick than anything can travel teleported (or
respawned) and is drawn where it is: Q1 CL_RelinkEntities assumes a
teleportation, not a motion, when an axis changed by more than 100 units.

## TickPose

Where a body stood, and how it faced (radians), when physics tick `tick`
began. A body made during a tick has none yet (tick -1).

## TickPose.capture

Copied into the pose's own vector (every body, every tick): nothing
then moves the pose along with the body.

## TickPose.settle

Draw the body where it is until the next tick boundary: after a move
the simulation made between ticks (noclip flight, a teleport).

## TickBlend

The moment a frame shows: `alpha` of the way through the last physics
tick run (`tick`). The default shows every body where it is.

## TickBlend.share

How far from its tick-start pose to draw a body now at `now`: all the
way unless the pose was captured when the last tick began and the body
moved like a body rather than a teleport.

## TickBlend.place

Where to draw a body now at `now`.

A body that stood still through the tick is where it is.

## TickBlend.turn

The yaw to draw a body with: the shorter way round from its tick-start
yaw (Q1 CL_RelinkEntities, Q2 LerpAngle).

## lerp_radians

`share` of the way from angle `start` to `finish` (radians), the shorter
way round.
