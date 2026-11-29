# prefab

Prefabs: pieces of level, each drawn from a stretch of an original level
and made again by code, at its scale and with its flow (its doors, buttons,
lifts and bridges), varied by a seed.

A prefab is a node. It has a box in cells of its own (x along the way
through it, y across, z up in lifts), a way in on its -x face, and the ways
out it offers. Prefabs stand in a chain (`Next`), and two walkers go along
it:

- `Lay` has each prefab choose its sizes and what it holds, then places it:
  mirrored or not, turned so its way in meets the way out of the one before
  it across a short passage, and kept clear of every prefab and passage
  already laid. A prefab that does not fit takes another of the ways out
  of the one before it.
- `Raise` has each prefab carve itself into the massing (the level's grid
  of cells) and put down its entities, and joins it to the one before it
  by a passage with a double door.

A prefab draws itself in its own cells; `Raising` turns them into the
world's, so the same drawing serves every way a prefab lies.

## Q2_FOES

Lifts of rock left over a level for its ceilings to rise into.

Foes this much alive (bosses) stay wherever the pace falls.

## Port

A way into or out of a prefab: the face of its box it opens in (0 +x,
1 +y, 2 -x, 3 -y, in the prefab's own cells), the middle of the opening
along that face, the floor it is at (in lifts), how wide (cells) and high
(lifts) it opens, and what the door through it wants: nothing (it opens to
a touch), a key (`key_silver`, `key_gold`), or a targetname of the
prefab's own that fires it. `number` is its place among a prefab's ports.

## Port.groups

For a derived stretch, the numbers of its ways a body reaches from
this one inside it: a way out must be one the way in reaches.

## Port.point

Where the passage leaves it, in the prefab's own cells, when not at
the middle of its face (a door inside a derived stretch's box).

## Prefab

A piece of level. Its box runs 0..long along x, 0..wide across y and
low..high in lifts; it lies mirrored across y (or not), turned by quarter
turns, and moved by an offset in the world's cells.

## Prefab.gap

Cells of passage between this prefab and the one before it, and how
many lifts the passage climbs (down when below 0), a lift a cell.

## Prefab.via

The way out of the prefab before it that the passage leaves by,
what the passage's door wants (a key) beyond what that way says,
and the ways out of this prefab the prefabs after it leave by.

## Prefab.danger

How hard its fights are, from 0 (a run's first level) to 1.

## Prefab.district

The district whose materials it is raised in (the kit of the
original it was drawn from).

## Prefab.cells

The cells its air takes, in its own cells ([x, y, z] each): when
given, it is laid clear of what is laid by them, not by its box.

## Prefab.ways_in

When given, the ways in it may be laid by (each tried in turn) and
every way it has: the ways out are the rest.

## Prefab.route

The passage from the prefab before, when laid by cells: its boxes
in the world's cells ([x0, y0, x1, y1] each, a leg a box), its
floor and height, and where the door across its first leg stands
([along, lo, hi] in the world's cells, the leg along x when
`route_x`).

## Prefab.loops

The ways back it leads to stretches it was reached through.

## Prefab.pace

Its part in the level's rhythm of fights (`Pace`): "rest", "steady"
or "fight".

## Loop

A way back from a stretch into one it was reached through (`older`):
a passage from a way out of its own the level left free (`mine`) to one
of `older`'s (`theirs`), with a door opened from its own side, as the
originals' later rooms open back onto earlier ones.

## loop_path

A loop's passage where its stretches now lie, a leg at a time: [x, y,
direction, length, floor at its start, floor at its end, landing] (x, y
where its middle line starts, in the world's cells; a leg climbing or
falling a lift a cell after `landing` cells level). Straight, or bent
twice (a jog across), when the ways face each other; bent once when they
face across. Empty when no such passage joins them.

## loop_boxes

The boxes a loop's passage takes, its walls and a door's room in them
([x0, y0, x1, y1, z0, z1] each, z in lifts), a leg each; empty when no
passage joins its ways.

Past its end by half the passage's width, round the corner (not
the last, which ends at the way in).

## Cue

Something in a level that fires or is fired, as the originals' own
triggers are: a touch, a button, a door, foes lying in wait, a train, a
relay. `items` are the fields of the entities it stands for (shared with
the casting, so naming them names the entities). A cue `Fires` the cues it
sets off; `Wire` gives each its names once all are laid down.

## Wire

Names a cue's targets: walked from a cue that fires others, its entities
target a name of its own and every cue it fires answers to that name (or,
when it answers to another already, or is fired by more than one cue and
so answers to a name of its own, a relay of that name fires it).

## Wire.wire

Fired from more than one cue, it answers to a name of its own, each
firer's reaching it by a relay, so no firer fires what another's
name fires besides it.

## prefab_point

A point of a prefab's own cells (x, y) in the world's, by how the prefab
lies.

## prefab_direction

The world's direction (0 +x, 1 +y, 2 -x, 3 -y) of a prefab's own.

## prefab_step

The step a direction takes, in cells.

## port_middle

The middle of a port's opening, in a prefab's own cells.

## prefab_box

A prefab's box in the world's cells, [x0, y0, x1, y1, z0, z1] (z in
lifts).

## boxes_meet

Whether two boxes [x0, y0, x1, y1, z0, z1] overlap, `margin` cells apart
at least across (a box's own walls, floor and roof are inside it, so one
over another may touch).

## prefab_ancestors

The prefabs a prefab is reached through, the nearest first.

## stacked_cells

How many cells of box `a` stand over or under box `b` (each
[x0, y0, x1, y1, z0, z1], z in lifts) a storey or so apart (the lower's
roof under the higher's floor, eight lifts between at most), so a body in
one may see, hear or drop into the other.

## beside_span

How long a wall box `a` shares with box `b` where they stand side by
side, four cells apart at most, their storeys overlapping eight lifts or
more (room for a shortcut between): the cells along it, short of their
corners; 0 when they do not.

## passage_box

The passage from a way out to the next way in: its box in the world's
cells [x0, y0, x1, y1], taking in the walls beside it.

## Lay

Lays a chain of prefabs: each chooses itself (its own ability) and asks
to be placed.

## Lay.filled

The world's cells laid prefabs and passages take, a wall's cell
round each (for prefabs laid by their cells).

## Lay.cell_key

A world cell's key in `filled`.

## Lay.world_cells

The world's cells a prefab's air takes, where it now lies.

## Lay.passage_cells

The world's cells of the passage from a way out: `gap` cells on from
`start` (its middle) the way `direction` goes, `wide` across and
`high` up from `floor`.

## Lay.clear_of

Whether none of `cells` is taken.

## Lay.fill

Take `cells` and a wall's cell round each.

## Lay.parent_of

The prefab a prefab is laid after (the one before it in the tree).

## Lay.take

Note that a prefab is reached from `last` by its way out `index`.

## Lay.dice_for

The dice a prefab chooses itself by.

## Lay.route_of

The legs of a passage from `start` the way `direction` goes: `first`
cells on, then (when `bend` is 1 or -1) a quarter turn that way and
`second` cells more. Answers the legs' boxes in the world's cells, where
the passage ends, the way it then goes, and where its door stands.

## Lay.place_by_cells

Place a prefab laid by its cells after the last laid: by any of its
ways in, mirrored either way, through a passage straight or bent once,
short or long, its air and the passage clear of every cell laid.

A way out the way in reaches (for a derived stretch, what a
body walks to inside it).

## Lay.place

Place a prefab that has chosen itself: the first where it stands,
each after it beyond a way out of the one before, clear of all laid.

Tried alone (QP_PREFAB_SOLO), a stretch lies as it is drawn.

Tried alone, a stretch takes the first way out free, so it lies as
drawn behind the testbed's start (or the way out
QP_PREFAB_SOLO_LEAVE numbers, to try each).

The passage straight, or climbing or falling a lift a cell (a
landing a cell long at each end).

Of the ways it fits, the one standing most over or under what is
laid (as the originals' stretches wind over and under each other);
the first that fits when none does.

Turned so its way in faces back the way the passage comes.

The box before it stands across the passage, a wall apart.

Over a stretch it is reached through counts thrice (a
hatch may drop back into it), and beside one (a
shortcut may lead back into it).

## Lay.close_loops

Lay ways back once all are placed: from a way out a stretch left
free to a free way out of one it was reached through (not the one just
before it), by a passage clear of all laid; `most` of them, the latest
stretches first.

Onto the floor its way in stands on, so a body that
comes to the door from that side came in walking
(never stranded on a ledge it reached one way).

## RockWant

A door that slides or rises into rock: where the rock goes, so the door
opens into solid and not out of the world (the shell is a cell thick). The
rock stops short of any air.

## Raising

What the prefabs raise: the massing, its spaces, the entities, and the
prefab being raised now (whose cells `Raising` reads).

## Raising.fills

Boxes whose solid cells are all made rock (round a mover of a
derived stretch, whose walls are a cell thick).

## Raising.wet

Liquid cells by the world's cell index: 2 water, 3 slime, 4 lava.

## Raising.cues

Every cue laid down, wired once all are (`wire_cues`).

## Raising.loose_foes

The foes each stretch stood about in the open (no cue wakes them,
none fires on their death), by its number: what `thin` may take.

## Raising.begin

Raise `prefab` next: its cells are read from now on.

## Raising.cells

A box of the prefab's cells in the world's, [x0, y0, z0, x1, y1, z1]
(x and y in cells, z in lifts).

## Raising.units

A point of the prefab's cells (z in lifts) in world units.

## Raising.box_units

A box of the prefab's cells in world units, [low, high].

## Raising.heading

A heading of the prefab's own (degrees from its +x) as the world's.

## Raising.facing

The world's heading of one of the prefab's directions (0 +x, 1 +y,
2 -x, 3 -y).

## Raising.room

A room (or passage) of air: the prefab's cells x0..x1, y0..y1, z0..z1,
taking the materials of its district's variant. Answers its space.

## Raising.space

A space over a box of the prefab's cells whose air is carved a cell at
a time (`widen`), taking a district's materials.

## Raising.liquid

A cell of the prefab's that liquid fills (2 water, 3 slime, 4 lava).

## Raising.widen

More air for a space.

## Raising.solid

Solid again: a ledge, a pillar, a step, an island.

## Raising.hollow

Air where a mover of its own stands in a wall (a secret door, a panel
that breaks), so the world's rock does not stand there too and it opens
onto a way through: the box of the prefab's cells carved into the space
of the air beside it (none when no air is beside it).

## Raising.level

A floor level a space's lamps light (in the prefab's lifts).

## Raising.keep

A cell a space keeps clear of railings (a bridge's end, a stair's
top), in the prefab's cells.

## Raising.doorway

The opening a port makes through the prefab's wall, as the air of
`space`, and the cell inside it kept clear, so nothing stands in the way
through.

Never through its own roof (that air would stand outside its walls).

## Raising.name

A name of the prefab's own, for targets.

## Raising.put_at

A point entity standing on a floor (the prefab's cells, z in lifts).

## Raising.put_box

A brush entity of one box (the prefab's cells, z in lifts).

## Raising.start

Where the player begins, facing a heading of the prefab's own.

## Raising.foe

A foe standing on a floor, of one of `kinds`, facing a heading; its
death fires `target` when one is given. Quake II's are told by their
names, the rest are Quake's. One that `waits` on a cue lies in wait
until it fires: Quake's wakes and comes for the player, Quake II's is
not there until then (TRIGGER_SPAWN). One given a `patrol` (points of
the prefab's cells on its floor) walks them round while idle.

## Raising.thin

Take foes out of a stretch's loose ones, all but `share` of them (at
random, rounded up when any are left at all), bosses staying whatever the
share. Foes that a cue wakes stay: an ambush is a fight of its own.

## Raising.path

A chain of path_corners through `points` (the prefab's cells) on lift
`z`, round again to the first when `loop`. Answers the first's name.

## Raising.cue

A cue of the entities `items`, wired once all are laid down.

## Raising.cue_name

A name for what a cue fires.

## Raising.wire_cues

Name every cue's targets (`Wire`), once all are laid down.

## Raising.touch

A touch of the prefab's cells box: fires its cue when a body walks
into it (once, or again and again); `message` is shown to who touches
it (a hint, a warning).

## Raising.secret

A secret: a box of the prefab's cells that counts as found when
touched (and fires its cue).

## Raising.waiting

Foes to lie in wait: a cue for `foe(..., waits=)`, fired to let them
loose.

## Raising.push

A button on a wall (as `button`) as a cue: pushed (or shot), it fires
what it is wired to.

## Raising.opened

A door (as `rising_door`) that opens only when its cue fires.

## Raising.sinking

A floor that sinks when its cue fires: a block of the prefab's cells
x0..x1, y0..y1 filling a shaft from lift `top` down `drop` lifts, that
goes down the shaft to its foot and stays (Quake's func_door moving
down), carrying whoever stands on it; rock under the shaft to sink into.

## Raising.drawn

A bridge (as `bridge`) drawn out when its cue fires.

## Raising.delay

A relay: fired, it fires what it is wired to `delay` seconds on.

## Raising.tally

A counter: fired `count` times (each by its own cue), it fires what
it is wired to; `message` counts down to who fires it.

## Raising.put_point

A point entity of `game`'s at the prefab's cell point (x, y), `z`
lifts up (not stood on a floor: in a wall, in the air).

## Raising.breakable

Quake II's breakable: a box of the prefab's cells drawn in the
district's wall that breaks apart when shot enough (`health`), firing
its cue's targets as it goes (a panel over a stash, a grate).

## Raising.spikes

Quake's spike shooter set in a wall at (x, y), `z` lifts up, firing
the way `direction` goes (0 +x ... 3 -y) each time its cue fires.

## Raising.explosion

Quake II's explosion at (x, y), `z` lifts up, when its cue fires: a
show, harmless (`damage` 0) unless told otherwise.

## Raising.sparks

Quake II's sparks from (x, y), `z` lifts up, out the way `direction`
goes, when its cue fires (a broken pipe, a shorting panel).

## Raising.timer

Quake II's timer: fires what it is wired to every `seconds` (a
little more or less), from the start.

## Raising.objective

Quake II's help computer: when its cue fires, the objective reads
`message` (the main one when `primary`).

## Raising.summon

A foe brought in when its cue fires: it stands sealed in a closet of
the prefab's cells (x0..x0+3, y0..y0+3, z0..z0+6, in rock where no one
goes) on a teleporter that wakes with the cue and sends it to (tx, ty)
on lift `tz`, facing a heading of the prefab's own (Quake's teleported
ambush).

## Raising.rising_steps

Steps that rise out of a floor when their cue fires: `count` blocks
of the prefab's cells, each a cell along the way `direction` goes
(0 +x ... 3 -y) from (x, y), `width` cells across, flush with the floor
on lift `z` until fired, then risen a lift more each than the last (a
stair up to lift z + count): drawn out as bridges are, so a proof reads
its steps as there once fired.

Quake's START_OPEN door placed where it stands risen: it waits
sunk its own height under the floor, in rock, and shuts up
into its step when fired (each on its own, DONT_LINK).

## Raising.train

A train: a platform of the prefab's cells `size` [across x, across y,
lifts thick] riding from point to point of `stops` ([x, y, z] in the
prefab's cells, each where the platform's low corner comes to) and round
again, waiting `pause` seconds at each. It runs from the start, or (when
`fired`) from when its cue fires.

## Raising.supply

A pickup lying on a floor, of `game`'s.

## Raising.rising_door

A door in the prefab's cells that rises when touched or fired, with
rock over it to rise into.

Rock in every solid cell over it, as high as it rises and a body's
height more, so nothing stands on it opened.

## Raising.button

A button on a wall: its face at the prefab's cell line `x` (or `y`)
facing `direction` (0 +x ... 3 -y, the way out of the wall), its middle
at (x, y) and `z` lifts up, pushed back into the wall when touched (or
shot, when `shot`).

## Raising.bridge

A bridge drawn out across a gap when fired: Quake's START_OPEN
func_door, its deck the prefab's cells x0..x1, y0..y1 with its top at
lift `top`, a block `sink` lifts deep. Until it is fired it lies sunk
under the floor of the pit below (`sink` takes in the pit and a lift
more), in rock, where nothing can stand on it.

## Raising.relay

A relay: firing `name` fires `target` too.

## Raising.counter

A counter: fired `count` times, it fires `target`.

## Raising.pool

A pool of liquid in the prefab's cells x0..x1, y0..y1, z0..z1, carved
as a room of its own (a deadly one glows): the liquid (`code` 2 water, 3
slime, 4 lava) fills it to a lift below its rim, so a swimmer jumps out
as from the originals' pools (`brim` fills it to the top). `both` puts
steps along its far side too, for a pool split across by a walkway.
Answers its space.

Steps up out of it along its near side, a lift a cell, so nothing
that falls in is kept there (unless `steps` says it need not be).

## Raising.teleporter

A teleporter: a pad on the floor at the prefab's cell point (x, y),
lift `z`, that sends a body touching it to (tx, ty) on lift `tz`,
facing a heading of the prefab's own.

## Raising.jump_pad

A jump pad on the floor at the prefab's cell point (x, y), lift `z`,
that throws a body over to (tx, ty) on lift `tz` (Quake III's
trigger_push at its target).

## Raising.secret_door

A secret door: a box of the prefab's cells drawn as the wall, that
opens (back, then aside) when shot, with rock round it to open into.
`direction` (0 +x ... 3 -y) is the way it slides back into the wall.

## Raising.way_out

The way out: a pad of the slipgate's light on a floor, the box that
ends the level over it, and a lamp.

## Raising.join

The passage from the way out of `before` into the way in of `after`:
as wide as both doorways taken together, with a double door halfway
along whose halves slide apart into its walls. The door wants what the
way out's port says (a key, or its targetname fired).

A cell of passage at a time: a landing, then a lift a cell up (or
down) to the far landing.

The door on the first landing (halfway along a level passage).

A plain way on is as often an open arch as a door (the arenas'
always: their spaces run into one another).

## Raising.loop_passage

A way back (`Loop`) from `later`: its passage a leg at a time, each
leg a corridor climbing or falling a lift a cell where it must, and a
door two cells in from `later`'s way out, opened by walking up to it
from that side (so it never lets a body round what bars `later`).

The door across the first leg, and the touch before it.

## Raising.join_route

A passage laid as a route (`Lay.place_by_cells`): each leg a corridor,
and the double door across the first leg.

## Raising.passage_door

A double door across a passage: a slab a half cell thick at `mid`
along it (x when `along_x`), from `lo` to `hi` across, split at its
middle, each half sliding into its own wall; it wants `gate` (a key, a
targetname, or nothing).

Passion's doors say the keys they want outright.

## Raising.weave

Ways between stretches that their passages do not make, as the
originals' stretches meet: a hatch in a stretch's floor that drops a
body into one it was reached through, under it (a way back the branch
did not come by), and barred windows between stretches side by side
(a look into what is ahead, or down into what is behind).

## Raising.vault

Ceilings of the stretches' big rooms risen into the rock over them, as
the originals' great halls stand far taller than their floors are wide: each
room's air under a flat ceiling of its own, raised flat, in steps inward or
round a lantern in its middle (by the stretch's dice, some left as they
were). Only where rock stands all the way up and on every side, so it opens
into nothing; never over a mover's or a thing's reach.

## Raising.vault_stretch

No higher than the original's own halls stand.

## Raising.rock_over

How many lifts of rock stand over a cell at (x, y) above lift z, it and
its eight neighbours, up to `most`.

## Raising.vault_patch

How much headroom the middle of the room has now.

The stretches stand as tall as they mean to: this lifts the big rooms
left low, to well under the original's tallest.

As high as half the room may rise, the columns too low left out.

Whole bays only, no spurs a cell wide along what was left out.

How far in from the risen part's edge each column stands.

## Raising.entity_boxes

The boxes the entities take, in the world's cells (z in lifts):
[x0, y0, z0, x1, y1, z1] each, a point entity a cell round its origin.

A mover takes all it may move through: as far again
as it is big any way, and a lift its whole fall.

## Raising.clear_of_entities

Whether a box of the world's cells is clear of every entity's.

## Raising.level_floor

Whether the cells x..x+2, y..y+2 and the ring round them are all
level floor on lift z, room to stand over them, none in liquid.

## Raising.hatch

A hatch two cells square in `upper`'s floor, over `lower` (a stretch
it was reached through), dropping a body four to twenty-two lifts onto
level floor of `lower`'s, clear of every entity; the rims kept free of
railings and props. Whether one was cut.

It lands on a floor one of `lower`'s ways stands on (its main
floors, walked from), never a pit or a ledge of its own.

Solid under the floor, then the lower's air down to its
own floor.

## Raising.window

A barred window two cells wide and three lifts high through the
walls between `one` and `other` where they stand side by side (four
cells apart at most), its sill two lifts over a floor of one of them
and the other's air beyond, every cell between solid. Whether one was
cut.

## Raising.shortcut

A way back from `later` into `older` (a stretch it was reached
through) where the two stand side by side, four cells apart at most: a
passage four cells wide and six lifts high through the walls between,
level with a floor of each, and a door across it opened by walking up
to it from `later`'s side, so it is a way back and never a way round
what bars the way to `later`. Whether one was cut.

Floor to walk up to the passage on both sides,
dry, two cells deep.

The walls between solid, and the cells beside
the passage too, for the door's halves.

The door halfway through; the touch that opens it
on `later`'s side of it.

## Raising.settle_liquids

The liquid cells as brushes the world keeps: runs of one liquid
merged into boxes (along x, then y, then up), each side's contents said
outright (lava 8, slime 16, water 32).

## Raising.rock_round

Rock in every solid cell of a box of the prefab's cells (z in lifts),
for a mover to move into.

## Raising.settle_rocks

The rock doors open into, each box cut short of any air (its cells
taken whole), as caulk the world keeps; and the solid cells of each
`fills` box, in runs along x.

## Pace

The rhythm of a level's fights, as the originals have it: long quiet ways
with a stray or two, and foes bunched where it matters. Walks the level from
its start and gives each stretch its part, a rest after a fight more often
than not, a fight where a key lies or the way out does, and takes the stray
foes out of it to suit (fewer in the first levels of a run).

## Pace.go

A crowded original keeps more of its foes, an empty one fewer (the
arenas, fought with bots, as a middling one).

## Raise

Raises a laid chain: each prefab carves itself (its own ability), then
the passage from the one before it is cut.
