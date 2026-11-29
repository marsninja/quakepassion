# studio_document_tests

## test setting a field edits every selected item and undoes as one step

Setting the same value again changes nothing and journals nothing.

## test deleting takes items out of the document and the selection, and undoes

The world stays; the grunt goes.

## test duplicating copies point entities and selects the copies

A brush entity alone has nothing to copy.

## built

A document with a floor and a pillar in the world, and a door made of one
brush.

## test brushes belong to entities and are found by serial

Entities and brushes share one run of serials.

## test a new brush is journalled, selected and refused when it encloses nothing

Three planes do not enclose a brush, nor does a box turned inside out.

## test a document with brushes writes as a map and reads back the same

The entity lump is the entities alone.

## test the document counts changes to what the level is built from

Deleting an entity that owns brushes changes the level; one that owns none does not.

## test brushes are tied to a new entity and handed back to the world

Already the world's: nothing to do.

## test clipping keeps a side or both, and a brush left with nothing goes

Across the pillar at half height.

Keeping what is behind a plane the brush is wholly in front of removes it.

A plane that misses changes nothing.

## test turning swings the selection round its middle and turns what faces

64 by 16 about (96, 0) becomes 16 by 64 about it.

The pivot snaps to the grid at (64, -48): the start swings to the far side and faces back.

## test faces are picked by edges that carry their side

Picked again while adding, a face is dropped.

A face picked alone replaces everything selected; selecting a brush drops the faces.

## test mirroring and stretching the selection undo

The two span x -64..64, so the mirror is about x = 0.

## test the selection turns about the x and y axes too

A 64 x 64 x 128 pillar laid on its side along y.

## test carving cuts the selection out of every other brush and undoes as one step

The floor is four pieces round the hole and the wall has lost a corner.

With nothing selected, or nothing reached, nothing is carved.

## test intersecting, hollowing and merging replace the selection and undo

Cut in two, a wall merges back; with the floor it does not.

## test targets are edges between entities, redrawn when the fields change

Everything the button sets off, through the relay.

## test linking names what is fired and aims what fires; unlinking clears the aim

Aiming at something already named only changes the aim.

## test the logic graph puts each entity a column past what fires it

A door that fires the button closes a loop: every entity on it is found, and the check says so.

## test the selection is copied as a map and pasted back moved

Through the map format, as the clipboard carries it.

An entity that came first in the text does not keep the file's version line.

As a group: the world's brushes come in under a func_group of their own.

## test options are set a bit at a time and numbers nudged, across the selection

An angle wraps round; a field the entity lacks is left alone unless asked for.

## test hidden things leave the selection and the edited build, not the map

Everything but the selection: the floor goes, the wall and nothing else stays.

## test a terrain is a group of prisms that a stroke reshapes and undo restores

Only the four cells round the one raised corner changed (and the field), and their materials stayed.

A stroke off the terrain changes nothing; moved, the terrain is sculpted where it now stands.

With a brush taken away it is no longer a grid, and is left alone.

## test a patch is a group of prisms that a control point bends and a move carries

Moved as a whole, its control points go with its brushes.

## test picked faces spread to the whole brush, to the others, and across a plane

The top of the brush beside it lies in the same plane; the floor's top does not.

## test a brush is glued against a plane by the side that faces it

Against the wall's +x face, and down onto the floor's top.

## test a map's curved patch opens as a patch of the scene

Saved and opened again it is still a patch, its points in its fields.
