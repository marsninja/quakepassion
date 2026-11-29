# sky

A made level's sky.

A Passion level's sky materials are its rooms' ceilings like any others, in
the proof and in collision. What they show is decided here, once a level is
open: one sky for the level, of the game its open rooms' kit comes from, and
every sky material in it shows that one.

  Quake: the material's own two scrolling layers.
  Quake II: the `env/` box its original's worldspawn names. A kit knows the
  original it was read from; a sky material is a tile that does not say.
  Quake III: the far box and clouds of the material's shader.

The worldspawn's `_sky` and `_sky_source` say which, for a generated level;
a level made otherwise (a studio scene, `sky` in its worldspawn if it likes)
takes its commonest sky material. Whatever cannot be found leaves the level
drawn as it was.

## material_of

A level's name for a texture, as a material's: without the mark a swatch
stands in with when the game's archives lack the image.

## sky_material

Whether a material is a sky: as the games tell, by name for Quake (`sky4`)
and Quake II (`e1u3/sky1`), by its shader for Quake III.

## chosen_material

The material a level's sky comes from: what its worldspawn says, else the
sky material most of its faces are drawn with.

## quake_layers

The texture whose two halves are Quake's layers: the one a material names
(in a level a Quake texture goes by its name alone), else the first there is.

## box_fields

What a Quake II sky is: the worldspawn's own fields, else those of the
original its kit was read from, as a map would have them.

## raise_sky

Show a level's sky materials as a sky. Raises when the archives lack what
the sky needs, with the level as it was.

SP_worldspawn CS_SKYROTATE and CS_SKYAXIS, as a Quake II level's.

A level begun again reopens the same data.
