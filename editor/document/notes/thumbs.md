# thumbs

Small pictures of brushes for a list: their edges as lines, seen from
above one corner, drawn into a picture of four bytes a texel. Nothing here
knows of the window.

## sketch_edges

The edges of brushes: each side's outline, corner to corner.

## seen_from_corner

Where a point of the world falls in a view from above one corner: x and
y run down to the right and to the left, and height goes up the picture.

## line_texels

A line of texels from one place to another (both ends in).

## sketch

A picture of edges seen from above one corner, fitted to `width` by
`height` with a margin, in one colour on nothing (texels not drawn are
clear). Four bytes a texel.

In the middle of the picture, whichever way it has room to spare.

## waveform

A sound's shape as a small picture: for each column of `width`, a line
from the quietest to the loudest sample that column covers, in one colour on
nothing. `samples` are 8-bit unsigned or 16-bit signed little-endian (`wide`
bytes each), `channels` to a frame (the first is drawn). Four bytes a texel.
