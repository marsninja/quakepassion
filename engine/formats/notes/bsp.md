# bsp

Shared map records and validated binary readers for all Quake adapters.

## Texture

An image. `fullbright`: an RGBA skin whose alpha marks the palette's
fullbright texels (Q1 indices 224-255, which light never darkens) rather
than opacity.

## sniffed_extension

The kind of picture an image file's bytes are, for its decoder: PNG and
JPEG by their signatures, otherwise what its name says (".tga" for a file
with neither signature whose name says JPEG: a generated TGA standing in for
a JPEG keeps the JPEG's name).

## Face.texinfo

Q1/Q2: the texture axes the lightmap is laid out on, and whether the
surface has no lightmap by design (Q1 SURF_DRAWTILED, Q2 SURF_DRAWTURB
and SURF_DRAWSKY), as R_LightPoint reads them.

## Face.patch_width

A Q3 patch's control points, rows concatenated, for its collision
facets (CM_GeneratePatchCollide) apart from the rendered tessellation.

## Face.grid_width

A Q3 patch's drawn grid (srfGridMesh_t): its size, the error each
column and row was added for, and its LOD group's origin and
radius. The renderer leaves out the columns and rows a distant
view does not need (tr_surface.c RB_SurfaceGrid).

## Face.normals

A normal for each vertex where they differ (a patch's, from
MakeMeshNormals); empty when every vertex takes `normal`.

## AreaLink

One side of a Q2 area: the portal (dareaportal_t portalnum) through which
it reaches `area`.

## FogVolume

A Q3 fog volume (dfog_t): an axial brush, and the plane of its visible side
when it has one, with the normal pointing into the fog (tr_bsp.c R_LoadFogs).

## FlareSurface

A Q3 flare surface (MST_FLARE, tr_bsp.c ParseFlare): face `face` of the
map has no geometry, only a point on a light, the light's colour and the
way it faces.

## FlareSurface.fog

The fog volume the surface lies in (dsurface_t fogNum), or -1.

## mover_origin

A brush entity's `origin` key (none is the world origin).

## model_bounds

A brush entity's box as its game sees it, placed at the entity's
`origin`: the BSP model's stored bounds spread by a unit on each side, as Q1
Mod_LoadSubmodels, Q2 CMod_LoadSubmodels and Q3 CM_LoadSubmodels load them
for SetModel. Every brush of the model counts, whether it has faces or not
(base3's lift cage reaches far below the floor it shows).

## entity_text

The entity lump's text for a list of entities: what parse_entities reads
back. Quotes cannot be written inside a value and are dropped.

## parse_entities

ED_NewString (Q1/Q2) and G_NewString (Q3) turn a message's
"\n" into a line break at spawn.

## decode_pvs

Decode one BSP leaf's potentially-visible set; bit 0 denotes leaf 1.

## brush_climbable

Q2 CONTENTS_LADDER: a brush the player climbs by pressing into it
(pmove.c PM_CheckSpecialMovement). Q1 has no ladders, and Q3's SURF_LADDER is
never read by bg_pmove.c.

## brush_current_bits

A brush's Q2 CONTENTS_CURRENT_0/90/180/270/UP/DOWN bits (MASK_CURRENT);
none in Q1 (the QUAKE2-only currents never shipped) or Q3, whose bits there
mean other things.

## current_flow

The direction Q2 current bits push along, one unit per bit
(PM_AddCurrents), or None when there are none.
