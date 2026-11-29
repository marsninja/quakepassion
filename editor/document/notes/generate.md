# generate

Brushes that make more of themselves when the level is built.

A group is a duplicator when it says how many copies it wants: each copy
stands `_offset` on from the last, is turned `_turn` degrees more about the
line through `_pivot` along `_axis` (the vertical through the group's own
middle when it names neither), and is `_grow` times the size of the last.
`_mirror` adds its image across the planes through the pivot on one axis or
several; `_at` puts an image at every entity of a name, and `_path` at every
corner of a path. `_materials` gives the images materials in turn, and
`_each` makes each image an entity of its own with the numbers in its names
counted up. The copies are images: they follow the group whenever it is
edited, and exist only in what is built until they are made real.

----------------------------------------------------------------------
Makers: groups whose brushes are built as something made from them

----------------------------------------------------------------------
Prefabs within prefabs, and instances that differ

## DUPLICATOR_KEYS

The keys that make a group a duplicator.

## mirror_axes

The axes a `_mirror` field names, in order.

## copies_asked

How many copies a duplicator's fields ask for in a row.

## duplicates

Whether an entity's fields ask for copies of its brushes.

## brushes_middle

The middle of the box round some brushes.

## placed

Brushes turned about the vertical through a pivot and then moved.

## path_spots

Where copies lie along a path when they are laid a tile's length apart:
each [x, y, z, the way it faces in radians]. Along every leg as many tiles
as fit, spaced evenly and facing along it; at every bend between two legs
an elbow, facing half way between them, with half a tile's room kept clear
of it on either side. A leg too short for a tile has none.

Room for the elbows at the leg's ends that are bends.

Straight back on itself there is no half way: it faces on.

## named_items

The entities of a name, among a map's.

## image_sets

A duplicator's images, each the brushes of one copy: the copies in a
row, one at every entity `_at` names and at every corner of `_path` (found
among `others`), then the mirror images of the group and of all of those.

One at every entity of a name, facing the way that entity does.

One at every corner of a path, facing along it.

Laid along the path a tile's length apart, with one turned half way at each bend.

Materials in turn, for the images so far.

The mirror images, across one plane or several, of the group and of
every image made so far.

## image_brushes

The brushes a duplicator's images are made of, all together. The group's
own brushes are not among them.

## counted_name

A name with the number at its end counted up by `more` (a name without
one counts from 1).

## with_images

A map with every duplicator's images put in: as brushes of its own
entity (the world's, for a group), or, when it asks for `_each`, as
entities of their own with their names counted up. What is built and
played. `found` has the images already made, by the entity's place among
`items`.

Made already (with what the group holds copied too), or made here.

## DIGGER_KEY

The field that makes a group a digger: its brushes are holes, cut out of
everything else when the level is built and never built themselves.

## digs

Whether an entity's fields make its brushes holes.

## with_holes

A map with its diggers' brushes cut out of every other brush, and the
diggers themselves left out. The document keeps them whole: move a digger
and the hole moves.

## MAKER_KEYS

The fields that make a group a maker. Its brushes are kept in the
document as they are and built as what the field says: `_hollow <t>` as
shells of walls so thick, `_walls <t>` as the upright walls of those shells
alone, `_arch <count> [thickness]` as an arch of so many blocks spanning
each brush's box.

## maker_numbers

The numbers a maker's field holds (none when it has no such field, or
its first number is not more than nothing).

## makes

Whether an entity's fields make its brushes something else when built.

## made_brushes

What a maker builds of one brush. A brush the maker can make nothing of
(walls that would meet in the middle) is built as it is.

The brush with its upright sides moved in: carved out of it, the
floor and the roof go too and the walls are left.

## with_makers

A map with every maker's brushes as it builds them, and the makers'
own fields left off what is built.

## map_box

The box round a map's brushes and the places of its entities: [low,
high], or none when it has neither.

## map_shifted

A map's entities and brushes moved.

## prefab_overridden

An instance of a prefab as its own fields change it. `_swap` gives
materials in pairs, each old one's sides taking the new; `_put` sets fields
on its entities, "who key value" apart at semicolons, who being a classname
or a targetname; `_names` is a word added to every name in it, so that two
instances of a gadget do not fire each other.

By the name it had before any word was added to it.

## with_prefabs

Prefabs within a prefab put in: each `misc_prefab` among the items gives
way to what `inner` holds for its name, standing with the middle of its
underside on the instance's origin and changed as the instance says. A
prefab `inner` does not hold is left out.

## prefab_change

How an instance of a prefab turns and sizes what it stands for: `_scale`
times as large (one number, or three for x, y and z; a negative one
mirrors), and then turned: rolled about its length, pitched nose down, and
turned about the upright, as its `angles` or its `angle` says. None when
it does neither, or when its size would flatten what it holds.

As the games turn a thing: rolled (y toward z), then pitched nose down (x toward -z), then round.

## prefab_turns

The turns an instance asks for, in degrees: [pitch, yaw, roll]. Its
`angles` says all three, in that order as the games write them; without
one its `angle` is the turn about the upright.

Up and down are ways for a thing to face, not turns of what it holds.

## prefab_yaw

The degrees an instance is turned about the upright.

## map_remapped

A map's entities and brushes carried through a change of the world about
a point, materials staying on their faces; what faces a way faces `yaw`
degrees further round. A brush the change would flatten is left out.

## prefab_placed

A prefab's contents as an instance of it places them: standing with the
middle of the underside on the instance's origin, sized and turned about
that point as the instance says, and then changed as it says (materials,
fields, names). Nothing when the instance has no place or the prefab no
size.

## with_patches

A map with its patches as curved patches again. In a scene a patch is a
group of thin prisms with its control points in its fields; a Quake III
map keeps the control points themselves. Each such group gives way to a
patch of the first entity (the world), with the material of its prisms and
its places on that material when it has any.
