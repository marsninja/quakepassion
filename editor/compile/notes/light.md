# light

Light for a scene, from its own lights.

Every entity whose class begins with `light` is a lamp. The world's faces
get a lightmap each, a sample every `luxel` units, lit through the engine's
own shading with shadows cast by the scene's brushes; the faces of doors and
other moving brushes keep their flat shade. A scene with no lights is left
as the live compiler made it, so a blockout reads before any light is
placed.

## BrushOccluder

Shadows cast by brushes: a sample sees a lamp when no brush stands
between them. Brushes are kept in buckets of a grid `cell` units across,
and a line of sight walks only the cells it passes through.

## BrushOccluder.holds

Whether a point is inside any brush.

## lamp_color

A colour field as three parts of one: "1 0.5 0" or "255 128 0".

## lamp_level

How far a lamp reaches at full strength: its `light` (300 when it does
not say), or nothing for an entity that is no lamp, is nowhere, or is put out.

## scene_lamps

The scene's lamps: every `light*` entity that is somewhere. Its `light`
is how far it reaches at full strength (300 when it does not say).

## scene_linear

Whether a scene's lamps fall off as Quake's did (the world's `_falloff`
`linear`): a lamp of `light` L reaches L units and gives a sample (L - d) / 2 of
255, which the renderer doubles, where the default reaches twice as far and
falls off by the square.

## lamp_cone

The cone a lamp shines in, or None for one that shines every way: toward
the entity its `target` names, when one of that name is somewhere, else the
way its `mangle` points.

## scene_cones

A cone for each of the scene's lamps, in the lamps' order: None for a
lamp that shines every way.

## lamps_at

The lamps that light a point: those that shine every way, those whose
cone it is inside, and for a point on a cone's rim that lamp at half its
strength (`dims` has each lamp so).

## scene_floor

The least light anything in a scene gets, as a part of one: the world's
`_minlight` (or `ambient`) out of 255 when it names one, else enough to
read the level by where no lamp reaches.

## lamp_style

The light style of a lamp: its own `style` (Quake's animated ones, 1 to
11, or one given by hand), the one a switched light was given when the
scene was compiled (`switches`, by name), or 0.

## Patch

A piece of a face of the world for light bounced between faces: a point
on the face (a unit off it), its normal and area, which cell of the face's
grid of patches it is, the direct light it has and gives back, and the
light it gathers from the others.

## texture_albedo

The average colour of a texture (what of the light reaching it a face
gives back), or a middle grey where its picture is not to hand.

## LightJob

Lighting a level a slice at a time. Everything the bake needs is worked
out once (`light_job`); then each face of the world is lit directly, a few
at a time, once for its steady lamps and once for each light style that
reaches it (lamps that flicker or are switched); then light is bounced once
between patches of the faces, and given off by faces whose material says
they glow; then a grid of samples through the level is lit for models to
take their light from. `finish` writes the lightmaps (a layer for each
style a face has) and lights the corners of what moves. A bake done all at
once is the same job stepped through at once.

## LightJob.phase

"direct", "bounce", "grid", then "ready" for `finish`.

## LightJob.dims_of

Each face's samples across and down, its steady light (three
numbers a sample) and the light of each style that reaches it.

## LightJob.bouncing

The bounce: on unless the world's `_bounce` is 0; the patches,
each face's grid of them, the light faces give off, how many
patches have gathered and how many lines of sight it took.

## LightJob.grid_size

The grid for models: its spacing, its points, the eight bytes of
each (Quake III's light grid) and how many are lit.

## LightJob.lamp_cell

Lamps by the cells of a grid their reach touches, and patches by
the cells they lie in, so a point asks only those near it.

## LightJob.bucket_lamps

Put each lamp in the buckets of the cells its reach touches.

## LightJob.lamps_near

The lamps (by index) whose reach may touch a point.

## LightJob.lit_by

The lamps of one style that light a point.

## LightJob.face_lamps

The lamps (by index) that can reach a face at all: near enough for
their reach and in front of it.

## LightJob.lit_among

The lamps of one style among `candidates` (indices) that light a point.

## LightJob.share

How far it has got: from 0 to 1.

## LightJob.step

Light up to `limit` more faces of the world (or bounce to `limit`
times sixteen patches, or light `limit` times thirty-two points of the
grid). True when all is lit and `finish` may write it.

## LightJob.work_steps

The work of `step` a step at a time, `faces` faces at a time (a
bounce's patches by sixteen, the grid's points by thirty-two), with
the laying out of patches between paused too: until all is lit and
`finish` may write it.

## LightJob.style_near

Whether any of a style's lamps comes near enough a face to light it.

## LightJob.sample_point

A sample point of a face, a little off it: column `x` of `across`
and row `y` of `down`.

Samples on the rim sit a little inside it, off the neighbouring wall.

## LightJob.light_face

Light one face directly: its steady lamps, then each style's.

Only the lamps' own light: how dark it may get is the
world's `_minlight` (`least`), not the shading's ambient.

Only the styles that light it at all, the brightest three.

## LightJob.lay_patches

Cut each face of the world into patches about `patch_size` across,
each taking the steady light its samples have (less the even ambient)
times what its material gives back, and the light it gives off.

## LightJob.lay_patch_steps

`lay_patches` a step at a time.

The steady light of the samples in each patch, summed.

## LightJob.gather

What one patch gathers of the light every other gives back or off,
each as much as the two see of each other across the distance between
them, where nothing stands between them.

Only patches that give light back or off are worth asking.

The form factor of a small patch, kept finite close up.

## LightJob.lay_grid

The points of the grid for models, over the world's bounds as Quake
III lays them out (the world's `gridsize`, 64 64 128 unless it says).

## LightJob.light_point

Light one point of the grid: nothing inside a brush (a model there
takes its light from the points around it), else what the steady lamps
give a model there, kept at a quarter of its strength as Quake III's
grid is, and the way the light comes from.

## LightJob.bounced

The light a face's sample gathered by bouncing: the patches around it
blended by how near each is.

## LightJob.finish

Write what was lit into the level: each face's lightmap (its steady
light with what it gathered, what it gives off and the least light,
then a layer for each style that reaches it), the grid, and the
corners of what moves. Answers how many samples were lit.

## LightJob.finish_steps

`finish` a step at a time: it pauses every few faces it writes.

What moves has no lightmap: each of its corners takes the light where
it stands when the level is built.

## face_glow

The light each face of the world gives off: a side whose value says it
glows (Quake II's surface light, about 100 a unit of the bake's light),
in the colour of its material at its brightest.

## light_job

The job of lighting the level a scene compiled to, or none when the
scene has no lamps and nothing glows, or it would take more than `budget`
samples (the level is then left flat, with a warning).

## Lighting

A light job as it is set up: the job once it is ready (none when there
is nothing to light, or too much).

## light_job_steps

`light_job` a step at a time: it pauses every so many brushes taken as
shadows and faces measured, and leaves the job in `held`.

Lamps that shine one way light only what is in their cones.

What moves, and what is only a volume, casts no fixed shadow.

Caulked sides still stand in the way; only what one sees
through casts no shadow.

The size of every face's lightmap first, to hold to the budget.

Bounced light in patches no smaller than four samples, and not so
many that each would look at too many others.

## bake_light

Light the level a scene compiled to. Answers how many samples were lit:
none when the scene has no lamps and nothing glows, or when it would take
more than `budget` of them (the level is then left flat).
