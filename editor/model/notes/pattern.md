# pattern

The patterns a skin is painted in: which texels of the picture a pattern
covers, so that a brush lays its colour on those and leaves the rest.

## SKIN_PATTERNS

The patterns there are.

## pattern_covers

Whether a pattern covers a texel. `grain` is how many texels wide one of
its squares, stripes or dots is: checks are squares of the colour and of
none by turns, stripes run across and bars run down, and dots are discs,
one to each square of twice the grain. Solid, and any pattern that is not
one of them, covers every texel.
