# collision

Adapt BSP29's clip hulls to the shared collision graph: the standing
player's hull, and hull 2 for monsters wider than 32 units.

## build_collision

Start solid brush entities at their authored position; shared movers update
their offsets. Triggers and illusionary brushes are not solid.

Hull 2 for the same models, for monsters wider than 32 units.

World hull includes the solid exterior; synthetic unbounded hulls
must also keep their full narrow-phase semantics.

Q1's runtime expands on-disk submodel bounds by one unit
(Mod_LoadSubmodels). Without it the broad phase can discard a
contact inside the actual clip hull, letting riders sink into lifts.
