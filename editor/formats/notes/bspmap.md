# bspmap

A built level's brushes as a map: what makes a shipped Quake II or Quake
III level, or a generated one, editable.

Those formats keep each brush as its planes. A brush's sides get their
materials back from the faces the level draws on them, and each material's
lie from the face's own texture coordinates; a side no face is drawn on
takes a neighbour's material. Quake's own format keeps no brushes, so there
is nothing here for it.

## level_material

A level texture's name as scenes name materials.

## solved

Four unknowns from four equations, each row its coefficients and then its
right side. None when the equations do not pin them down.

## face_mapping

How a face's material lies, from the texture coordinates of three of its
corners: the axes in the face's plane that reproduce them. None when the
face has no coordinates or its corners are in a line.

The corner furthest from the line through the first two.

## bsp_items

A level's entities and brushes as a map's. `entities` are the level's
entities as fields; one whose `model` is "*n" gets model n's brushes, and
the world gets model 0's. `sizes` gives the width and height a material is
drawn at, where that is not what the level records. No items when the level
keeps no brushes.

The sides that make a face; a level's extra bevel planes do not.

Each face names the material of the side it is drawn on.

The size the scene will draw the material at, when the level's
own record of it does not say (Quake III's does not).

A side nothing is drawn on takes a neighbour's material.
