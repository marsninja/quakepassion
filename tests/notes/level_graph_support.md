# level_graph_support

Small level graphs built by hand for the level graph's tests: places in a
row along x, 128 units apart, joined by walks; gates, openers and things
added where a test wants them.

## row_place

A place at `area`, its middle at x = 128 * area (a body's middle 24 over
its floor).

## row_graph

A graph of `count` places in a row (areas 1 to `count`), each walked to
from the next and back; the first the start, the last the way out.

## place_of

The place of `area` in a graph.

## walk_to

A walk from one place to another (sure unless `must` is False).

## fall_to

A drop off a ledge that may happen (one way).

## side_place

A place off the row, joined to `beside` by walks both ways.

## add_gate

A door of `model` barring `barred`, wanting `needs`.

## add_opener

An opener giving `token`, done from `places`, standing at the first's
middle (or `point`).

## add_thing

A monster or a supply standing in a place.
