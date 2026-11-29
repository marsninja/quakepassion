# files

Models between the editing graph and the forms they are kept in: the
engine's own picture of a model (what its readers give for MDL, MD2 and MD3
files, and what its viewer draws), and Quake III's MD3 written out.

The games' files wind a triangle clockwise as seen from outside; the
editor's meshes go the other way round, as its tools and a mesh's volume
expect. So a triangle's last two corners change places on the way in and
again on the way out.

## turned_about

A file's corners as the editor has them, or the editor's as a file has
them: each triangle's last two changed about.

## doc_from_model

A model the engine read, as a graph to edit. The engine gives each corner
of each triangle its own place on the skin; here a point has one, so a point
that the skin is cut at becomes a point on either side of the cut.

Each new point's number in the file, to take its place at every frame.

A file whose every point has one place on the skin keeps its
points as it numbers them.

## point_normals

The way each point of a mesh faces: the triangles round it, averaged.

## model_of

The graph as the engine pictures a model: for its viewer, and to write.

## name_bytes

A name in a file: so many bytes, the rest nothing.

## md3_limits

What an MD3 can hold of a model: a line for each thing it cannot.

## write_md3

The model as an MD3 file's bytes (empty when it is more than one holds:
md3_limits says why).

The way it faces as two bytes: down from the pole, and round it.

## md2_limits

What an MD2 can hold of a model: a line for each thing it cannot. An MD2
is one mesh, so a model's parts are written as one; it has no tags.

## nearest_normal

Which of the 162 ways Quake lets a point face is nearest a way.

## write_md2

The model as an MD2 file's bytes, its skin `wide` by `tall` texels (empty
when it is more than one holds: md2_limits says why). Each frame's points
are kept as a byte an axis within the frame's own box, as the format has
them, so they come back to within a 255th of the box's size.

The parts as one mesh: each part's points after those before it.

The same triangles as a list of commands for a renderer that wants
them so: three corners a time, each with its place on the skin.

## mdl_limits

What a Quake MDL can hold of a model: a line for each thing it cannot. An
MDL is one mesh with its skin inside it, so a model's parts are written as
one; it has no tags.

## grey_palette

A palette for when Quake's own is not at hand: 256 greys, dark to light.

## palette_indices

A picture of four numbers a texel as numbers into a palette of 256
colours: each texel the nearest of the first 224 (Quake draws the last 32
unlit, whatever the light).

## write_mdl

The model as a Quake MDL file's bytes, with one skin `wide` by `tall`
texels (empty when it is more than one holds: mdl_limits says why). `skin`
is that picture as numbers into Quake's palette, a row at a time from the
top; without one of the right size the skin is one grey. A point is a byte
an axis within the box round every frame, so it comes back to within a
255th of that box's size, and a place on the skin to within a texel.

One box for every frame: the file has one scale.

A frame on its own: the corners of its box, its name, its points.
