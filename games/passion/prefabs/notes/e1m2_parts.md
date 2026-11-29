# e1m2_parts

Shapes the stretches of e1m2 and its neighbours share (drawn in a
prefab's own cells through its `Raising`): slabs over arcades, stashes
behind secret doors, closets that open on a cue, spike traps in a wall,
steps up out of water, and the cue-wired key.

Each takes the cue that sets it off (or answers the cue it is), so a
stretch's set-piece is a small graph of `Cue`s joined by `Fires`.

## slab

A slab: a floor a lift thick, its top at lift `z`, over the cells
x0..x1, y0..y1 (a gallery, a catwalk, a bridge with air under it).

## keep_box

Every cell of the box x0..x1, y0..y1 kept clear of railings on lift `z`
(a stair's top, an edge meant to be dropped from).

## arcade

Columns a cell square under the edge of a slab, from lift `z0` to
`z1`, every `every` cells along the cell line `line` (y, or x when
`along_y`) from `start` to `finish`: the arcade that holds a gallery up.

## stash

A stash: a closet two cells square behind a stretch of wall that opens
when shot, beyond the room's air ending at the cell line `line` (x, or y
when the way `direction` goes is across y), the door's two cells from
`along`, on lift `z`. `direction` (0 +x ... 3 -y) is the way from the room
into the wall. A secret is found in the closet, and `reward` lies there.
Four cells of solid must stand beyond `line`. Answers the secret's cue.

## closets

Closets three cells wide and deep beyond a room's wall (its air ending
at the cell line `line`, the way `direction` goes from the room into the
wall: 0 +x ... 3 -y), one at each of `starts` along it, on lift `z`, a door
across each that rises when `cue` fires; what stands in each (of `kinds`,
in turn) wakes with it and comes out. Four cells beyond `line` are taken.

## spike_wall

Spike shooters set in a wall: its face the cell line `line` (y, or x
when `along_y`), one every `every` cells from `start` to `finish`, `high`
lifts up, each shooting the way `direction` goes (out of the wall) each
time `cue` fires.

## key_cue

A key lying on a floor as a cue: taking it fires what it is wired to.

## plain_door

A door across the cells of the box (lifts z0..z1) that rises as a body
comes up to it: Quake's plain door, opened by a touch and shut again.

## ramp

A ramp of rock or a flight of steps three lifts thick (open under its
higher steps): `steps` lifts climbed from lift `z` at the cell (x, y), a
lift a cell the way `direction` goes (0 +x ... 3 -y), `width` cells
across (+y, or +x when it climbs across y).

## flood

Water in every cell of the box (lifts z0..z1): a flooded tunnel, a
niche under water.

## keep_ring

The cells round the border of the box x0..x1, y0..y1 kept clear of
railings on lift `z` (an island's or a stepping stone's edge, climbed onto
out of the water or jumped to).

## low_rocks

Low rocks against the walls of a floor (the box x0..x1, y0..y1 on lift
`z`): `count` lumps a cell or two across and `high` lifts high (low enough
to be jumped onto, so none walls a body in), each touching the box's edge,
clear of `clear` ([x0, y0, x1, y1] each, grown by each rock placed).

## sump

A sump: a well of water `wide` cells square from the cell (x, y) down
from the bottom of a pool at lift `top` to lift `bottom`, swum down into
and up out of (the deep water of a lake or a cistern).
