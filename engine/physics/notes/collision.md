# collision

Swept queries over a pre-expanded collision BSP, independent of game formats.

## HullCell

A collision BSP node, or a leaf: a convex brush's planes, or one Q3 patch
facet's (`facet`, its planes facing out of it; `flipped` marks the borders
the patch stores the other way round, which only matters for which side a
point on them counts as).

## HullCell.climbable

What a body touching this brush feels, as its format adapter reads the
brush contents: a ladder to climb (Q2 CONTENTS_LADDER) and a conveyor
push (Q2 CONTENTS_CURRENT_* on a solid brush).

## Trace

A trace result. `surface_clip` marks a fraction that already stops
SURFACE_CLIP_EPSILON short of the surface (Q3 patch facets), which the
map-wide pull-back must not shorten again.

## Trace.climbable

The struck brush's climbable and conveyor (a Q2 trace_t's contents).

## Trace.all_solid

An escaping trace (Q1 SV_Move) that never got out of the solid it
started in.

## BodyBox

How a moving body's box differs from the box the hulls were expanded by
(`lo` = hull mins - body mins, `hi` = hull maxs - body maxs). Q2/Q3 brush
hulls move each plane by it, as CM_BoxTrace offsets a brush's planes by the
box corner facing them; Q1's second clip hull is already exact (`planes`
false) and only needs the wider broad phase.

## BodyBox.reach_low

How far below and above the stored hull bounds this body's reach.

## hull_plane_distance

Where leaf `cell`'s plane `i` stands for this query: as stored for a
point, else expanded by the hull box, lowered for a shorter body (`top_drop`)
and moved for a different body box, as CM_TraceThroughBrush and
CM_TraceThroughPatchCollide offset each plane by the box corner facing it.

## facet_crossing

A plane's crossing along a point trace, as CM_TracePointThroughPatchCollide
records it: none (99999) when parallel or behind the start.

## facet_sweep

One Q3 patch facet (its surface plane, borders and bevels, the flipped
surface plane last). Facets are one-sided and have no volume to start in:
- a point trace (CM_TracePointThroughPatchCollide) hits only from in front
  of the surface, where it crosses it within all the borders;
- a box that does not move is inside when behind every expanded plane
  (CM_PositionTestInPatchCollide);
- a moving box (CM_TraceThroughPatchCollide, each plane checked as
  CM_CheckFacetPlane does) hits where it enters all the expanded planes,
  unless it enters through the back plane, and never starts solid.
Hits stop SURFACE_CLIP_EPSILON (0.125) short.

Outside the border it must be crossed first; inside, after.

Completely in front of this plane: no intersection with the facet.

Not crossing it: the plane is not relevant.

Entering; ties favour earlier planes and so the surface.

Never clip against the back side.

## box_plane_distance

A plane pushed out by a box of `mins`..`maxs`: the distance its corner
facing the plane must stay behind (CM_TraceThroughBrush's offsets[signbits]).

## leaf_sweep

One convex brush (its planes) or one patch facet: the narrow-phase test
at a hull leaf, as a plain call rather than a walker.

A point ray lying on a brush side can still enter through
another plane (notably the seam between adjoining floors).

## SweepSpan

A part of a sweep still to test: the hull cell reached and the stretch of
the segment [low, high] inside it, entered through `normal`.

## Sweep

One swept query through a hull's BSP. A single walker descends the tree,
visiting the cells the segment passes through front-to-back (a depth-first
stack of spans), and keeps the earliest hit, as SV_RecursiveHullCheck does.
An `escape` sweep treats a start in solid as that function does: the trace
runs on out of it and stops where it next enters solid, unless it meets
solid again before reaching open space, when it gives up all solid.

## Sweep.follow

Queue the cells behind `edges` for [low, high]; the stack pops them in
order, after anything queued since (so nearer parts finish first).

## Sweep.intersect

Solid meets solid before any open space: "never got out
of the solid area".

Pushed far part first, so the near part is tested first.

A part starting at or beyond the earliest hit cannot improve on it.

## segment_meets_box

Whether the segment from `start` to `finish` passes through `box` (slab
test), so a long diagonal trace does not collect every hull in its bounding
box.

## slab

Narrow the segment's [enter, leave] interval to one axis slab.

## FindHulls.select

`low`/`high` widen the stored bounds for a larger body.

## CollisionRevision

Shared by actor hull views; consumers can observe changes without scanning
every static brush each simulation tick.

## hull_sweep

Sweep a world-space segment against one hull placed at `offset` and optionally
turned about it. As in Q2's CM_TransformedBoxTrace, the query moves into the
model's frame and the box keeps its size; the hit normal is turned back.

A brush or facet leaf is one plain test; only BSP hulls are walked.

Escaping a brush it starts in (CM_ClipBoxToBrush): no hit, and all
solid if it ends in it too.

## CollisionMap.hull_mins

The box `hulls` are expanded by (the standing player's), Q1's hull 2
for the same models, and a view's own body box when it differs.

## CollisionMap.brush_box

The box the brush hulls were really expanded by (add_brush), where it
is not the declared one.

## CollisionMap.clips

Clip brushes stop only whom they name. `clips` are the hulls of brushes
that are clip and nothing solid (Q2 CONTENTS_PLAYERCLIP and
CONTENTS_MONSTERCLIP, Q3 CONTENTS_PLAYERCLIP). Of those, on Q2 maps,
`player_clips` stop players and not monsters and `monster_clips`
monsters and not players. A view names the mask it traces with:
"player" (MASK_PLAYERSOLID), "monster" (MASK_MONSTERSOLID) or "solid"
(MASK_SOLID, which no clip brush stops: items, gibs, the chase camera).

## CollisionMap.no_impact

Brush sides a shot leaves nothing on, by hull: the sky and Q3
SURF_NOIMPACT take no impact at all, Q3 SURF_NOMARKS no marks.

## CollisionMap.for_body

Share live geometry and mover offsets, but keep actor stance independent.
With `mins`/`maxs` the view traces that box instead of the player's,
and with `mask` it is stopped by the clip brushes of that mask.

## CollisionMap.passed

The hulls this view's mask goes through: every clip brush for
"solid", and for a player or a monster those that name only the other.

## CollisionMap.passes

Whether this view's body goes through hull `index`. Every test of a
single hull (a mover pushing, a button touched) asks this, as `trace`
does.

## CollisionMap.fit_body

Trace a body box of `mins`..`maxs` about the origin. Brush hulls shift
their planes for it; Q1 maps pick a clip hull by the box's width
(SV_HullForEntity: wider than 32 units takes hull 2).

## CollisionMap.hull_box

The box, about a body's origin, that this map's hulls stand for:
the one its brushes were expanded by, else the declared one (Q1 clip
hulls). A view fitted to another body traces that body's box instead.

## CollisionMap.body_key

A cache key for what this view's traces can reach: the body box.

## CollisionMap.surface_class

What the surface a point trace ended on takes from a shot: 2 nothing
(sky, SURF_NOIMPACT: g_weapon.c and fire_lead skip their impact
events), 1 no mark (SURF_NOMARKS), 0 both.

## CollisionMap.set_turn

Rotating brush models turn about their offset (the entity origin).

## CollisionMap.allow_rotation

A rotating hull can reach any orientation: bound it by its radius.

## CollisionMap.reaches

Whether `point` lies within `margin` of hull `index`'s broad-phase
bounds, which cover a mover's whole travel. True when there are none.

## CollisionMap.add_patch

Add each facet of a Q3 patch (CM_GeneratePatchCollide) as its own hull
cell, so the spatial tree culls facets singly. Its planes face out of it,
expanded for the hull box as a brush's are; its bounds are the facet
winding's grown by the box and the patch bounds' one-unit epsilon.

## CollisionMap.trace

Sweep the view's box (or a point) from `start` to `finish`. A trace
starting in solid stops there, unless it may `escape`: then, as Q1
SV_Move does, it runs on out of the solid and ends where it next enters
one, `all_solid` if it never got out.

Nothing in this map is near the segment: skip the tree walk.

Tree leaves hold small batches; reject each nonintersecting hull
before creating its narrow-phase walker. Bounds include mover travel.
