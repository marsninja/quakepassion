# common

Shapes the hand-made prefabs share, drawn in a prefab's own cells
through its `Raising`: stairs, pillars, a cave's boulders and stalactites,
niches in a wall. Each keeps clear of the boxes it is told to (`clear`,
[x0, y0, x1, y1] each), so a way through stays open.

## stair

A straight stair `steps` lifts high, `width` cells wide, its first step
at the cell (x, y) on lift `z`, climbing a lift a cell the way `direction`
goes (0 +x, 1 +y, 2 -x, 3 -y); across it spreads +y (or +x) from (x, y).

## apart

Whether a box [x0, y0, x1, y1] keeps a cell clear of each of `clear`.

## pillars

Pillars a cell square from lift z0 to z1, every `every` cells over the
box x0..x1, y0..y1, clear of `clear`.

## boulders

Boulders against the walls of a cave's floor (the box x0..x1, y0..y1 on
lift z): `count` lumps of rock a cell or two across and two to five lifts
high, each touching the box's edge, clear of `clear`.

## stalactites

Stalactites: `count` columns of rock hanging one to four lifts from the
ceiling at lift `top` over the box x0..x1, y0..y1.

## niches

Niches in a wall: recesses two cells wide, a cell deep and `high` lifts
tall from lift `z`, every `every` cells along the wall line `line` (y,
or x when `along_y`) from `start` to `finish`, opening the way `out` (+1
or -1 across), as air of `space`. Answers each niche's middle (x, y).

## key_item

The key a key room holds (`key_gold` or `key_silver`) as Quake's item.

## key_ambush

A key on a floor whose taking opens closets beyond a room's far wall
(the cell line y = `side`, the closets beyond it), one at each of `xs`
on lift `floor`, a foe of `foes` (in turn) in each: what waits there
meets the taker on the way back.

## ring_path

The cells a lap round the inside of the box x0..x1, y0..y1 takes, a
ring `width` cells wide: [x0, y0, x1, y1, face] each in turn (the face of
the box the cell stands against, 0 +x ... 3 -y), from the corner (x0, y0)
along -y's wall, then +x's, +y's and -x's.

## spiral

A stair winding up the inside walls of the box x0..x1, y0..y1 (a ring
`width` cells wide), from the corner (x0, y0) on lift `z`, `steps` lifts
high a lift a cell, each step three lifts thick so the floor runs on
under the higher turns; then a landing `landing` cells on at its top.
`start` is the cell of the lap (by ring_path) its first step takes.
Answers the cells of the landing ([x0, y0, x1, y1, face] each).

## ring_landing

Where a stair winding round the ring of the box x0..x1, y0..y1 (`width`
cells wide) lands after `steps`: [face, along] for a landing `landing`
cells long on one face, or [] when the landing turns a corner.

## gate_into

An end's way in: a hall from the near wall to the cell line `wall`, its
way in (`enter`) cut, and a door through `wall` into the room beyond it
(from `wall` to the far wall, lifts `low` to `tall`), shut by `key` when
one is given (a gate). Answers the room beyond.

## lift

A lift: a plat over the cells x0..x1, y0..y1 that waits at lift
`bottom` and rides up to `top` when stood on.
