# skies

Skies: Quake II's and Quake III's sky boxes, six square sides about the
eye. Each texel of a side is painted from the direction it looks along,
with noise in three dimensions, so the sides meet without a seam: a
gradient from horizon to zenith, clouds or nebulae over it, and stars where
the sky is dark.

## SKY_SIDES

gl_warp.c st_to_vec, as the engine's sky box draws it (engine/render/
world_mesh.jac SKY_BOX_AXES): for each side, in the order the images
load, which of (s, t, 1) each world axis takes, negative for reversed.

## side_direction

The direction a texel (u, v from 0 to 1, from the top left) of a side
looks along, unit length.

## side_of

Which side a sky image's name is (its last two letters), or -1.

## SKY_MOODS

The colourings a sky takes: horizon, zenith, cloud and haze.

## sky_side

Paint one side of a sky named `stem` (its sides share it), `size` texels
square.

Clouds lie in a layer: flattened toward the horizon.

Stars where the sky above is dark and clear.
