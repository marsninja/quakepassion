# step_view_tests

Stepping onto (and off) a platform eases the view up the step, as each
game's client does, instead of jumping the eye there in one tick.

## test walking onto a Q1 plat eases the eye up its lip and the ride

A floor eight units below the lowered plat's top (plats.qc's lip).

At the centre it stops dead.

The body (walking to the centre and stopping there) pops up the
eight-unit lip in one tick, then rides 64 units.

V_CalcRefdef: the eye eases up the lip at 80 units a second, rides the
plat with it and has caught up once the plat stops.

## test Q1 keeps the eye at most 12 units behind and drops it with the body

An 18-unit step (off the top of a lift still rising) starts 12 behind.

## test a Q1 lift carries the eye rigidly, keeping the ease for a step off it

Stepping 17 units onto the landing before the lift arrives: the eye
moves 5 at once and eases the other 12.

## test Q2 eases 8 to 20 unit steps over 100 ms; Q3 rounds and stacks over 200

Between the two ticks, halfway.

CG_StepEvent adds what is left of the last step, up to 32.

## test a Q2 step drawn between ticks keeps the eye level until the ease

The body climbs 16 units in one tick; frames between that tick's
start and end draw the body partway up and the eye lowered as far.

Then it rises smoothly: a tick's worth of the 100 ms ease at a time.

## test a Q1 lift drawn between ticks carries the eye without judder

Frames at 180 a second fall part way through each tick.

A step off the top still eases.

## test Q2 and Q3 ease the eye down a crouch and up a stand over 100 ms

The body's eye drops 14 units in the tick; the view starts where it was.

Between that tick's start (eye at 100) and end the eye stays at 100.
