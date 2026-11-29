# studio_select_tests

A floor, a cube from the origin to (64, 64, 64), a player start and a
light.

## test a selection is kept as a set and picked again

Added to what is selected, or alone.

Kept again under the same name, a set holds the new selection only.

## test sets are written with the map and come back from it

The document itself does not carry them as fields.

## test the selection steps to its owner, its brushes and its neighbours

Two brushes have no one neighbour; an entity without brushes has no child.

## test two selected things change places, and change back

The cube's middle was (32, 32, 32); the start stood at (-64, -64, 24).

Two entities.

## test a group's own switches decide what a build is made from

Nothing is left out to begin with.

Shown as outlines only, or hidden: out of the level while editing, in it when played.

Skipped in builds: out of both.

Locked changes nothing that is built.

A brush hidden while editing is in what is played.

## test a set is a layer: hidden and shown as one, and what another layer hides stays hidden

Hidden, its members go out of sight and out of the selection.

What is built for editing leaves them out; what is built for play does not.

The wall is in both layers: with the other off too, showing one does not bring it back.

One alone: every other layer off, and with it what the two share.

A layer forgotten shows what it hid.

## test the layers that are off are written with the map and are off when it is read

The document's own fields are not touched by the writing.
