# sculpt

The sculptor: a level of brushes made round an essence's places.

The essence's places (`engine/level/graph.jac`), laid on Passion's massing
grid (cells 32 units across, 16 up), are the new level's floor: every grid
column a standing body covers becomes a `Ground` (one per floor level in
the column), each way the essence's moves take between columns a `Way`, so
the sculpture is a graph walked by walkers:

- stairs too steep for the grid are eased until each step is one lift;
- how far each ground lies from the floor's edge (`open`) splits the floor
  into rooms (wide floor) and passages (the rest);
- rooms get ceilings by their size (no lower than most of the essence's),
  sky where the essence was open to it, passages a corridor's; gaps the
  essence jumps across become pits of the district's liquid; lifts keep
  their shafts;
- each stage of the essence's progression takes a district of its own, so
  its regions read apart; trim, pilasters, lamps and railings come from
  Passion's dressing.

What stands in the level (doors, lifts, keys, buttons, monsters, supplies)
is cast from the same graph (`cast.jac`).

## SCULPT_HALF

How much of a cell a body's footprint must cover (square units, summed
over the places standing there) for the cell to be floor.

Lifts of air a body needs over a floor, and over floor under floor.

A passage's ceiling over its floor, in lifts.

Cells from the floor's edge a ground must lie to be a room's core, and
the fewest cores a room is made of.

Passages of fewer grounds than this beside a room join the room.

How far a room claims floor round its cores, in cells.

Cells of rock kept round everything.

A pit under a gap jumped across: how deep under the lower side, and
how much of it the liquid fills.

## Ground

One floor level of one grid column: where the essence's places stood.
`x`, `y` are the cell (32 units) and `z` the floor's lift (16 units);
`base` the essence's floor height; `area` the place covering it most.

## Ground.areas

Every place of the essence over it.

## Ground.liquid

The liquid it stands in (1 water, 2 slime, 3 lava) and the lift
the liquid's top is at.

## Ground.sky

Whether the essence was open to the sky over it, and how many
lifts of air it had there.

## Ground.plat

The lift it stands on (a BSP model), and whether it is that lift's
top (no floor of its own: the lift is its floor).

## Ground.stage

Its progression stage (the essence place's), cells from the
floor's edge, the room core it belongs to, the space it becomes,
how many ways from the start it lies.

## Ground.ceiling

The lift its air rises to (exclusive), once sculpted.

## Ground.clear

How high its air must rise at least (for a way taken over it).

## Way

A way between two grounds, as the essence's moves go (botlib's travel
types).

## Sculpture

The sculpture's sculpture: its grounds hang off it.

## LiftShaft

A lift of the essence: its box at its top, how far it travels, its
model.

## LiftShaft.lowering

A door that lowers once fired rather than a plat.

## Sculpting

A level as it is sculpted: the essence, the grounds by column and by
place, the spaces, the massing and the essence's cell (x, y) and lift (z)
its corner stands for, the dressing and liquids.

## Sculpting.moved

A point of the essence as a point of the level.

## Sculpting.ground_at

The ground a thing of the essence stands on: of its place's grounds
the one under it (nearest across), else the nearest in the columns round
it at its height; None when none is near.

## Sculpting.place_on

Where a thing that stood at a point of the essence stands in the
level: over its ground, as high over it as it stood over the essence's
floor (in the middle of the ground's cell when it stood beside it).

## Sculpting.ground_point

A ground's middle, standing on it, in the level.

## bits_count

How many tokens a holding has.

## sculpture_grounds

The grounds of a sculpture.

## lay_grounds

Lay an essence's places on the grid: each place's footprint (where a
body standing in it reaches) covers the cells under it; in each column the
floors over it gather into grounds; the essence's moves join them, and
grounds side by side on one level are walked between.

Places the essence moves between directly (not by lift or teleporter):
two floors of one column that are, meet at a ledge, not one over the
other, and only the one covering more of the column keeps it.

Where it lands: the floor it leaves must not roof it there.

The essence's moves, one way per pair of grounds, the gentlest kind
kept: walked ones between the grounds of the two places side by side,
the others between their nearest grounds.

A plat's box is where it rests, at the foot: its top is a
travel higher.

A floor that lowers to open is a lift that rides down once.

## lift_levels

A lift's foot and top, in lifts.

## sculpt_steps

Sculpt a level round an essence a step at a time, into `made`: lay its
grounds, ease its stairs, find its rooms and passages, carve and dress.

## Inward

Cells from the floor's edge: flooded inward from the grounds at an edge
(those with fewer than four level neighbours), a cell a way.

## Cores

Room cores joined into rooms: from each core ground, every core ground
it walks to on the level takes its number.

## Claims

Rooms claim the floor round their cores, the nearest room first, out to
`SCULPT_CLAIM` cells; what no room claims is passage.

## Passage

Passages: from an unclaimed ground, every unclaimed ground it walks to
on the level becomes the same passage.

## Paced

Ways from the start, counted outward over every way there is.

## ground_key

A key for a ground: its cell and floor.

## level_neighbours

The grounds beside a ground (its four neighbour cells) on its level: a
lift up or down at most, so they are walked between.

## way_rank

How gentle a way is, for keeping one way per pair: walking first.

## column_grounds

The grounds of one column from the floors over it ([floor, cover,
spot]): floors within a lift and a half of each other gather into one;
gathered floors too close above one another for a body between keep only
the one covered most. Each ground comes with the spots it gathered.

## steep_ways

The ways the grid made too steep: walked or stepped in the essence,
but more than a lift apart now (two for a barrier jumped). Answers them
as [lower, higher] pairs.

## ground_columns

The grounds of a sculpture by their column.

## strain

How many of a ground's level neighbours a move to lift `z` would leave
more than a lift away.

## column_allows

Whether a ground may move to lift `z` without crowding the floors over
and under it in its column.

## ease_steep

Ease the stairs the grid made too steep: of the two ends of each steep
way, the one whose other neighbours mind least is moved a lift toward the
other, round after round, until every way the essence walked is a lift
a step (two for a barrier it jumped).

## find_spaces

Rooms and passages: how far each ground lies from the floor's edge,
wide floor gathered into room cores, each room claiming the floor round
its cores, the rest passages. Each is a `Space`; the districts follow the
way through the level, a section each.

A sliver of passage beside a room (a step, a nook) is part of it.

Spaces left empty are dropped and the rest numbered again.

Districts: two or three kits, none the essence's own level's, shared
out along the progression (its stages in the order they are reached),
or along the way through a level of one stage.

The stages in order, shared out among the districts: early
stages one district, middle ones the next, late ones the last.

Rooms take one of their district's looks; passages its own.

## box_cells

The cells a box covers by more than `inset` units on each axis.

## sculpt

Sculpt the level's air: ceilings for rooms by their size and for
passages by their floor, raised wherever a way passes over; lift shafts;
pits under gaps the essence was jumped across; liquids; then the massing
carved, and each space's box, stage and kept cells found.

Lifts: the ground on a lift's top has no floor of its own; its shaft
runs down to the lift's foot.

Ceilings: a room's over its highest floor by its size (no lower than
most of the essence's), a passage's over each floor.

Every way taken between two grounds keeps a body's room over both.

A gap jumped across: what lies between is air over the jump,
and where nothing stood in the essence, a pit.

Floor over floor: each ground's air stops under the next floor up (a
lift's top is no floor: the shaft runs on).

The massing: everything with a margin of rock.

Liquids: each liquid ground's up to its top, and the pits' deadly pools.

Each space's box, stage and floor levels; the cells by a drop or a
jump kept clear of railings.

## liquid_brushes

Liquid brushes for runs of cells ([x, y, low, high, liquid, space], in
the massing's cells): runs along x of one liquid at one depth merged into
one box each, of the liquid the essence had (water 1, slime 2, lava 3: a
wade through slime is no swim through lava), in the material the space's
district has for it, else Quake's own; each side says its contents
outright (lava 8, slime 16, water 32).

## kit_index

A kit's place in the list of kits.

## passage_lamps

Lamps along the passages, under their ceilings, no two within four
cells, in the order the way reaches them.
