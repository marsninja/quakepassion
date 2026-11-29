# duplicate

Duplicators as part of the scene's graph: each duplicator's images are
kept on a node of their own, joined to it, and a walker makes them again
only when what they are made from has changed. A duplicator held within
another (its `_group_in` naming the other) is worked out first, and the
one that holds it copies it whole, images and all: duplicators nest.

## Images

A duplicator's images as last made, and a mark of what they were made
from: its fields and the brushes it copies.

## Regeneration

What one regeneration found: the scene, every entity of it as the map
has them (for `_at` and `_path`), each entity's whole yield by serial (its
brushes, those of what it holds, and its images), and how many
duplicators' images were made afresh or kept.

## Regenerate

Visits every entity, and before an entity the groups it holds.

## Regenerate.regenerate

Marked first, so that a ring of groups holding each other ends.

## regenerate

Make every duplicator's images that need making, and answer what was
found: each duplicator's images by its serial.

The edges between groups drawn afresh from their fields, when the document has changed.

## with_regenerated

A map with every duplicator's images put in, as the walker made them:
`items` are the scene's entities as the map has them, in the scene's order.
