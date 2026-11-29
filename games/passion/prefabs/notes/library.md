# library

The library of hand-made prefabs: every original's stretches, each by
the original it was drawn from, its name, and the part it plays in a
level:

- `start`: holds the level's start;
- `flow`: a stretch passed through, a way in and a way on;
- `hub`: a stretch with ways on enough for a branch to leave it too;
- `keyroom`: holds a key (silver or gold, as asked), the end of a branch;
- `end`: holds the way out;
- `gate`: holds the way out behind a door that wants a key.

Each original's module says its stretches and makes them by name.

## FAMILIES

The families of originals a level is made of, each a set that belongs
together (an episode, a unit, a run of arenas of one kind), so that one level
holds together and the next differs from it.

## library_stretches

The library's stretches, [original, name, role] each.

## make_stretch

Make a stretch of an original by its name; `key` the key a key room
holds or a gate wants.
