# live

The live tier: a document's brushes as a level, at once.

Every brush becomes its faces and its collision planes, exactly as drawn: no
hidden faces are removed, the whole world is one leaf that sees itself, and
light is a flat shade by the way a face looks. It is what the level view
shows while a scene is edited and what Play runs before a bake. The level is
a "passion" one, so it plays by the rules generated expeditions do and may
hold any game's entities.

## Materials

Where a material's image comes from.

## Materials.archives

The games' archives these materials read, when they read any.

## SwatchMaterials

Materials as flat swatches: a colour from the name, with a line every 64
units and a fainter one every 16, so a blockout reads its own scale and no
game's archives are needed.

## swatch_texture

A swatch for a material name.

Muted, so entities and selection read over it.

## material_hidden

Materials that make a brush's face collide without being drawn, or do
neither (a trigger's volume).

## LIQUID_BITS

Quake II's contents: lava 8, slime 16, water 32.

## brush_contents

What a brush is made of: what its sides say (a map's contents field),
else a liquid by its material's name (Quake's `*` textures, and those named
for water, slime or lava: lava 8, slime 16, water 32), else solid (1).

## switch_styles

The light style each switched light takes, by its name: as Quake's
light tool gives them, from 32 up (to 62) in the order the names first
come, for lights with a `targetname` and no style of their own.

## LiveLevel

What a scene compiled to, with which faces came from which brush (for the
level view to light up a selection).

## LiveLevel.faces_of

Brush serial to the faces it made.

## LiveLevel.shapes

A bake by planes: each leaf's outline, the portals between leaves,
and the two leaves each portal joins.

## LiveLevel.light_notes

What the light bake did beyond the lightmaps: its patches, lines
of sight, grid points, faces with styles and faces that glow.

## LiveCompiler

Compiles a scene: keeps the level being built and the textures in use.

## LiveCompiler.cutter

When set, the world's brush sides are cut against the brushes
around them and only what shows is drawn (brush serial to its
index in the cutter).

## LiveCompiler.add

Add a brush to a model: its planes for collision, and a face for each
side that has an outline and a material that draws. `volume` brushes
(triggers) collide with nothing and draw nothing.

## LiveCompiler.add_steps

`add` a step at a time: it pauses while a side many brushes cover is
cut.

Full light from above, less on the sides (east and west a
little more than north and south), least from below.

The renderer's faces wind the other way from a map's.

A liquid's surface ripples and is seen from below too.

## LiveCompiler.end_model

A model with no brushes has no bounds of its own.

## compile_scene

Compile a scene to a level's data. The world's brushes are model 0; each
other entity that owns brushes gets a model of its own and a `model` field
naming it.

## Compiling

A scene's compile as it goes: the compiler, its level so far in its
`result`, and how many brushes it has taken of how many.

## compile_steps

`compile_scene` a slice at a time: it pauses every few brushes cut or
compiled, and leaves the compiler (and its level) in `into`.

The world's brushes that cover what lies in them: every brush of
the world and its groups but those one sees through.

What one sees through (clip, triggers, liquids) covers nothing.

A group is a way of holding the world's brushes, not a thing
in the level.

Triggers, and an area portal's brushes (a bake reads them from
the scene), are not there to be bumped into or seen.

A brush entity without its brushes has nothing to show.

A light something switches has a style of its own to switch.

Lighting takes faces from models[1] onward as moving: keep one.

One cluster that sees itself: an eight byte header, then a row of bits
for each cluster, as the level reads a generated level's visibility.

## LiveChanges

What changed between two compiles of a scene where only brushes of the
world moved or changed shape: the faces whose corners, texture coordinates
or colours differ, and the brushes whose planes do.

## liquid_material

Whether a material is a liquid's, which the level reads its water from.

## level_changes

The faces and brushes of the world that changed from one compile of a
scene (`old`) to the next (`new`), for a level that can be brought in line
in place. None when anything else changed: the entities, the materials,
the count of faces, brushes, planes or models, a face's count of corners
or its material, a brush of another model, or a liquid.

## take_changes

Bring a compiled level in line with the next compile of its scene, where
`level_changes` found only these: the changed faces and planes taken from
it, and the bounds of the world and its leaf.
