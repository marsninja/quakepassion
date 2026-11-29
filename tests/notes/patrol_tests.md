# patrol_tests

## test idle monsters walk their path corner loop at walking pace

knight_walk1-14: each frame steps its own ai_walk distance, and ten of
them (3 2 3 4 3 3 3 4 3 3) make 31 units.

It goes on to b by its chase directions and is sent back to a.

## test Q2 monsters run to their combat point before opening fire

Facing away from the point, it turns 20 degrees a frame and steps
only once within 45 of the way (SV_StepDirection): 0.7 s.
