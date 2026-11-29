# sprites

Sprites: the flat pictures the games draw facing the eye (explosions,
bubbles, flashes, BFG blasts), a picture for each frame of their animation.

A sprite is drawn from its name and how far through its frames the picture
is: an explosion is a fireball that swells and burns out, a bubble a ring of
light, a flash or a light a star of glow. Quake keeps a sprite's pictures
inside its .spr; Quake II keeps them as .pcx files its .sp2 names.

## sprite_picture

One frame of the sprite `name`, `phase` (0 to 1) of the way through it.

A fireball: as wide as the phase swells it, burning out.

## spr_bytes

A Quake .spr: the original's header with the frames' greatest size, then
each frame (its pivot, its size and its pixels as palette numbers).

## sp2_bytes

A Quake II .sp2: each frame's size, pivot and picture's name.
