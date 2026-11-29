# e1m1_parts

Shapes the reworked first five originals' stretches share (e1m1, e1m3,
e2m2, base1, q3dm6), drawn in a prefab's own cells through its
`Raising`: decks over a floor, stashes behind walls that open when shot,
stairs that turn back over themselves.

## deck

A deck: a slab a lift thick over the cells x0..x1, y0..y1 whose top is
lift `z`, air left under it (a gallery, a catwalk, a mezzanine).

## stash

A stash: a block of rock four cells square from the cell (cx, cy) on
lift `z`, a closet two cells square in it against the side away from
`face` (0 +x ... 3 -y, the way its secret door looks out), and the door
(drawn as the wall, opened when shot) between the closet and the room;
`reward` lies in the closet, of `game`'s. Answers the secret's cue (fired
as the closet is found). `breaks` makes the door Quake II's breakable
panel instead.

## switchback

A stair of `steps` lifts that climbs along x from (x, y) on lift `z`
(the way `direction` goes, 0 +x or 2 -x), turns on a landing and climbs
back over its own foot on a deck (a stair winding over itself), `width`
cells wide, the second flight beside the first across +y (or -y when
`side` is -1). Answers the cell [x, y] beside which the top lands, and
the lift it lands on.

The first flight, solid to its treads.

The landing, a cell past the first flight's top, across both flights.

The second flight back the other way, each tread a slab with air
under it, over the floor beside the first flight.

## bars

Bars across each of `ports` (ways out of the prefab whose box is `long`
by `wide`), each a door rising when `lever` fires.
