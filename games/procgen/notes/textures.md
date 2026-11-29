# textures

Wall textures: one recipe for each family of surface (brick, stone, metal
plate, tech panel, wood, rock, ground, lights, buttons, liquids, skies...),
and a walk that chooses a texture's family from its name and what is known
of it.

Families are nodes under a `Families` node (games/procgen/families.jac);
each lists the words that call for it, and a walker over them picks the one
that best fits a texture's name. The
name also seeds everything random in the painting, so a texture looks the
same every time, and a texture's animation frames (Quake's `+0name` to
`+9name`) share one seed and differ only in their frame.

Recipes measure in texels, not in parts of the texture: a brick is about
sixteen texels tall whatever the texture's size, so the world keeps one
scale.

## Paint

What a recipe painted: the picture, and where it glows (1 where the texel
should be drawn unlit, as a light is; Quake's fullbright colours).

## Variation

What a painting may vary on: the texture's size, its seed, which of its
family's colourings it takes, its animation frame and the words of its name.

## Variation.release

Let go of every recipe this painting made.

## Variation.pick

Of `count` choices, the one this texture takes.

## Variation.amount

A number from `low` to `high` this texture takes for `label`.

## Variation.fit

How many repeats of something `size` texels long fit across `span`.

## FamilyBook

The families and their words, the first time they are asked for.

## FamilyBook.matched

The family whose words a name has; "" when it has none.

## FamilyBook.choose

The family for a texture name (lowercase, as a game names it).

The prefixes Quake gives its liquids and animations say what they are.

A name that says nothing: stone, metal or brick, by its seed.

## colourings

Colourings: for each family a few ramps (dark to light) to choose between.

## ramp_for

A recipe's ramp: the family's chosen colouring.

## weathered

Dirt gathered in creases and grime over the whole, on a lit picture.

## metal_paint

Diamond plate: raised studs on two offset grids.

## lamps

Small glowing lights set into a field: where they are, 1 in a light.

## tech_paint

Bands across, with rows of vent slots in every other one.

A grid of small plates, some raised more than others.

Circuitry: thin raised traces over a plate.

Pipes running down.

## liquid_paint

A liquid: a slowly swirling noise, the same at every frame (the games
warp it as they draw it), bright where it glows (lava).

## sky_paint

Quake's sky: a texture twice as wide as tall, its right half the far
layer and its left the near clouds, black where the far layer shows
through.

## paint

Paint a texture of a family.

## animation_of

A texture's name without the frame prefix Quake gives animations
(`+0name`, `+aname`), and its frame: 0-9 for the first sequence, 10-19 for
the alternate one.

## texture_family

The family a texture a game names `name` is painted as: the file's own
name first, then its folder's (base_floor/diamond2c), else a fallback by
its seed.

Quake III's base sets are an industrial base: their walls and
floors are metal, whatever the name says of where they go.

## paint_named

Paint the texture a game names `name` at its size: its family chosen from
its name (and, for Quake II, its surface flags), seeded by its name.

## paint_role

A Quake III image painted for the way its shaders draw it (games/procgen/
manifest.jac shader_roles): an ordinary surface ("base"); one cut out by
its alpha ("alpha": bars, mesh, leaves); a glow added over what is behind
it, black where nothing shows ("add": flames, flares, beams, lights); a
light detail multiplied over a surface ("filter"); a decal laid over by its
alpha ("blend"); or a sheen ("env").

Quake III's wall pictures hold finer texels than Quake's (most are
drawn at two to a unit), and the recipes measure in Quake's texels:
such a picture is painted at two thirds of its size and enlarged, with
a fine grain over it (its features then come out the size of the
game's own).

## q3_set

A Quake III texture's set: the word before the underscore of its folder
(textures/base_wall/... is "base", textures/gothic_block/... "gothic").

## paint_role_with

A puff, a splash or a spark laid over by its coverage: the glow's
shape, solid where it is bright, clear where it is black.

A wall picture over a shine or a screen: solid but for worn
patches on its panels' faces, where what is under it shows (the
games' own leave about a tenth of such a picture open).

## fixture_of

The picture a light's glow belongs to: Quake III adds `name.blend`,
`name.glow`, `name_glow` or `name_glo` over `name` to make its lamps shine;
"" for anything else.

## fixture_glow

A light's glow: its fixture painted again as it is painted for itself,
kept only where it shines (the lamps a recipe marks, else its brightest
texels), on black.

## glow_paint

Something that glows, on black: a flame, a flare, a beam or a lamp's
light, as the name says.

A tongue of flame rising from the bottom.

A fireball: a hot heart, billows thinning to its edge.

A muzzle flash: a hot point and four spikes.

A glow: soft and round, brightest at its heart, its edge
broken by flicker (the games' are black at their borders).
