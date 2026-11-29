# render_interpolation_tests

Frames draw bodies between their last two physics ticks: every moving
body keeps its tick-start pose, and a teleport or a body made mid-tick is
drawn where it is.

## test a body is drawn alpha of the way from its tick-start pose

A pose from an older tick (the body was made during the last one), or
a settled one, shows the body where it is.

The default blend draws everything where it is.

## test angles turn the shorter way round

From just short of a half turn to just past it the other way.

## test a tick boundary captures every entity in an occupied area and every projectile

The tick moves them; frames between draw them between.

Only occupied areas are walked: an empty one is not indexed.

## test a mover's brushes are drawn between their tick placements

Half of the 20 degree turn, still orthonormal.

Before the group's first hold (it was just regrouped) it is where it is.
