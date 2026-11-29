# monster_move_tests

Monster steps (engine/world/monster_move.jac) against results worked by
hand from Q1 sv_move.c and Q2 m_move.c: SV_movestep, SV_CheckBottom,
SV_StepDirection, SV_NewChaseDir, SV_CloseEnough and SV_MoveToGoal.

## STAND_Z

A box standing on a floor at z 0 has its origin 24 units and the trace's
1/32 above it.

## step_floor

A floor at z 0 from x -2000 to `rim`.

## face

Turn a body to face `yaw` degrees exactly, as its steps would leave it.

## blockers

Small solid bodies standing where steps of `dist` along `headings` end,
so exactly those headings are blocked.

## test anglemod and vectoyaw give whole compass angles as the originals do

Truncated to whole degrees, and 0 for no direction at all.

## test walkmove takes the whole step or none of it

A wall whose face is at x 30.

20 units would leave the box (16 wide) 6 units into the wall.

13 units fits, and is taken exactly.

A negative distance steps backwards (ai_back).

Off the ground a walker does not step at all (FL_ONGROUND).

## test a step climbs an 18 unit riser and refuses a 19 unit one

Its box now overhangs the riser's edge by 6 units, the floor
under those corners one step down: a staircase.

## test a monster does not step off a ledge but does walk down a stair

The floor ends at x 100 over a pit.

At x 80 its leading corners are at 96; one more step would hang them
over the edge (SV_CheckBottom).

Another floor one step (18) below the edge is a staircase, and taken;
19 below is a ledge.

Wholly past the edge of a 16 unit stair it drops onto the tread below.

The push down reaches one step below and no further: with the tread
a full 18 below, its floor is the trace's 1/32 out of reach.

## test another solid body stops a step, and one already overlapped still does

A body standing 40 units ahead (16 wide): its near face is at x 24.

Touching faces do not overlap: 8 units brings them together.

Sideways past it is free.

Two bodies left overlapping (a leap or a fall can leave them so): a
step whose end is still inside the other starts solid and is refused,
as SV_movestep's trace refuses it; one that ends clear of it is taken.

## test SV_StepDirection turns first and steps only once within 45 degrees one way round

Facing west with the goal due east and nothing in the way: the first
six frames only turn 20 degrees each (200 ... 300); the seventh, at
320, is no longer between 45 and 315 from the heading and steps.

The test is one-sided, as in sv_move.c: a monster turned 90 degrees
the other way (yaw 10, heading 100: delta -90) steps at once.

## test SV_NewChaseDir picks its headings in sv_move.c's order

The diagonal toward the goal comes first.

South-west of it the "diagonal" is sv_move.c's 215, not 225.

Goal due east, heading west and blocked: east is the way back, so the
axis toward the goal is skipped, the old heading fails, and the search
round the compass takes its first open heading. Seed 1 searches from 0
upward: 45, too far round to step yet (yaw 160).

Seed 2 searches from 315 downward, and that turn (yaw 200, delta
-115) counts as near enough: the step is taken.

With every other heading blocked the way back is tried last. Each
failed heading still turned the monster 20 degrees toward it:
160, 140, 135, 155, 175, 195, 215 and then 235 toward 0.

Shut in on every side it keeps its old heading and, standing on a
floor, is not marked as having had the ground pulled out.

## test one time in four SV_MoveToGoal picks a new heading though the way is clear

Seed 15000's first roll is the one in four.

Due east now, 70 degrees round from it: turned, not yet stepped.

Seed 1's is not: it keeps going north.

## test SV_CloseEnough: a step that would reach the enemy is not taken

The monster's box reaches x 16; with the unit SV_LinkEdict adds to
each box, an enemy whose box starts within dist + 2 is close enough.

Not even the roll for a new heading is made.

## test a monster whose floor is pulled out steps off and falls

Standing in mid air with nothing in reach below.

No heading had a floor: it cannot move, and SV_CheckBottom fails.

FL_PARTIALGROUND: its next step goes ahead and leaves the ground.

## test fliers rise and sink 8 units a step toward 30 to 40 above their enemy

With no enemy it keeps its height.

Blocked on the way down, it tries again level.

Another body in the way stops it both times.

A flier already inside another body is not held by it (a trace that
starts solid runs its whole length).

Q2 comes level with a goal that is not a player, to the unit.

## test swimmers stay in the water and Q2 fliers and walkers stay out of it

A Q1 fish 4 units under the surface with its enemy on the bank above:
the step up would leave the water, and SV_movestep refuses it outright.

Deeper down it rises its 8 units.

A Q2 flier over the water will not go down into it.

A Q2 walker on a dry floor will not step where its feet would be wet.

Already in it (waterlevel 1), or in Q1, it wades on.

## test ai_run_slide strafes to its side and changes sides when blocked

Enemy due east: lefty steps north (yaw + 90), otherwise south.

Blocked to the north it changes sides and steps south instead.

## test a frame's step is carried over its ticks and ends exactly where it ended

The frame's step moved the body 20 units and turned it to 40 degrees.

Other steps already find it where the step ends.

A lift carries it 5 units up part-way: the step still ends as far
ahead of it.

Left alone, the body ends on the step's end to the bit.

Settling finishes a step at once, exactly.
