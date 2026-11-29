# monster_move

Monster movement as the originals' monsters move (Q1 sv_move.c, Q2
m_move.c): once a 0.1 s frame a monster takes one whole step of that frame's
distance, or none of it.

- `WalkMove` is Q1 PF_walkmove / Q2 M_walkmove: one SV_movestep along a yaw.
- `MoveToGoal` is Q1 SV_MoveToGoal / Q2 M_MoveToGoal: keep heading at
  `ideal_yaw` while SV_StepDirection succeeds, else pick one of eight compass
  headings in SV_NewChaseDir.

Both are spawned on the monster and move it at once, as the C does. Steps are
traced against the world and against the other solid bodies of a `StepSpace`
(living monsters and the player), so bodies block each other. The engine
simulates at 120 Hz, so the caller then hands the frame's step to
`MonsterBody.stride`, which carries the drawn body from where it stood to
where the step ended over the frame's ticks; `standing` is where its box
already is for every other step.

## STEPSIZE

sv_move.c / m_move.c STEPSIZE: the rise or drop one step may take.

## NO_DIRECTION

SV_NewChaseDir's DI_NODIR.

## anglemod

An angle in degrees brought into 0-360 (anglemod).

## vectoyaw

Q1 PF_vectoyaw / Q2 vectoyaw: the yaw of a direction in whole degrees,
0-359, and 0 for no direction.

## MonsterBody

A body that moves by monster steps (Q1/Q2 MOVETYPE_STEP): its box, the
direction it is chasing in and the step it is part-way through.

## MonsterBody.own_hull

Moves with its own box (rule width and hull) rather than the player's:
set for monsters on their own game's maps.

## MonsterBody.ideal_yaw

ideal_yaw in degrees, FL_PARTIALGROUND, AS_SLIDING and the side it
slides to (lefty), and the random stream SV_MoveToGoal and
SV_NewChaseDir draw their rand() from (0 until it is seeded).

## MonsterBody.stride_to

The step being carried: where the body ends up (`pos` at the end of
the step), how long the carry has left, and where the last carried
tick left the body, so a move made by anything else (a lift, a knock)
is told apart and kept.

## MonsterBody.turn_to

The yaw the steps have turned the body to, in degrees (angles[YAW]),
and the drawn yaw the last carried tick left, in radians.

## MonsterBody.step_due

Set as a walk or run cycle is entered: its first frame thinks a tick
later, once the systems that give a newly alerted monster its goal
have run.

## MonsterBody.step_frame

The last frame of the pain or death it is playing whose step it has
taken, so that each frame steps once.

## MonsterBody.standing

Where the body is for every step's purposes, as a `pos`: where the
step it is being carried through ends (SV_movestep moved it at once).

## MonsterBody.shifted

Whether something other than the carry has moved the body since the
last carried tick.

## MonsterBody.facing

The body's yaw in degrees, 0-360, as its steps turn it: the yaw the
last step left unless something else has turned the body since.

## MonsterBody.settle

Finish the step being carried at once, before anything that needs
the body where it really is: its next step, a fall or a knock.

## MonsterBody.stride

Hand a frame's step to the ticks: the steps moved the body from
`start` to where it now is, and turned it to `turn_to`; put the drawn
body back at `start` and carry it there over `seconds`.

Nothing to carry: the body is where and how the frame left it.

## MonsterBody.advance

One tick of the carry: the body covers its share of what is left of
the step and of the turn, ending exactly on both.

Carried or pushed by something else: the step still ends as
far ahead of the body as it did.

## MonsterBody.solid_box

The box other bodies' steps are stopped by, where the body stands.

## StepSpace

What one monster's steps are traced against, gathered when its frame
thinks: the collision view of its own box, the box whose corners
SV_CheckBottom tests (`mins`..`maxs` about the origin), the other solid
bodies near enough to matter (SOLID_SLIDEBOX and SOLID_BBOX: living monsters
and the player; corpses, gibs and items are not solid to a step), the
liquids, and what a flier or swimmer holds its height by.

## StepSpace.water_level

Q2 M_CatagorizePosition's waterlevel of the monster (0-3).

## StepSpace.chasing

Whether the monster has an enemy, the height of the origin a flier
or swimmer rises and sinks toward (Q1 the enemy's, Q2 the
goalentity's) and whether that is a player (Q2: 30-40 units above a
client, level with anything else).

## step_rand

A roll of 0..`sides`-1 from the monster's step stream (the originals'
rand()).

## sweep_entry

How far a box of `mins`..`maxs` swept from `start` to `finish` gets
before it meets `solid`, as a fraction of the sweep; 1 if it never does (a
slab test of the segment against the box grown by the mover's). A sweep that
starts inside the solid is not stopped by it: SV_RecursiveHullCheck and
CM_BoxTrace leave such a trace its whole length.

## sweep_normal

The face of `solid` such a sweep meets first, as the unit normal that
looks back at the mover (a box trace's plane); zero when the sweep never
meets it.

## touching_face

`point` moved along `normal`'s axis to where the mover's box just touches
that face of `solid`, exactly.

## drop_trace

SV_Move for a step's push down: the monster's box dropped from `start` to
`finish` against the world and the solid bodies. A trace that starts inside
something runs on out of it, as SV_RecursiveHullCheck and CM_BoxTrace do
(`start_solid`, and `all_solid` if it never gets out).

Dropping onto the body: the mover's feet meet its top.

## feet_wet

Whether the point one unit up from the feet of a box at `origin` is in
liquid (Q2 SV_movestep's test point against MASK_WATER).

## check_bottom

Q1 SV_CheckBottom / Q2 M_CheckBottom: false if any part of the bottom of
the monster's box is off an edge that is not a staircase. With every corner
over solid it is on the ground; otherwise the floor under the middle must be
within two steps and the floor under each corner within one step of that.

(A hair's allowance, for a floor exactly one step down.)

## movestep

Q1/Q2 SV_movestep: try one step of `move` from where the monster stands.
The move is adjusted for slopes and stairs, but if it is not possible no
move is done and false is returned.

Fliers and swimmers (FL_FLY, FL_SWIM) try the move with 8 units of rise or
fall toward their height over the enemy, then without; Q1 swimmers never
leave the water, Q2 fliers never enter it and Q2 swimmers never leave it.
Walkers are pushed down from a step above the wished place onto the floor
within a step below, refuse to walk off an edge (SV_CheckBottom) and, in Q2,
into water; one whose floor was pulled out (FL_PARTIALGROUND) steps out and
falls.

Try one move with vertical motion, then one without.

m_move.c adds the (negative) difference here too.

Fly monsters don't enter water voluntarily, and swim
monsters don't exit it.

Swim monster left water.

Push down from a step height above the wished position.

Q2: don't go in to water.

If the monster had the ground pulled out, go ahead and fall.

Walked off an edge.

Check point traces down for dangling corners.

The floor was mostly pulled out from underneath it and it is
trying to correct.

## turn_ideal

Q1 PF_changeyaw / Q2 M_ChangeYaw: turn toward `ideal_yaw` by the
monster's yaw speed, the short way round.

## step_direction

SV_StepDirection: turn to the movement direction, and walk the distance
if facing it. True if the step was possible, taken or not (a monster not
yet turned to within 45 degrees stays where it is).

Not turned far enough, so don't take the step.

## new_chase_dir

SV_NewChaseDir: pick the heading to chase `goal` (an origin) in. The
diagonal toward it first, then the two axes (the longer first, or swapped at
random), then the old heading, then every compass heading one way round or
the other, and last the way back; `ideal_yaw` is left on the first that
SV_StepDirection can step along. A monster that cannot move at all and is
not standing on anything has had its floor pulled out (SV_FixCheckBottom).

Try the direct route.

sv_move.c has 215 here, not 225.

Try other directions.

There is no direct path to the goal, so pick another direction.

Randomly determine the direction of the search.

Can't move.

If a bridge was pulled out from underneath a monster, it may not have
a valid standing position at all.

## close_enough

SV_CloseEnough: the monster's box is within `dist` of `goal` (absmin and
absmax, which SV_LinkEdict keeps a unit beyond each box).

## can_step

Whether the monster may step at all: on the ground, flying or swimming
(FL_ONGROUND | FL_FLY | FL_SWIM).

## WalkMove

Q1 PF_walkmove / Q2 M_walkmove: one step of `dist` along `yaw` (degrees),
all of it or none (`moved`). Q1 ai_forward, ai_back, ai_pain and
ai_painforward, Q2 ai_move, and the strides of ai_charge and ai_run_slide
are this.

## SlideMove

Q1/Q2 ai_run_slide: strafe sideways, but stay at about the same range.
Turn toward the enemy (`yaw`, degrees) and step `dist` square to it, to the
side the monster is sliding; blocked, change sides and step the other way.

## SlideMove.sidestep

walkmove(yaw, dist).

## MoveToGoal

Q1 SV_MoveToGoal / Q2 M_MoveToGoal: one frame's step of `dist` toward
`goal` (the goalentity's origin). Nothing if the step would reach `near`,
the box of the enemy; else along `ideal_yaw`, or, one time in four and
whenever that way is blocked, along a new chase direction.

## MoveToGoal.chase

If the next step hits the enemy, return immediately.

Bump around...
