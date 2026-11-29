# shadow_tests

Q3 blob shadows: CG_PlayerShadow's trace and temporary mark.

## shadow_floor

A floor whose top is at z = 0, stored for the standing player's box as a
level's hulls are.

## standing_bot

A bot whose origin is `height` above the floor (its eyes 26 above that).

## test a player on the ground drops a blob shadow that fades with height

Further than SHADOW_DISTANCE above the floor: no shadow.

The box's floor (mins z 0) comes to rest on the ground under the player.

Standing, the origin is 24 of the 128 units up: alpha 1 - 24/128.

Temporary marks: nothing is left on the world.

## test the human, bodies and dormant or invisible players

The human's own shadow, turned with its yaw.

Only the body left behind: its legs' yaw turns the mark.

## test cg_shadows 1 is the default and the only setting that lays marks

Without the markShadow art (Q1, Q2) there is nothing to draw.

## test a body out of view casts nothing, and one that has not moved is not cut again

A view from above the origin along +x, 90 degrees across, 16:9.

Near the view's edge it is still cast: a ball that reaches into the cone.

Nobody moved: the same polygons, not cut again (a marked list comes back as it went in).

One steps aside or turns: its mark is cut afresh, the others' kept.

The scene keeps each frame's cuts for the next.
