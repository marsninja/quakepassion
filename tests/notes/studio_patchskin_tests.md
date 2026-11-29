# studio_patchskin_tests

## test a material is laid on a plane so that three points have three places on it

A floor: sixty-four units of the world to sixty-four texels along x, and to thirty-two along y.

A slope, its places shifted: the three corners still come out where they were told.

Points in a line, or two with one place, lay nothing.

## test a patch's surface takes its material where its control points say

Every prism's top lies the material two texels to the unit, in step with its neighbours:
a point of the surface has one place whichever prism is asked.

Told nothing, or told for another grid, its tops are laid as any brush's.

## test a patch of a scene keeps its places through bending, and loses them when its grid changes

Its brushes say so themselves: nothing at its first corner, the whole material at its last.

One corner's place moved: the far corner, in the same plane, still says its own.

Bent: the places go with the control points, so the middle of the sheet
(a quarter of the way up to the raised point) keeps its place.

One more curve: nine places do not fit fifteen control points, and are let go.

Forgotten, its faces lie plainly again: a unit of the world a texel, from the world's own middle.
