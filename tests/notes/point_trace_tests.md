# point_trace_tests

Weapon-sized queries preserve geometry independently of player hull expansion.

## test point traces cross patch facets from behind without facet box false positives

CM_TracePointThroughPatchCollide: the front side stops the point
SURFACE_CLIP_EPSILON short; the back side does not stop it at all.

Within the box-expanded bounds but past the facet's edge.
