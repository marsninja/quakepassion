# graph

The level graph: one graph of what a level lets a player do, read off any
level the engine loads (an original, a studio scene, a generated level),
the graph the bots route and plan by and the one Passion generates from.

Its layers, each joined to the next by edges:

- **places**: where a body stands, the navigation's areas, each with its
  floor and what the level had over it (air, sky, liquid), joined by
  `Move`s: walked, dropped, jumped, swum, lifted, teleported, pushed. A move
  is *must* when it surely works (jumps are run through the engine's own
  player movement to see that they land) or only *may* when it might happen
  (a fall or a jump off any ledge, wherever it lands);
- **gates**: the movers that bar places until something opens them, each
  wanting tokens (`open:<model>`, or keys), and the **openers** that give
  them (press, touch, shoot, pick up, kill), each done from places;
- **things**: monsters and supplies, each standing in a place;
- **stages**: each place's progression stage, the tokens it takes to get
  there (`prove.jac` finds them).

It is kept on disk as lines of text (`write_graph`, `read_graph`) so an
original read once is not read again.

## Place

Where a body stands: a navigation area. `floor` is the floor's height,
`roof` how much air the level had over it, `surface` its liquid's top.

## Place.liquid

0 none, 1 water, 2 slime, 3 lava.

## Place.deadly

A body here dies (lava, slime, a hurting volume): no softlock.

## Place.mover

The mover whose doorway it is, 0 for none; found with the movers
at rest (a bridge drawn out), not posed for travel.

## Place.flags

The area's flags and contents as botlib keeps them.

## Place.exits

The levels its ways out lead to (an exit's map), when it is one,
and the tokens it takes to be one (a mover ridden down into the
exit's trigger: what sets it going).

## Place.stage

Its progression stage: the tokens it takes to get there (a mask
over the graph's tokens), -1 unreached.

## Move

A way from one place to another: how it is taken (botlib's travel
types), the mover it rides, and whether it is sure or only possible.

## Move.start

Where it is taken from and arrives, and how long it takes (a
hundredth of a second each): what a router follows.

## Move.fall

Found by running a body off a ledge (no router follows those).

## Move.gate

A gate whose shut volume the way passes through (a hatch over the
water it drops into): it wants what opens that gate.

## Move.face_num

What a shipped AAS file says of it beyond its kind (botlib's
facenum and edgenum), kept for its router.

## Gate

A mover that bars places (or a lift its ride) until its tokens are held:
`open:<model>`, or every key it wants. `box` is where it stands shut.

## Gate.travel

How far a lift travels from its top, and how a door moves to open.

## Gate.lowers

Whether it is a floor that lowers to open (a body rides it down).

## Opener

Something a player does that gives a token: press, touch, shoot, pick
up (a key), kill; at `point`, done from the places it is `DoneFrom`.

## Opener.what

A key's classname, a monster's: what stands there.

## Opener.needs

The tokens it gives its token only with (a counter's door opens on
the last of its buttons: each button's own token first).

## Thing

A monster or a supply: its classname, the game it is from, where it
stands, its spawnflags and facing.

## LevelGraph

The graph's root: the level it was read off and how.

## LevelGraph.arena

An arena: no way out of its own (Quake III's).

## graph_places

The places of a graph.

## places_by_area

The places of a graph by area.

## graph_tokens

The tokens of a graph, in a fixed order: what openers give, then what
gates want that nothing gives.

## thing_place

The places a thing stands in, an opener is done from, a gate bars.

## graph_text

A graph as lines of text.

## graph_from_text

A graph from its lines of text; None when they are not one, or of
another version.

## write_graph

Keep a graph on disk.

## read_graph

A graph kept on disk, or None.
