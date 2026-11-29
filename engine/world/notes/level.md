# level

BSP spatial graph and Quake 1 asset loading.

## TraceLightPoint

RecursiveLightPoint (WinQuake r_light.c, Q2 ref_gl gl_light.c) through
the BSP graph: follow the segment `start` to `end` down the tree. Where it
crosses a node's plane, the near side is searched first (a nested trace up
to the crossing), then the node's own faces at the crossing, then the far
side on from it. The first face whose lightmap extents hold the crossing
(skipping surfaces drawn without one) is `spot`, with its sample under the
point; leaves hold no faces to strike.

## TraceLightPoint.split

C truncates the texture coordinates to integers.

## BspLightPoint

R_LightPoint for a Q1 or Q2 level: the trace runs 2048 units straight
down from the point through the world model's BSP graph from `head`.

## BoxSurfaces

R_BoxSurfaces_r through the BSP graph: every leaf a box between `mins`
and `maxs` reaches, down each side of the planes it straddles; `faces` are
the faces those leaves list.

## BoxSurfaces.split

BoxOnPlaneSide: the box's nearest and farthest corners.

## BoxLeaves

CM_BoxLeafnums through the BSP graph: the leaves a box between `mins`
and `maxs` reaches, down each side of the planes it straddles.

## BoxLeaves.split

BoxOnPlaneSide: the box's nearest and farthest corners.

## BspAreaProbe

A level's answer to which areas a box touches (SV_LinkEntity's areanum
and areanum2), from the world model's BSP graph: the areas of the leaves it
reaches, each once, in the order met.

## BspMarkSurfaces

Q3 R_MarkFragments over a level's world faces: the polygon's edge planes
along the projection, and planes 32 units beyond and 20 before it, cut each
face that faces the projection (planar faces within 60 degrees of it,
patch triangles steeper than 0.1 or 0.05), leaving out SURF_NOIMPACT,
SURF_NOMARKS and fog surfaces and triangle soups.

## BspMarkSurfaces.fragments

SURF_NOIMPACT (0x10), SURF_NOMARKS (0x20), CONTENTS_FOG (64).

## mark_plane_crosses

Whether a plane passes through the box (BoxOnPlaneSide answers 3).

## chop_behind_plane

R_ChopPolyBehindPlane: the part of `points` in front of the plane, points
within `epsilon` of it counting as on it; nothing when all are behind.

## Q1_SERVER_START

Quake's server clock when a level's first player frame runs: sv.time
starts at 1 and SV_SpawnServer runs two 0.1 s settling frames. The status
bar's scoreboard and the intermission plaque read that clock (cl.time,
cl.completed_time).

## Level.clock

Seconds the level has run (Q1 sv.time less its start, Q2 level.time),
kept in its saves.

## Level.triggers

The trigger collision maps its exits' and traversals' volumes are
cut from: hull graphs that its teardown destroys with it.

## Level.source_entities

The map's entities before the skill and mode filter: what an
editor shows, where bsp.entities is what spawned.

## Level.area_map

The map's areas and the portal flood the kept sets were culled by.

## Level.sky_textures

A made level's sky materials, which draw as sky whatever they are
(games/passion/sky.jac), and which of them holds Quake's two layers
when its sky is Quake's.

## Level.flare_image

The flareShader's image, when the map has flare surfaces.

## Level.sample_liquid

The liquid at a point and its Q2 current bits (CM_PointContents).

## Level.liquid_probe

What a point lies in, for the systems that hold no Level: monster
steps ask it of their destinations (Q1 SV_PointContents, Q2
gi.pointcontents).

## Level.immersion

Sample the feet, the waist and the eye (the player's own view height
unless another body's is given). Q2 PM_CatagorizePosition and Q3
PM_SetWaterLevel take the waist at half the view height; Q1
SV_CheckWater at the middle of the box, 4 units up the player's -24..32.
The current is the feet's (pm->watertype).

## Level.hearable

Q2 PHS: the clusters that can hear a sound made at `eye`, from the
potentially hearable set compiled into the map (PlayerNoise / gi.inPHS).
Other games return no clusters.

## Level.cluster_reaches

CM_ClusterPVS and CM_ClusterPHS, one bit of a row: whether cluster
`other` is in the set compiled for `cluster`: what it can see, or with
`hearable` what can hear it (Q2's PHS; Q3 has none). A map without
visibility data connects every cluster; no cluster (-1, in solid)
reaches nothing.

dvis_t bitofs[cluster][DVIS_PVS or DVIS_PHS], then
CM_DecompressVis' rows: a zero byte is followed by a count of zeros.

## Level.view_clusters

The clusters a frame's visibility is built from. Q2 SV_FatPVS takes
every leaf within `spread` units of the eye; with no spread it is the
eye's own leaf (Q3 SV_AddEntitiesVisibleFromPoint).

## Level.visible

Q2 R_RecursiveWorldNode's areabits and Q3 R_MarkLeaves' areamask:
leaves in areas that closed portals seal off from the eye's are
not drawn. The flood changes only when a portal does.

Map topology/PVS are immutable for a loaded Level. Movers update face
transforms, not membership; their faces are always included below.

A few recent sets are kept, so a portal view and the main view
alternating each frame keep their lists (and the renderer the index
lists it built for them).

## LeafLiquids

A Q1 level's liquids: the contents of the BSP leaf a point lies in
(SV_PointContents).

## asset

A file of a Quake or Quake II search path: from its paks, else lying loose
in its folders (`directory`), as COM_FindFile and FS_FOpenFile search a game
directory's paks before its files.

## load_level

Load a map and build its level graph. `subdivisions` is r_subdivisions for
a Q3 map's patches. `entities`, when given, replaces the map's own entity
lump (an edited copy of it: brush entities keep naming the map's models).

Models are lit from the light grid (worldspawn "gridsize").

The sky: its far box and cloud layers, from the first sky surface.

Shaders with animated, moving or layered stages draw stage by stage.

Fog volumes take their colour and thickness from their shader; fog
shaders' own surfaces draw nothing but the fog pass.

tr_shader.c CreateExternalShaders: every flare draws with flareShader.

Palette used only for the diagnostic checkerboard on missing images.

SP_worldspawn CS_SKYROTATE and CS_SKYAXIS: the sky box
turns `skyrotate` degrees a second about `skyaxis`.

## prepare_level

QuakeC world.qc worldspawn: Ziggurat Vertigo is played at sv_gravity
100, every other map at 800.

Trigger volumes have BSP models but are not visible geometry.

The particles and puffs the level's effects spawn, in this game's kinds.

Q3 marks are cut to the world's faces (R_MarkFragments).

A level the studio baked lights its models from a grid as Quake
III's do (the world's "gridsize").

Models take the light of the lightmaps below them (R_LightPoint),
under the same animated styles as the world.

Resolve every activation chain once all activatable entities exist.

## spawn_player

Q1 SelectSpawnPoint: with any rune held, the start map uses its second start.
