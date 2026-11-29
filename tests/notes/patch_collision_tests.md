# patch_collision_tests

Quake III patch collision: cm_patch.c facets from the control grid.

## grid_points

Control points for a patch: column x, row y, height zs[row][column].

## patch_collision

A Q3-sized collision map holding `patches` and axial boxes [lo, hi].

## flat_patch

A flat square patch reaching `size` units either side of the origin.

## test collision subdivides the control grid, not the rendered tessellation

A flat patch needs no subdivision: one quad facet, its surface plane,
four edge planes, and the flipped surface plane closing its back.

The hill bows 32 units, so its grid splits until every approximating
point lies within SUBDIVIDE_DISTANCE of the curve: far fewer facets than
the 128 rendered triangles.

Identical control rows (a degenerate patch) collapse to nothing.

## test boxes hit the front of a facet but pass through its back

SURFACE_CLIP_EPSILON short of the expanded surface, not pulled back again.

Past the edge (plus the box) there is nothing to hit.

Sideways into the facet's edge: its border plane stops the box.

## test curved Q3 patch collision follows the true curve

The peak (32 units up) is a grid point, and the box rests on it.

## test a curved ramp is walked up smoothly

A 256-unit run curving up 64 units (z = x * x / 1024), between a floor
and a landing.

The curve bows 16 units at its middle, so its collision grid is two
flat facets (chords never more than 4 units off the curve).

Up to speed on the floor, it keeps it up the facets.

Never below the curve, and never above it by more than the chord's
rise under half the box plus the chord's bow.

Over the crest (where Q3 kicks a fast walker off the ground) onto the landing.

## test a round pillar is slid around rather than stuck on

A closed cylinder of radius 64 (its first and last columns meet), wound
counterclockwise so its facets face out.

Every side blocks from outside and none from within.

Off to the side of the facet corner ahead, so the box meets a facet.

## test only solid patches collide including hidden and translated model surfaces

Shots (MASK_SHOT) pass player clip; bodies do not.
