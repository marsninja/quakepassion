# liquids

Exact point-content queries for Q2/Q3 liquid brushes.

## LiquidVolume

The liquid brushes of one kind (and, in Q2, one current) in one model.

## SampleLiquid

Point contents over the liquid volumes: the thickest liquid at the point
and the current bits of every volume holding it (Q2 CM_PointContents ORs
the contents of each brush the point lies in).

## SampleLiquid.sample

A func_water volume carries its mover's current offset.

## TraceLiquid

A box of `mins`..`maxs` swept from `start` to `finish` through the liquid
volumes, as CM_BoxTrace does with a CONTENTS_WATER|CONTENTS_SLIME|
CONTENTS_LAVA mask: `result` is the nearest entry into any liquid (starting
solid when the box starts in one).

## TraceLiquid.sweep

The volumes are brushes for a point; the box moves their planes.

## LiquidSample

What one point lies in: its liquid kind and Q2 current bits.

## Immersion

How deep a body stands in liquid (Q1 SV_CheckWater, Q2
PM_CatagorizePosition, Q3 PM_SetWaterLevel waterlevel), the worst liquid
it touches, and the current pushing at its feet (Q2 pm->watertype's
CONTENTS_CURRENT_* as a direction, zero without one).

## LiquidProbe

Point contents for systems that hold no Level (monster steps): the
liquid kind at a point, 0 for none. Level.liquid_probe gives a level's: its
liquid brushes (BrushLiquids), or a Q1 map's leaves (level.jac LeafLiquids).

## BrushLiquids

The liquid brushes of a Q2 or Q3 level (CM_PointContents).

## liquid_kind

Canonical contents: 0 dry, 1 water, 2 slime, 3 lava. Q1 SV_PointContents
counts the CONTENTS_CURRENT_* leaves (-9 to -14) as water.

## add_liquid_volumes

Link one volume per liquid kind and current among `model`'s brushes.

Brushes as they are, for points (and boxes by TraceLiquid).

## load_liquids

Q2 func_water: a door-like mover whose brushes are liquid.
