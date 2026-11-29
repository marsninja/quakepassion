# studio_compile_tests

A room: a floor, two walls, a door of one brush, a trigger and a start.

## test a swatch is a colour from the name with its grid drawn in

The line at the edge is darker than the field.

## test the world's brushes are model 0 and each brush entity gets a model

Two world brushes draw six faces each; the clip brush draws none.

## test faces wind for the renderer, map their material and remember their brush

512 units of floor across a 64 texel swatch is eight repeats.

## test a compiled scene prepares as a level and holds the player up

Straight down from above the floor stops on it; out past the clip wall does not pass.

## test a brush between a point and a lamp shadows it

Round the end of the wall, and from on the wall's own lit side.

## test a scene with a light gets a lightmap on every face of the world

Direct light alone, to measure the least light in a shadow by.

Without a light it stays as the compiler shaded it.

Bright under the lamp, down to the scene's least light in the wall's shadow.

The world's _minlight (of 255) is the least instead: 51 is a fifth, 25 of 127.

A scene too large for the budget is left flat, and says so.

## walled_hall

A hall with walls all round, a roof, and a wall across its middle.

## test a baked level prepares, finds the player's cell and draws less behind a wall

From the west room, the faces of the east room's cells are left out.

## test a brush of the world moved is found among the faces and brushes it changed, and taken in place

Through where the wall stands, and through where it is moved to.

Nothing changed: nothing to take.

Anything more than brushes of the world moving is built again whole:
an entity's field, a material, a brush more, the door (a model of its own).
