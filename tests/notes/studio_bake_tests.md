# studio_bake_tests

A hall 512 long and 256 deep with a floor, a roof and walls all round,
and across its middle a wall with (or without) a doorway.

## hall

The wall across the middle, in two pieces with a gap between them.

## test a level is cut into cells, each a leaf with the faces that lie in it

Every face is in one cell and no other.

A point is in the cell whose rectangle holds it.

## test a wall hides what is beyond it, and a doorway lets it be seen

A cell sees itself and the one beside it.

## test a bake kept from one build is given whole to a level compiled of the same again

A game played in the first writes on it; what was kept is its own.

A level with another count of faces is left as it was compiled (the
mark is what says two are the same; this only stops a misfit).

## cluster_at

The cluster a point is in, in a baked level (-1 in what is solid).

## bend

A corridor that turns back on itself: an arm running west at the south,
a column up the east side, and an arm running back west at the north, with
a block between the arms and walls, floor and roof all round. A hint across
both arms where they meet the column cuts each from its corner (without it
an arm and its corner are one leaf, and see the other's up the column).

## test a bake by planes cuts space at the brushes' own faces, fills the outside and buries hidden faces

Solid (a brush, or the outside filled) or a cluster, never both.

In the room, in a wall, and outside the level.

The faces looking out of the level, and those against another brush,
are buried; those looking into the hall are kept.

Written as a portal file and read back, every portal between clusters.

Quake III's form, with a count of faces and a flag after the clusters.

Two rooms joined only by a doorway see each other through it.

## test a corridor that turns back on itself hides each arm from the other

The column up the east side is one leaf: nothing cuts it.

With nothing standing in it, the bend is outside and filled.

## test an area portal in a doorway divides the level into two areas it joins

The engine charts the areas and the portal between them, shut until used.

Its brush is not drawn and stops nothing.

Kept and given to the level compiled again, it is the same.
