# mover_ramp_tests

Q2 accelerated moves (g_func.c Think_AccelMove) for plats and doors.

## test a ramped move follows Think_AccelMove frame by frame at 120 Hz

120 units at 200 a second: still for a frame, then 5, 10, 15, 20, 20,
20, 15, 10 and 5 units a frame.

A reversal starts again from rest.

## test a short ramped move and a slow one finish exactly

64 units at 64 a second: 5 then 6.4 a frame, landing 1.4 short of ten
full frames (1.2 s in all).

## test a ramped move saves mid-flight and resumes the same way

Older saves without the ramp columns still load, starting from rest.
