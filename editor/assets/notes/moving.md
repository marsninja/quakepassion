# moving

Materials that move: which frame of a row is shown at a time, and a
picture warped the way the games draw their liquids. Nothing is drawn.

## warps_name

Whether a material's name says it warps: Quake's liquids begin with a
star (after whatever folder or game the name is kept under).

## frames_rate

How many frames a second a game shows a row of them at: Quake five,
Quake II two.

## frame_now

The frame of a row of `count` shown at `clock` seconds by a material
that is itself frame `lead` of the row: every one of the row goes round
in step, each beginning from itself.

## warped

A picture warped as at `clock` seconds: each way across it is pushed by
a wave that runs along the other, an eighth of the picture at its most
(Quake pushes 8 texels of a 64 texel picture), wrapping at the edges as
the texture tiles. `rgba` is four bytes a texel.
