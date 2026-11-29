# leak

The leak finder: whether the inside of a level reaches the void.

A level that is to be lit and culled properly is sealed: nothing inside it
can see out. The search floods from where the entities are, a cell at a
time, stopped by brushes; if it gets past the box round every brush the
level leaks, and the way it got there is the line to follow to the hole.

## LeakReport

What a search found: whether the level is sealed, the way out when it is
not, and whether the search gave up (too large to flood at this cell size).

## find_leak

Flood from `starts` through the space the brushes leave, in cells `cell`
units across, visiting at most `budget` of them.

Nothing to be inside of: everything is the void.

Whether a step from one point to the next is stopped by a brush.

Back from the void to where the flood began.
