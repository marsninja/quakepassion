# brush_collision

Q2/Q3 brush records adapted to shared expanded collision hulls.

## add_model

Q3 MASK_PLAYERSOLID: solid and player clip. Q2 MASK_PLAYERSOLID and
MASK_MONSTERSOLID together: solid, window, player clip and monster
clip. A brush that is clip and nothing solid stops only the views
whose mask names it, and none that trace with MASK_SOLID.

Q3 has no monster mask: its player clip stops every body.

Q2/Q3 SURF_SKY (4) and Q3 SURF_NOIMPACT (16) take no impacts, Q3
SURF_NOMARKS (32) no marks. (Q2's 16 and 32 are translucency.)

## add_patch_facets

A Q3 model's patches as collision facets (CMod_LoadPatches), built from
each patch's control grid rather than its rendered tessellation, for the
surfaces whose shader contents collide (`mask`). Point traces (shots) stop
only on CONTENTS_SOLID ones, as MASK_SHOT does, and the shader's surface
flags take impacts and marks off every side of the facets.

Only a patch has a shader to ask (and only its contents matter).

SURF_SKY (4) and SURF_NOIMPACT (16) take no impacts, SURF_NOMARKS (32) no marks.

## refresh_world_hulls

Bring the hulls of some of the world's brushes (model 0's) in line with
their planes again, each in its place, for an editor that moved them: what
each stops, and how, is as it was. False, with nothing changed, when one is
not among the hulls the world was built with.

The hull add_model gave each of the world's brushes: they come first.

The world stands where it was built: its hulls have no offset.
