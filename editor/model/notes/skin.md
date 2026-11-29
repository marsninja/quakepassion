# skin

A model's skin: where each point of a part lies on its picture, and the
picture itself. A point's place is two numbers from 0 to 1, across and down
the picture; the tools here move, stretch, turn and flip the places of the
picked points, lay a part flat onto its skin by looking along an axis, and
paint the picture, on the skin or through the model.

## places_box

The box round the places of some points: [u low, v low, u high, v high]
(all of them when none are named; a square of nothing when there are none).

## places_moved

The places of some points moved across and down.

## places_scaled

The places of some points stretched about the middle of their box.

## places_turned

The places of some points turned about the middle of their box.

## places_flipped

The places of some points mirrored within their box: across (`"u"`) or
down (`"v"`).

## places_projected

The picked points laid flat on the skin by looking along an axis (0 x,
1 y, 2 z): what is seen from there fills a rectangle of the skin, [u low,
v low, u high, v high], the right way up.

Across the view and up it, seen from the far end of the axis.

Up the view is up the picture: its rows run down.

## Skin

A picture to paint on: four numbers a texel, red, green, blue and how
solid, row by row from the top.

## Skin.at

The colour at a texel: [red, green, blue, solid].

## skin_filled

A skin of one colour.

## skin_dab

Paint a dab on a skin at a place on it: a disc of so many texels, solid
to its edge, or with `soft` strongest at its middle and fading to nothing
(an airbrush). `strength` from 0 to 1 is how much of the colour is laid,
and a `pattern` lays it only on the texels that pattern covers.
Answers how many texels it touched.

## skin_colour

The colour at a place on a skin: [red, green, blue], for taking up a
colour that is already painted there.

## place_under

Where on its skin a line of sight meets a mesh: [u, v], or none when it
misses or the mesh has no skin laid on it. For painting through the model.

How much of each corner the place is: by the areas it cuts the triangle into.

## skin_tga

The skin as a TGA file: uncompressed, 32 bits a texel, top row first.

No name, no palette, a true-colour picture; its origin at the top left.

## tga_skin

A skin from an uncompressed TGA of 24 or 32 bits, or none.
