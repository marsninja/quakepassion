# tones

How the games' own surfaces are toned, family by family: for each game
and each family of wall picture, the median colour,
lightness spread and saturation of the game's own pictures of that family.
The generator's pictures are graded to these (games/procgen/image.jac
graded) so a family reads as the game's does: Quake II's metal as dark and
muted as Quake II's, not as bright as a recipe left it.

Each entry is a median over a whole family, never one picture's; the values were measured from the games' archives with the
comparison tools and are kept here as numbers: red, green, blue (0-1), luma
standard deviation, mean saturation.

## FAMILY_TONES

(red, green, blue, spread, saturation) for each family of each game.

## family_tone

The tone a family of `game` is graded to; [] when the game's own
pictures of that family were too few to say.

## GLOW_TONES

Quake III's added pictures, as medians of the game's own: (mean luma,
mean saturation) of those on walls (lamps' glows, screens; 186) and of its
effects (sprites, weapon hits, flares; 156).

## SKIN_TONES

The games' creature and weapon skins, as the median of the painted parts
of each (the black room round a skin's pieces left out): (red, green,
blue, spread, saturation). From q1 creature/weapon 16/20, q2 creature/weapon 49/25, q3 creature/weapon 289/44 skins.
