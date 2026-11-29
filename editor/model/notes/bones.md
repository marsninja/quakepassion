# bones

The arithmetic of bones. A bone carries some of a part's points, each by
a weight between nothing and all: when the bone turns or moves, a point goes
that share of the way with it. Two bones may carry one point between them.
Between two frames posed by hand, the frames between are spread evenly; and
a point is shown in its bones' colours, mixed as its weights are.

## swung

A vector turned about a unit axis by an angle in radians.

## point_swung

A point turned about the line through a pivot along an axis, by degrees.

## points_swung

Points with those a bone carries turned about a pivot, each by its share:
a point carried wholly goes all the way round, one carried by half goes half
the way toward where that would take it.

## points_carried

Points with those a bone carries moved, each by its share of the move.

## grip_with

What a bone carries with some points added at a weight (a point it
already carries takes the new weight): [points, weights], the points in order.

## grip_without

What a bone carries with some points let go.

## grip_share

How much of a point a bone carries (nothing when it does not).

## shares_beside

The weights other bones may keep of a point once one bone takes so much of
it: as they were when all still fit in one whole, else each cut down alike.

## bone_distance

How far a point is from the stretch between a bone's two ends.

## nearest_bones

Which bone each point is nearest: an index into the bones for each point
(-1 when there are no bones).

## frames_spread

Frames spread between two: every frame after `first` and before `last`
has the points named (all of them when none are) set evenly on the way from
where they stand at `first` to where they stand at `last`. The frames as
they are when the two are not apart, or do not have the same points.

## tint_mixed

A colour mixed from several by weights, what the weights leave of one
whole going to `plain`. Colours are 0xRRGGBB.

## BONE_TINTS

Colours to tell bones apart, one after another.
