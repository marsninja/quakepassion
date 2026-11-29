# texwrite

Pictures written as the games' own wall textures: a Quake II WAL, a
Quake texture (a "miptex", as a WAD or a level holds it) and a WAD of them.
Both keep a picture at four sizes, each half the one before, as numbers
into the game's palette of 256 colours.

## rgba_halved

A picture at half its size each way: every texel the mean of the four
it takes the place of. Sizes that are odd lose their last row or column.

## mip_indices

The four sizes of a picture as numbers into a palette: whole, half, a
quarter and an eighth.

## texture_refusal

Why a picture cannot be a wall texture of the games: its sides must be
whole sixteens, so that its smaller sizes are whole. Empty when it can.

## fixed_name

A name in so many bytes, cut to fit with a nothing after it.

## write_wal

A picture as a Quake II WAL: `rgba` is four bytes a texel, a row at a
time from the top, and `palette` Quake II's 256 colours. Empty when the
picture cannot be one (texture_refusal says why).

## write_miptex

A picture as a Quake texture: its name, its size, where its four sizes
are, and they. Empty when the picture cannot be one.

## write_wad

A Quake WAD of textures: each (name, the texture's bytes as
write_miptex gives them). Names are cut to fifteen letters, as a WAD keeps
them.

Where each lump begins: after the twelve bytes that begin the file, on whole fours.

68 ('D') is a texture with its four sizes; not packed.

## texture_short

The name a material's picture goes by as a texture of its own: what
follows its game or `file:`, without folders or an ending, in small
letters ("q2:e1u1/metal1_1" and "file:walls/Metal1_1.png" are both
`metal1_1`).
