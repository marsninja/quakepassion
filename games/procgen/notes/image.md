# image

Colour pictures made from fields: three channels and a coverage, each from
0 to 1. A field becomes colour through a ramp (a list of colours it runs
along), pictures are laid over each other through a field used as a mask,
and light and dirt darken them through fields of their own.

## Rgb

A colour, each part from 0 to 1.

## hex_rgb

A colour from its bytes, as `hex_rgb("8a6d4f")`.

## Picture.rgba

Four bytes a texel, a row at a time from the top.

## Picture.rgb_bytes

Three bytes a texel.

## filled

A picture of one colour.

## along

The colour `t` (0 to 1) of the way along a ramp of evenly spaced colours.

## ramped

A field coloured along a ramp.

## masked

`top` laid over `under` where `mask` is 1, blending where it is between.

## lit

The picture lit by a field: 0.5 leaves a texel as it is, 0 makes it
black, 1 twice as bright (clamped); `strength` scales the effect.

## stained

The picture darkened toward `tint` where `amount` is high (dirt, soot,
rust).

## resized

The picture at another size, by nearest texel (a generated picture is made
at its own size; this fits one to a slot that asks for another).

## enlarged

The picture at another size, sampled smoothly and wrapping at its edges,
so a picture that tiles still tiles when enlarged.

## graded

The picture graded toward a tone (red, green, blue, spread, saturation;
games/procgen/tones.jac): its mean colour moved to the tone's, its lightness
spread about that mean scaled to the tone's spread and its colours' distance
from grey scaled to the tone's saturation, each by `strength` (1 all the
way). Measured over the texels it shows (coverage of a half or more); its
coverage is kept.

## glowed

A glow (a picture added over what is behind it) brought to a mean
brightness and saturation by a gain alone, so its black stays black:
`luma` the mean the picture should have, `saturation` its mean distance
from grey.
