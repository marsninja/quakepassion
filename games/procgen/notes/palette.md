# palette

Generated palettes: the 256 colours Quake and Quake II draw everything in.

A palette is laid out as the games' were, in rows of sixteen shades of one
family of colour, because the games' rules name colours by their place in
it: Quake's blood is drawn from its fifth row, its explosions climb its
seventh, a player's shirt and trousers are the second and seventh rows
recoloured, and the last thirty-two colours are drawn unlit (fullbright).
So each row here is a family chosen for that role, shaded from dark to
light (or light to dark where the games ran a row that way), and the colours
in the row come from a curve, not from the originals.

A picture is put into a palette by finding each texel's nearest colour among
those allowed; a table over a coarse cube of colours makes that quick.

## Family

One row: its darkest and lightest colours, and whether it runs light to
dark.

## family_shades

A ramp of sixteen shades from a family: a curve through its darkest and
lightest that bends toward warmth in the middle, as paint does.

A gamma bend: more dark shades than light, as the games had.

## quake_families

The families of Quake's rows, in its order: greys, earth browns,
blue-greys, greens, reds, rust, golds, flesh, purples, crimsons, stone
tans, olive greens, yellows, blues, and two rows of fullbright fire and
light.

## quake_fullbrights

Quake's thirty-two fullbright colours: fire from deep orange to white
heat, then reds, light blues, and last the colour a texture leaves clear.

255: what a "{" texture and a sprite leave transparent.

## quake2_families

Quake II's families. Its palette was laid out differently: no fullbright
rows, greys first, then families its particles name by place: the
railgun's blues at 0x74 (the eighth row), the BFG's greens at 0xd0 (the
fourteenth), and in the fifteenth the blaster's yellows (0xe0) and then
blood's reds (0xe8), half a row each.

## Palette.lit_count

How many colours from the start a lit texel may be (Quake: 224).

## Palette.bytes768

The palette as 768 bytes.

## Palette.nearest

The nearest of the first `count` colours to `c`.

## Palette.index_of

The nearest lit colour, through a table over a cube of 32 steps a
side, made the first time it is asked.

## Palette.indices

A picture as numbers into the palette, with a little ordered dither so
that smooth ramps do not band. Where `glow` is given and over a half, the
texel takes the nearest fullbright colour instead (Quake's lights); where
the picture is clear, `clear_index`.

## Palette.picture_of

Numbers into the palette back to a picture.

## quake_palette

Quake's palette, generated.

## quake2_palette

Quake II's palette, generated: sixteen families (the fifteenth split into
yellows and reds), the last colour clear.

## quake_colormap

Quake's colormap.lmp: 64 rows of light, brightest first, each the 256
colours as they look at that light, put back into the palette; row 32 is
the colours themselves. The fullbright colours stay as they are in every
row. One more row (the 65th) follows, as the file has it.
