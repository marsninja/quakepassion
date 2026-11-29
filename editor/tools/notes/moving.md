# moving

Materials that move, played in the browser: a row of frames shown one
after another at its game's pace, and liquids warping. `ed_animate` turns
it on and off; off, every picture is the still one again.

## MovingPictures.since

Seconds since the pictures were last changed, and how many times they have been.

## MovingPictures.rows

What is known of each material seen: its row of frames (itself
alone when it does not move) and whether it warps.

## MovingPictures.small

Small pictures by material, and the materials whose picture in
the browser is no longer its own.

## MovingPictures.moving_now

How many of those listed now move, for the dump.

## MovingPictures.little

A material's picture, small, or None when nothing holds it.

## MovingPictures.still

Give every changed picture back its own.

## MovingPictures.tick

Only so many are looked up a turn: a game's whole list is long.
