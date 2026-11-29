# derive

Derived prefabs: the stretches of the original levels raised again from
their blueprints (`blueprint.jac`), as they are.

A region of a blueprint becomes a `Piece`: its cells, its box (a wall a
cell thick round them), and its doorways, the doors the level was cut at.
For each doorway the piece knows which way it faces, whether a passage can
leave it straight out to the box's face without running beside the piece's
own rooms, and what its door wanted: a key, or a targetname its own
buttons and triggers fire (then it is the piece's own gate, a way out of it
only), or nothing.

A `Derived` prefab raises a piece cell by cell, liquids and all, with the
original's own entities (doors, buttons, lifts, triggers, monsters, items,
lights), their names made its own and their headings turned with it. The
original's start becomes a level's start, its way out a level's slipgate.

## DERIVED_DROPPED

Entities a piece does not keep as they are: the original's starts (one
becomes a level's start), its way out (a level's slipgate), and what only
the original's episode wanted.

## Doorway

A door a piece was cut at, in the blueprint's cells: its doors, the
face of the piece it opens in (0 +x, 1 +y, 2 -x, 3 -y), its span along that
face (a0..a1) and its floor and top in lifts; the cells a passage through
it cuts (the doorway and on out to the face); whether that passage stays
clear of the piece's own rooms; what its door wanted, and whether the
piece itself gives that (its own buttons, or its own key).

## Doorway.out_x

Where a passage leaves it: the middle of the doors' outer face, in
the blueprint's cells.

## Doorway.reach

The piece's doorways (by number) a body reaches from this one
without leaving the piece, and whether it reaches its way out.

## Piece

A region of a blueprint made ready to raise: its box in the blueprint's
cells, its doorways, whether it holds the start or the way out, the keys it
gives, and the district whose materials it takes.

## Piece.cells

Its air, in its own cells (from its box's low corner).

## Piece.start_reach

The doorways a body reaches from its start without leaving it.

## Piece.freed

Doors of the original freed in it: what opened them is not in it,
or nothing could reach what opened them.

## Piece.can_begin

Whether it can begin a level, stand between two others, or end one.

## derived_district

The district of an original: the kit read off it, else its game's
first.

## derived_openers

Everything that fires a targetname, through relays and counters.

## derived_key

The key a door wants by its spawnflags (Quake's 8 gold, 16 silver), or
"".

## derived_doorway

A doorway of a region through the doors of one cut.

Which side of the doors the region is on: the passage leaves the
other way.

The passage's cells are the doorway's; it leaves from the doors'
outer face, which must not lie beside the region's own air (a wall's
cell apart).

What its door wanted, and whether the region gives it.

## derived_stuck

The doors (by model) whose openers no place reaches in the original:
freed wherever they are raised again.

## derived_groups

Group a piece's places by what a body walks between without leaving it:
moves through a doorway it was cut at lead out; a gate in it bars the way
unless it is freed or what opens it is done from the piece's own places.
Its doorways learn the groups they open on, and the piece its start's and
its way out's.

What nothing in it fires is freed when it is raised (`put_thing`).

The moves a body takes inside the piece, one way each.

The places within two cells of each doorway.

## derived_flood

The places reached from `starts` by `onward` moves.

## derived_pieces

The pieces of a blueprint: each region with a doorway, made ready.

## derived_library

The pieces of several originals (`game:map` each).

## derived_live_names

The targetnames something in a stretch still fires (`things` its
entities' indices), each with how many of its things fire it: what its
buttons, triggers, monsters and pickups fire, and on through its own
relays and counters once those are fired.

## Derived

A stretch of an original, raised again as it was.

## Derived.choose

Any doorway is a way in: one its own gate shut becomes its
entrance (its puzzle a side to it), as the proof allows.

Laid by whichever way in fits (`Lay`); the rest are ways out.

## Derived.rise

The passages through the doorways used, out to the box's face.

## Derived.put_thing

Put one of the original's entities down where it stood in the piece,
its names its own, its heading turned with the piece.

A teleporter whose destination is in another piece goes nowhere.

What only another stretch fired: a door or lift opens to a touch,
a bridge drawn out by it is drawn out already, a counter counts
what is left of its inputs.

A bridge drawn out, or a slab that is a floor until it is
fired, stays where it shuts: a wall, there for good. A door
across a doorway opens to a touch.

A Quake key door (spawnflags 8 gold, 16 silver) says its key as
Passion's doors do.

At 32 units a cell a wall can stand a cell thicker than the
original's: what stands in it gets its cell back (a button a
niche, a monster or a pickup the air it stands in).

Rock round it as far as it is big, for it to open into.
