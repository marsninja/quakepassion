# feedback_tests

## test a running monster's steps turn it the short way round at its yaw speed

Facing away, its first frame's step turns it 20 degrees toward its
heading (SV_StepDirection's ChangeYaw), carried over the frame's
ticks; either way round at 180 degrees goes negative, as ChangeYaw's
move -= 360 does.

Not yet within 45 degrees of its heading, it has not stepped.
