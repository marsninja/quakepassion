# writers

Generated pictures and sounds written as the games' own files: Quake's
miptex (as `miptex/<name>.mip`), Quake II's WAL and PCX, Quake III's TGA,
and WAV for all three.

A Quake or Quake II texture keeps four sizes of its picture, each half the
last; each is made by averaging the size above it (glow too), then put into
the palette, so a light stays a light as it shrinks.

## halved

A picture and its glow at half the size each way.

## mip_levels

The four sizes of a painting as numbers into a palette.

## miptex_bytes

A Quake texture as a map holds it (a miptex), empty when its sides are
not whole sixteens. A sky keeps its fullbright colours out (Quake draws a
sky unlit anyway, and clears its near layer where it is black).

## wal_bytes

A Quake II WAL: the name, the size, where its four pictures are, the next
frame of its animation, and the flags, contents and value a map compiler
gives the faces using it.

## pcx_bytes

A PCX: eight bits a texel run-length coded, with the palette after it,
as Quake II keeps its pictures and skins.

## tga_bytes

A TGA: uncompressed, 32 bits a texel (24 when the picture is opaque),
rows from the top.

## wav_bytes

A WAV of one channel: 8 bits (Quake's) or 16, with a cue marking where it
loops when `loop` is not negative (Quake loops an ambient sound from its
cue).

## qpic_bytes

A Quake picture lump (a qpic: its width, its height, its texels as
palette numbers).

## wad2_bytes

A Quake WAD2 of lumps: each (name, kind, bytes).

## indexed

A picture as palette numbers with `clear` where it is clear, never using
`clear` (nor, when `avoid_zero`, colour 0) where it is not.

## ArchiveWriter

An archive written as it is filled: each file goes to disk as it is
added, and only the directory is held until the end. A Quake or Quake II
PAK, or a Quake III PK3 (a zip, stored).

## ArchiveWriter.begin

The header is written again at the end, when the
directory's place is known.

## ArchiveWriter.add

Add a file; a name already added is skipped (the first stands).

## ArchiveWriter.finish

Write the directory and close the file.

Opened for update, a file is written from its start: the header
again, now with the directory's place.
