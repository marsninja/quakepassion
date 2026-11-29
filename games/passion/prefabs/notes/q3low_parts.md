# q3low_parts

Shapes the reworked early arenas of Quake III (q3dm0 to q3dm8) share,
drawn in a prefab's own cells through its `Raising`: floors that float
over others (balconies, bridges, galleries round a hall), jump pads with
the edge they throw a body over kept free of railings, lava with its hurt,
hints that speak again a little later (q3dm0's voice), and sliding doors.

## slab

A floor that floats: the cells x0..x1, y0..y1 made solid `thick` lifts
under lift `z`, so a body stands on it at `z` and the air under it stays
(a balcony, a bridge, a catwalk, a gallery's deck).

## keep_box

Every cell of the box x0..x1, y0..y1 on lift `z` kept free of railings
(an edge to drop from, a pad's landing, a bridge's end).

## hurt

A hurt: a box of the prefab's cells that wounds whoever is in it
`damage` points at a time (lava's burn, the void's fall).

## lava

Lava in the cells x0..x1, y0..y1 from lift z0 to a lift under z1, and
its hurt inside it; the steps up out of it along its near side (`pool`'s)
when `steps`. Answers its space.

## hint

A hint: a touch of the box that shows `first` once, `later` again
`seconds` on, and `last` (when given) as long again after that (the
arena's voice, each a relay of its own). Answers the touch's cue, to wire
more to it.

## wake_later

Foes lying in wait, let loose `seconds` after `cue` fires (a relay
between). Answers the cue to give them (`foe(..., waits=)`).

## pad

A jump pad on lift `z` at (x, y) throwing a body to (tx, ty) on lift
`tz`, and the cells of the box kx0..kx1, ky0..ky1 on lift `tz` (the edge
it throws a body over, where it lands) kept free of railings.

## flying_stair

A stair whose steps float (each `thick` lifts deep), so the floor runs on
under its higher steps: `steps` lifts from lift `z` at the cell (x, y), a
lift a cell the way `direction` goes (0 +x, 1 +y, 2 -x, 3 -y), `width`
cells across (+y or +x of (x, y)).

## sliding_pair

A pair of doors across the cell line x (from x to x + 1), from y0 to
y1, lifts z0 to z1, that slide apart into the walls beside them when a
body comes near (or when their cue fires, when `fired`): q3dm0's sliding
gates. Answers their cue.

## columns

Pillars a cell square from lift z0 to z1 at each of `spots` ([x, y]
each).

## slab_except

A floating floor over the cells x0..x1, y0..y1 on lift `z` but for the
box `hole` ([x0, y0, x1, y1], where a stair comes up through it): the
pieces round the hole, each a slab.

## keep_frame

The cells round the edge of the box x0..x1, y0..y1 (its outermost ring
of cells) on lift `z` kept free of railings: a floor's whole rim to drop
from, as the arenas leave their ledges open.

## lava_stones

Lava from cell line x0 to x1 (y0..y1 across), lifts z0..z1, crossed by
stepping stones along the lane lane0..lane1: a cell of lava, two of stone,
a cell of lava... (so every gap is a cell, to jump), each reach of lava a
pool of its own with its hurt. Answers where the stones stand ([x, ...]).

## pad_to

A jump pad on lift `z` at (x, y) that comes down at (lx, ly) on lift
`lz`: the point it aims at (the top of its arc, 96 units over the higher
of the two floors, which the body passes and goes on beyond) set short of
the landing by the arc's rise and fall, so a long throw over a chasm lands
where it is meant to and not past it. The box kx0..kx1, ky0..ky1 on lift
`lz` (the edge it comes in over) is kept free of railings.
