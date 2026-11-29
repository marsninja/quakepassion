# bake

The bake's partition and visibility. A compiled scene is one leaf that
sees itself; baked, the plan of its level is cut into cells, each a leaf of
the level's tree with the faces that lie in it, and each cell is given the
cells it can see, so that only those are drawn from inside it. The form is
the one the engine's generated levels use: branches that split the plan,
leaves that are clusters, a row of bits a cluster.

Visibility is found by looking: from points a player could stand at in one
cell to such points, and to points on the faces, of another, with the
scene's fixed brushes in the way. Cells that touch always see each other,
and what one sees sees it back, so the answer errs toward drawing more.

## VisReport

What a bake did: how many cells, how many pairs of them cannot see each
other, how many lines of sight were tried, and whether it ran out of its
budget of them (the pairs left over are then taken to see each other).

## VisReport.leaves

A bake by planes: its leaves, the portals between them, the areas
its area portals divide it into, the faces it found buried in the
brushes, and whether the outside could be reached from within.

## BAKE_BY_PLANES

The cell size that asks for a bake by the brushes' own planes in place
of a grid (no grid is cut that fine).

## scene_occluder

The scene's brushes that stand still and are drawn: what blocks a line
of sight for good.

## cut_plan

Cut a rectangle of the plan into cells no wider than `cell`: a leaf when
it is small enough, else a branch across its longer way and the two halves.
Answers the branch's number, or a leaf's as -(leaf + 1).

The middle, on a multiple of the cell's size from the low side.

## leaf_at

The leaf of a baked level a point is in.

## in_solid

Whether a point is inside one of the brushes that block sight.

## cells_touch

Whether two cells' rectangles touch or overlap in the plan.

## CellJob

Cutting a compiled scene's level into cells and finding which see which,
a slice at a time: the plan is cut and the points to look from laid out at
once (`cell_job`), then the flood of what a player could reach and the
pairs of cells are looked through a budget of lines of sight at a time
(`step`), and the rows of bits written when all are (`finish`). A bake done
all at once is the same job stepped through at once.

## CellJob.phase

"flood", then "pairs" (from the row `row`), then "done".

## CellJob.share

How far it has got: from 0 to 1 (the flood its first tenth). The
flood's queue grows as it goes, so what is said never goes back.

## CellJob.step

Look along about `limit` more lines of sight. True when all is found.

Which sees which, a row of pairs at a time.

From where one could stand in either to where one could
stand in, or to the faces of, the other.

Out of patience: what is left is taken to be in sight.

A row of bits a cluster, after the eight bytes a level's visibility begins with.

## cell_job

The job of cutting a compiled scene's level into cells no wider than
`cell` and finding which see which, with `budget` lines of sight to try.
The plan is cut and the points laid out now; a level that fits one cell is
left as the one leaf it was, and its job is already done.

No more cells than a row of bits and a morning's patience allow.

Each face to the cell its middle is in, and a point just off it to be seen by.

Its corners too, drawn a little toward its middle and off it.

Points through each cell: its middle and toward its corners, at
heights up through the level, where that is not in a wall.

Of those, the ones a player could come to: reached from where the
scene's entities stand, point to point in plain sight, through cells
that touch. What lies under the floor, outside the walls or in a
sealed room nothing stands in is not among them. A scene with no
entity to start from, or a flood that outruns its budget, counts
every point.

## bake_cells

Divide a compiled scene's level into cells and work out which see which.
`cell` is how wide a cell may be; `budget` how many lines of sight may be
tried. A level that fits one cell is left as the one leaf it was.

## cell_sees

Whether, in a baked level, one cell sees another.

## CUT_SLACK

How far a point must lie from a plane for the plane to cut what it is in.

## Piece

Part of a brush in a region still being cut: its sides with their
outlines, and what it is to the bake: 0 fills space, 1 only cuts it (a
hint), 2 is an area portal (numbered `portal`).

## Region

A region of space still to be cut: the planes around it with their
outlines, the parts of brushes in it, and where its number goes once it has
one: into the branch above it (-1 for the whole) on one side of it.

## BakeLeaf

A leaf of the partition as the bake floods it: filled by a brush
(`solid`), inside an area portal (`portal`, its number), at the edge of the
space cut (`outer`), come to from where entities stand (`reached`), filled
as outside the level (`filled`), and the cluster and area it is given.

## Opening

Two leaves meet at a portal: `portal` is its number in the bake's list,
`to` the leaf it leads into, `side` 0 when that is the way the portal faces
and 1 when it is the other way.

## ReachLeaves

Every leaf a player could come to from where it starts: through portals,
never into a brush.

## AreaFlood

An area: the leaves that reach each other without crossing an area
portal.

## SightFlood

What one cluster sees: the leaves beside it, and beyond them each leaf
whose portal a line from the cluster's own portals reaches with no brush in
the way. Once `limit` lines are spent, whatever the flood reaches is taken
to be in sight.

## plane_kind

What a brush is to a bake by planes: 0 fills space and blocks sight, 1
only cuts it (a hint), -1 is nothing to it (clip, triggers, liquids).

## trimmed

Sides without the ones the others cut away, with the outline of each.

## reaches

Whether outlines reach behind a plane, and in front of it.

## portal_points

Points on a portal to look from or at: its middle, and its corners drawn
toward the middle by each share given.

## PlaneJob

A bake by the brushes' own planes, a slice at a time. Space is cut by the
planes of the world's brushes (and of hints and area portals) until no
plane cuts a leaf any more, so that each leaf is either inside a brush or
empty; leaves that meet are joined by portals; empty leaves no entity can
come to are filled when the level does not leak; area portals divide the
rest into areas; each face goes to the leaves it lies in, and one that lies
only in brushes is left out (the union of the brushes buries it); and each
empty leaf, a cluster, is given the clusters it can see through the
portals.

## PlaneJob.share

How far it has got: the cutting its first fifth (it does not know
how much there is to cut), the looking the rest.

## PlaneJob.step

Cut about `limit` pieces of brushes, or look along about `limit`
lines of sight, more. True when all is done.

## PlaneJob.attach

Put a number where a region's goes: a branch's, or a leaf's as
-(leaf + 1).

## PlaneJob.choose

The plane to cut a region by: one of its pieces' that cuts it,
across the axes before any other, splitting the fewest pieces and
leaving the halves even. None when no plane cuts it.

## PlaneJob.split_next

Cut the next region in two, or make it a leaf. Answers how much
work that was.

## PlaneJob.make_leaf

A region no plane cuts any more is a leaf: solid when a brush's piece
fills it (no plane of a piece cuts it, so a piece in it is all of it).

## PlaneJob.face_leaves

The leaves a face's outline lies in: cut by each plane it crosses,
and sent, where it lies on a plane, to the side it faces.

## PlaneJob.join

Once all is cut: the portals and the graph of leaves they join, the
outside filled, the clusters and areas numbered, and the faces put in
the leaves they lie in.

Portals: where two empty leaves meet, the face of one cut down by
the other's planes.

It faces out of the first leaf, into the second.

What a player could come to from where the entities stand; the
rest is outside, and filled, unless the outside is come to too.

Areas, where there are area portals to divide them.

Each face to the empty leaves it lies in; one in none is buried.

Points on each portal to be seen at, a unit into the leaf on
either side of it (a line along a portal's own plane would only
graze the brushes beside it), the way it faces first.

## PlaneJob.look_from

What one cluster sees, flooded through the portals from its own.

A unit into the cluster looked from.

What one sees sees it back.

## plane_job

The job of a bake by the brushes' own planes, with `budget` lines of
sight to try. The brushes and the space to cut are gathered now.

## bake_planes

Bake a compiled scene's level by its brushes' own planes, all at once.

## portal_number

A number as a portal file writes it: whole numbers without a point.

## portal_file_text

A bake by planes' portals as a compiler's portal file (PRT1, as Quake's
and Quake II's compilers write it for vis and editors to read): the number
of clusters, of portals, then each portal's corners and the two clusters it
joins. Empty for a level not baked by planes.

## portal_file_windings

The portals a compiler's portal file holds, each as its corners: any
PRT1 file (Quake III's has a count of faces more before its portals, and a
flag after each portal's clusters). None when the text is not one.
