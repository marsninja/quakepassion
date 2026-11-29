# embed

Re-embedding and splicing: an essence laid out anew, or with a region of
another essence in place of one of its own, before it is sculpted.

The essence's places are split into regions: its progression's stages when
it has more than one, else sections across its longest side. Each region is
a rigid piece; the ways between pieces are its connections.

- **Re-embedding** spreads the pieces apart and turns each by its own
  quarter, then joins every connection by a new passage: places laid along
  a path routed through the gaps (blocks of two cells, stairs a lift a
  cell), walked both ways, from where the connection left one piece to
  where it arrived in the other.
- **Splicing** takes one piece out and puts a piece of another essence in
  its place (one with at least as many connections), its connections
  joined to the old ones' ends by passages; what the piece held comes with
  it (its gates and openers, their tokens renamed).

Both edit a copy of the essence's graph; nothing here proves anything. The
level made from the result is proven like any other, and a candidate that
does not prove is passed over.

## Piece

A piece of an essence: its places, its box (across), and where it is
moved to (a shift, and quarter turns about its middle).

## Piece.placed

A point of the piece where it now stands.

## Joint

A connection between two pieces: the move it was, from and to.

## split_pieces

The pieces of a graph: by its stages when it has more than one (each
stage's places, stages of one or two places joined to their neighbours'),
else three sections across its longest side.

The small stages join the piece of the nearest place that has one.

## pieces_of

The pieces and their joints: one joint for each pair of pieces the
essence moves between (the move from the place nearest the two pieces'
middles), walking first.

## piece_blocks

The blocks (64 units) a piece's places cover where it now stands, with
a margin of `margin` blocks.

## spread

Lay the pieces out anew, as close as they fit: each turned by the dice,
the largest first where it stood, each after it slid out from the middle
of them all (a block at a time) until a gap of `EMBED_GAP` blocks keeps it
from every piece laid before it.

## place_pieces

Move a graph's places, moves, gates, openers and things with their
pieces.

## nearest_piece

The piece whose box is nearest a point.

## taken_blocks

The floors (in lifts) of a graph's places in each block (64 units),
spread a margin of blocks: a passage may cross a block only well over or
under them.

## clears

Whether a passage's floor at lift `z` clears every floor of a block:
nine lifts over or under each (its air and a slab between).

## heap_push

Push onto a min-heap of [cost, ...] lists.

## heap_pop

Pop the least of a min-heap.

## route_passage

A passage's blocks from one point to another ([x, y, lift] each, lifts
of 16 units), over or under what stands in the blocks it crosses (the
ends' own excepted), climbing a lift a block at most; empty when none is
found.

## lay_passage

Lay a passage's blocks as places (each a block of floor), walked both
ways from block to block and from its ends to the places it joins.

## cut_joints

Cut the moves between pieces (their joints are passages now).

## reembed

An essence re-embedded: a copy split into pieces, spread and turned, its
pieces joined by routed passages. None when a joint cannot be routed.

## splice

An essence with one of its pieces replaced by a piece of another (one
with at least as many joints), the new piece's connections joined to the
old ones' ends by passages. None when it cannot be done.

The piece to replace: one that holds neither the start nor a way out.

Out with the old piece: its places, and what stood or was done there.

In with the new: its places renumbered past the essence's, set down
where the old piece stood (middle on middle, floor on floor).

Its things come with it (re-cast like the rest).

Its joints, matched to the old piece's: the new piece's places nearest
where its own joints were, joined by passages to the old ends.
