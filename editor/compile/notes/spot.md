# spot

Lights that shine one way: a lamp with a `target` to aim at, or a
`mangle` that says where it points, lights only what lies inside a cone
about that way. `_cone` is half the cone's angle in degrees (20 when it
does not say), as Quake II's and Quake III's light tools have it.

## CONE_DEFAULT

Half the angle of a cone that says nothing of itself, in degrees; how
many degrees wide its rim is, where its light falls off; and the least and
the most a cone's half angle may be.

## mangle_aim

The way a `mangle` points: its words are yaw, pitch and roll in degrees,
yaw round the upright from x toward y, and pitch up from level (so -90 is
straight down). None when they are not numbers.

## cone_half

Half the angle of a light's cone, in degrees, from its fields.

## Cone

A cone of light: the way it points, of unit length, and half its angle
in degrees.

## Cone.share

How much of the lamp's light a point gets: 2 for all of it, inside
the cone; 1 for half, on its rim; 0 for none.

## spot_cone

The cone a light shines in, or None for one that shines every way:
toward its target when it has one that is somewhere (`target_at`), else
the way its `mangle` points.

## square_to

A way square to another: the one nearest `wanted` (the view's right,
say), or any when `wanted` runs along it.

## cone_rim

The rim of a cone `reach` along it from where it begins: `count` points
round the way it points.

## cone_through

How many degrees off a cone's way a point lies, seen from where the cone
begins: what half its angle would have to be for its edge to pass through
that point.
