# bits

What the bits of a brush side's contents and surface flags are called.

A Quake II or Quake III map file keeps three numbers on every side of a
brush: what the brush is made of, how the face behaves, and a value. Each
game reads the bits its own way; Quake's map files have none.

## Q2_CONTENTS

Quake II's contents (q_shared.h CONTENTS_*), by bit.

## Q2_SURFACE

Quake II's surface flags (q_shared.h SURF_*), by bit.

## Q3_CONTENTS

Quake III's contents (surfaceflags.h CONTENTS_*), by bit.

## Q3_SURFACE

Quake III's surface flags (surfaceflags.h SURF_*), by bit.

## bit_table

A game's names for the bits of a side's "contents" or "flags", each with
its bit. Empty for a game whose maps keep none, and for the value.

## bit_names

The names, lowest bit first.

## bit_of

The bit a name stands for in a game, or -1 when the game has no such name.

## bits_named

A number's bits by their names in a game, lowest first; a bit the game
has no name for is given as its number. "none" for nothing.
