# transform

Transforms of an essence that keep what it is but blur where it came
from: the whole of it mirrored and turned, and the things a player must get
to (keys, plates, switches) moved to other places reached before what they
open. Each works on a copy of the essence's graph; a token moved is kept
only if the graph still proves clean with it there.

## copy_graph

A copy of a graph (its text read back).

## turned

A point turned a quarter `turns` times about the origin, after being
mirrored across x when `mirror`.

## turned_box

A box turned as `turned` turns its points.

## turned_yaw

A facing (degrees) turned as `turned` turns points.

## turn_graph

Mirror and turn a graph in place: its places, moves, gates, openers,
things and the start's facing.

## move_tokens

Move the things a player must get to: each key, plate or switch (an
opener done where it stands, not one shot from afar) to another place of
the same stage or an earlier one (reached with no more than the place it
stood in), on firm dry floor. A move that breaks the proof is undone.

Keys first, then plates and switches; a few at most (each move is
proven).

## transform_essence

An essence transformed for a level: a copy turned and mirrored by the
dice, its tokens moved when `move` asks, its stages found again.
