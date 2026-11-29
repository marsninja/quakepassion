# validate_movement

Native asset-backed movement checks; select Q1/Q2/Q3 with QP_GAME.

## near_patch_outline

Whether `point` lies within `reach` of a patch's rendered outline (the
tessellation's outer rows and columns, `steps` segments per quadratic piece).

## patch_shot_lands

Whether a shot along -`normal` from 20 units in front of `point` stops on
a patch facet no further than SUBDIVIDE_DISTANCE from it.

## check_patches

Q3 curved surfaces (cm_patch.c facets). Rendered triangles spread over each
solid patch are shot at from 20 units in front: the shot must stop on a facet
(or other geometry) within SUBDIVIDE_DISTANCE of the rendered curve, or, where
it slips past the facets' chords of a curved outline or crease, lie by the
outline or land 12 units across. Shot from
behind, facets let it through (another patch there is counted). A player
dropped on up to 24 walkable spots walks off each four ways and must never
start solid (sink into a facet) or stall with open space ahead (stick on a
seam).

A few rendered triangles per patch, spread over it.

Other geometry in front may stop it first. Facets are chords of
the curve, so a shot can slip past them where the curve bows
over an outline or crease: then it must be by the outline, or a
shot a little way across must land.
