# scene

The studio's document is a graph.

A Scene holds an Item for every entity of the map and points at the selected
ones with Selected edges. Every edit is a walker that travels from the scene
to the selection and writes down what it changed, so each edit undoes; the
journal keeps those steps. Nothing here knows about the window: the same
edits run from the interface, from the console and from tests.

The document's faces that meet, its sides that make no face, and where a
kept set stands. Declarations live in scene.jac.

The document's entities by skill and mode, values replaced across them,
names kept apart when a map is pasted in, and the deeper logic audit.
Declarations live in scene.jac.

The document's edits by face: faces dropped and turned, brushes stood on
faces, and the flags sides carry. Declarations live in scene.jac.

What of a scene is off the grid. Declarations live in scene.jac.

Brushes handed from one entity to another that is already in the
document. Declarations live in scene.jac.

The scene's selection carried through a linear change. Declarations live
in scene.jac.

Faces linked to stay in one plane, two brushes cut to meet in a mitred
seam, and corners merged. Declarations live in scene.jac.

Groups that hold groups. A group says which group it is in by that
group's id (`_group_in`, `_group_id`); the Within edges are drawn from those
fields with the rest of the document's links, and a walker travels them.

The document's kept selections (sets), steps from the selection to its
kin, brushes by number and the swap. Declarations live in scene.jac.

The document's softlocks: where a map's logic can leave a player with no
way on. Declarations live in scene.jac.

The document's face picks, its wider selections and its brush tools.
Declarations live in scene.jac.

## Owns

An entity owns the brushes that make it: the world its walls, a door its
slab.

## Fires

An entity fires another: its `target` (or `killtarget`) is the other's
`targetname`. The edges are drawn from the fields (Scene.relink), so the
map's logic is a graph that walkers travel.

## Within

A group is held by another group: its `_group_in` is the other's
`_group_id`. Drawn from the fields with the Fires edges (Scene.relink), so
a walker gathers everything a group holds, through the groups it holds.

## Member

An entity or a brush belongs to a named set: a selection kept with the
document, to pick again later.

## Linked

A side of one brush is linked to a side of another: the two are kept in
one plane, so pushing either pushes both. `side` is which side of the brush
the edge leaves; the side it reaches is the one that lies in that plane.

## LINKS_KEY

The field that keeps a document's linked faces in a map file.

## planes_meet

Whether two planes are one plane, facing the same way or opposite ways.

## Faced

One selected face: the brush it is a side of, and which side.

## Item

One entity of the map: its key/value fields, as the map's entity lump
writes them. `serial` names it for the life of the document; `held` is false
once it has been deleted (the journal still knows it, so the delete undoes).

## Item.hidden

Out of sight while editing: not drawn, picked or built, but saved
and played like the rest.

## Item.origin

Its `origin`, when it has one that reads as three numbers.

## Item.model

The map model it draws ("*3" is 3), or -1 for a point entity.

## Item.title

What lists call it: its targetname when it has one, and a group by
the name it was given.

## Solid

One brush of the document: the space behind its sides. A shipped map's
geometry is not in the document; these are the brushes made or opened in the
studio.

## Solid.outlines

The outline of each side.

## Solid.bounds

The box around it: [low, high], or none when its sides enclose
nothing.

## VIEW_KEY

The fields a group keeps its own switches in: how it shows in the views
("grey" for outlines only, "hidden" for nothing), whether clicks pass it
by, whether builds leave it out, and the colour of its outlines.

## item_veil

How an entity shows in the views: "", "grey" or "hidden".

## item_switched

Whether an entity has one of its switches on.

## SET_PREFIX

What the fields that keep a document's sets in a map file begin with.

## LAYERS_KEY

The field that keeps, in a map file, the names of the sets switched off
as layers.

## PIVOT_KEY

The field a group keeps its own pivot in: what it turns and stretches
about, in place of its middle.

## side_loose

A side as a change left it, with the material lying as it did before:
where it was in the world, the face having moved through it.

## side_moved

A side moved by `delta`, its material staying where it lies on the face
(the mapping's shift takes up the move).

## sides_enclose

Whether sides enclose a brush: at least four of them keep an outline.

## read_vector

Three numbers from an entity field, or none.

## field_number

A number as an entity field writes it: whole numbers without a point.

## built_from

Whether the level is built from a point entity itself, not only from
brushes: a linked prefab's contents, a light's light.

A group's fields may ask for copies of its brushes.

## Change

One reversible change.

## Change.reshapes

Whether it changes what the level is built from: its brushes, or an
entity that owns some.

## FieldChange

A field set, changed or removed (`None` is "not there").

## FieldChange.reshapes

A linked prefab is built where its entity stands, and a light
lights what is round it.

## HoldChange

An item entering or leaving the document.

## SolidHold

A brush entering or leaving the document.

## SidesChange

A brush's sides replaced: moved, resized, cut or retextured.

## OwnChange

A brush handed from one entity to another.

## Step

One edit as the journal keeps it: what to call it and what it changed.

## Journal

The edits made, newest last, and the ones undone since.

## SetField

Set a field on every selected item (`value` None removes it).

## Remove

Take every selected item out of the document.

## Remove.apply

The world is the map itself and stays.

## Shift

Move every selected item that has an origin, and every selected brush. An
entity made of brushes moves by moving them.

## Shift.slid

Brushes already moved, so one selected with its entity moves once.

## Shift.locked

Whether materials go with their faces, or stay where they lie in
the world while the faces move through them.

## Shift.apply

A patch's control points go where its brushes go.

A group's own pivot goes with the group.

## Clone

Copy every selected entity, `offset` away from the original: a point
entity by its origin, an entity made of the scene's own brushes with copies
of them. A shipped map's brush entities are not copied: two cannot share a
map model.

## Clone.copied

Brushes copied along with their entity.

## Paint

Give every selected brush a material: on every side, or on one.

## Clip

Cut every selected brush along a plane, keeping what is behind it
("back"), in front of it ("front") or both as two brushes. A brush wholly on
the side not kept goes.

## Clip.cut

Each half without the sides the cut left behind it.

The plane misses it and it is on the side kept.

## Turn

Turn the selection about the vertical line through a pivot: brushes turn
with their materials, and point entities swing round it and face the new
way.

## Turn.axis

0, 1 or 2: the x, y or vertical axis.

## Turn.swing

A patch's control points, and a group's pivot, turn with it.

Up (-1) and down (-2) are not directions to turn.

## FaceEdit

What to do to a face: give it a material, or change how its material
lies. `sizes` gives the size in texels of each material a fit may meet.

## FaceEdit.source

The face a wrap or a projection takes its material and mapping from.

## FaceEdit.apply

The side as the edit leaves it: the same side when it changes
nothing.

The tagged face's material, carried round the corner onto
this face, or laid on it just as it lies on that one.

## Reface

Apply a face edit to every selected face, and to every side of every
selected brush.

## Stretch

Stretch the selection about a pivot by a factor along each axis (-1
mirrors): brushes with their materials, point entities by where they are and,
mirrored, by the way they face.

## Stretch.place

A patch's control points, and a group's pivot, stretch with it.

Mirrored, a patch built again would thicken toward its
other side: its rows are turned end for end to keep it.

## Remap

Carry the selection through a change of the world about a pivot (a turn,
a change of size, a shear, or any of them at once): brushes with their
materials, patches by their control points, point entities by where they
are and, when the change turns the floor under them, by the way they face.

## Remap.place

A patch's control points, and a group's pivot, go through it too.

Mirrored, a patch built again would thicken toward its
other side: its rows are turned end for end to keep it.

Up (-1) and down (-2) are not directions to turn.

## Carve

Cut the `cutters` out of every other brush of the document. A brush they
reach is left as the convex pieces outside them; one they swallow goes.

## Hollow

Turn every selected brush into a shell of walls.

## Finding

Something wrong with the document, and what it is wrong with.

## Finding.grave

Whether the map will not play as it is.

## Inspect

Look over the whole document for what would stop it playing or is likely
a mistake.

## Inspect.measure

A sliver of a face on a brush that is not itself a sliver.

## Reach

Everything an entity fires, and everything those fire in turn.

## Wake

Carries "this is set off" down the logic graph from what sets itself
off. A thing killed is not set off, so only what is fired is followed.

## LogicNode

Where an entity stands in the logic graph: how many firings from a
source, and which place down that column.

## Nested

Gathers every group a group holds, and those they hold, once each: it
starts at the group and goes back along the Within edges.

## Nested.gather

Come round to where it has been: fields can say a ring.

## FacePick

A face of a brush, by the brush and the number of its side.

## Scene

A map being edited. `revision` counts changes to its items and `picks`
changes to the selection, so panels know when to refresh.

Faces dropped, turned and built on; side flags (impl/scene.faces.impl.jac)

Entities by skill and mode, values replaced, the deeper audit (impl/scene.entities.impl.jac)

Groups' own switches and what a build is made from (impl/scene.select.impl.jac)

Kept selections and wider picks (impl/scene.select.impl.jac)

Linked faces, mitred seams and merged corners (impl/scene.links.impl.jac)

## Scene.path

Where the scene is kept, when it is a file of its own.

## Scene.geometry

Counts changes to what the level is built from.

## Scene.linked

The revision the Fires edges were drawn at.

## Scene.set_names

The names of the selections kept as sets, in the order made; and
those of them switched off as layers, their members hidden.

## Scene.items

Every item in the document, in map order.

## Scene.selected_solids

The selected brushes.

## Scene.solids_of

An entity's brushes.

## Scene.solids

Every brush in the document.

## Scene.owner_of

The entity that owns a brush.

## Scene.world

The world entity, made when the document has none.

## Scene.add_solid

Add a brush without journalling it (loading, and Clone's copies).

## Scene.create_solid

Add a brush to an entity (the world when none is named) and select
it. None when the sides enclose nothing.

## Scene.faces

The selected faces.

## Scene.face_sides

Which sides of a brush are selected as faces.

## Scene.select_face

Select a face: alone, or added to (or dropped from) the faces.

## Scene.reface

Apply a face edit to the selected faces and brushes.

Faces linked to those changed are changed with them.

## Scene.select_all

Select every entity and brush ("entities" or "brushes" for one
kind). Answers how many.

## Scene.invert_selection

Select what is not selected and drop what is.

Some of its brushes were selected: the rest are now.

## Scene.select_material

Select every brush with a side of a material.

## Scene.stretch_selection

Stretch the selection about its middle by a factor along each axis
(-1 mirrors).

## Scene.remap_selection

Carry the selection through a change of the world (a turn, a change
of size, a shear, or any of them at once) about a point: its own middle
put on the grid when none is given.

## Scene.drop_faces

Take the picked faces off their brushes, where the other sides close
without them. Answers how many faces went.

The others do not close without it: this brush keeps its faces.

## Scene.flip_faces

Turn each picked face to face the other way, where the other sides
still close a brush. Answers how many turned.

One face a brush: two turned at once seldom close anything.

## Scene.build_on_faces

Stand a brush on each picked face: "cone" (to a point `size` out),
"prism" (the face pushed out by `size`) or "walls" (round its edge,
`size` out and `thickness` in). The new brushes are left selected.
Answers how many were made.

## Scene.remake_patch

Build a patch again with another grid of control points, another
fineness (prisms a curve) or another thickness; zero or less keeps what
it has.

Its places on the material, while it has as many as control points.

Another grid of control points: the places kept were for the old one.

## Scene.grow_patch

One more curve across ("u") or up ("v") a patch, or one fewer.

## Scene.patch_places

Where a patch's control points lie on its material, in texels, two
numbers a point (none when it has not been told).

## Scene.set_patch_places

Tell a patch where its control points lie on its material (none
forgets them), and build it again so that its surface takes the
material as they say.

Forgotten: its faces go back to the material's plain lie, not the one they were given.

## Scene.patch_lies

Where a patch's built surface has its material at its first corner
and at its last, as its brushes' own faces say: four numbers, or none
when a corner is pinched to a point.

Each corner with the two points beside it, which say which way the surface faces there.

The prism the corner is a corner of: no side of it has the point outside.

## Scene.lift_terrain

Lift (or lower) a terrain inside a rectangle of the world, with a
falloff outside it.

## Scene.set_pattern

Split a terrain's cells along the same diagonal (""), the other
("other") or each in turn ("alt").

## Scene.paint_terrain

Give the top of every prism of a terrain within `radius` of a point
a material. Answers how many prisms changed.

The prism's top: the one side that faces up.

## Scene.terrain_origin

Where a terrain stands: the low corner of its brushes.

## Scene.touch_terrain

Move the corner of a terrain's grid nearest a place, and the corners
that go with it (joined to it along the grid, within `variance` of its
height). Answers how many corners moved.

## Scene.lift_cells

Move the corners of some of a terrain's cells up or down.

## Scene.move_terrain

Move a terrain's top (every height) or its bottom (the underside of
its base, its top staying where it is).

The underside goes down (or up) and the base grows (or thins) by as
much, so the top stays where it is.

## Scene.rebuild_item

Give an entity other brushes in place of its own, and set fields on
it, as one step: a shape built again from other numbers.

## Scene.caulk_selection

Give the faces of the selected brushes that another selected brush
covers a material that is not drawn. Answers how many faces changed.

## Scene.paint_face

Give one side of a brush a material.

## Scene.glue_face

Put the one picked face in a plane (facing as it does): its brush
reaches to that plane, or back to it. False when that leaves nothing.

The plane, facing the way the face does.

## Scene.step_face

Go from the one picked face to the brush's next (or, with -1, the one
before). False when it is not one face that is picked.

Past sides that make no face.

## Scene.flag_sides

Set (or clear, or replace) bits of the contents, the surface flags or
the value of the picked faces, or of every side of the selected brushes.
`how` is "set", "clear" or "put". Answers how many sides changed.

## Scene.spawn_excluded

The entities a skill or mode leaves out: "easy", "normal", "hard" or
"deathmatch" (the spawnflags every game shares, and Quake III's
`notsingle` and `notfree`).

Quake III says it in fields of its own.

## Scene.spawn_preview

Hide what a skill or mode leaves out, and show again what the last
one hid. Answers what is hidden for it now.

## Scene.replace_values

In a field of the selected entities (of every entity, when
`everywhere`), put `fresh` where `old` stands. Answers how many changed.

## Scene.audit

What the map's logic leaves hanging, beyond what `problems` reports:
names nothing fires.

## Scene.waits

Whether an entity does nothing until it is fired: a relay, a counter,
a target, a path corner, or a named door, platform or train.

One that starts on runs from the first; any other waits to be started.

## Scene.woken

Everything that is ever set off: what sets itself off (a trigger
walked into, a button, a monster that dies), and whatever that fires,
and so on down.

## Scene.softlocks

Where the map's logic can leave a player stuck: what waits on things
that are never set off themselves, counters that more must fire than
ever can, and doors that want a key the level does not have.

## Scene.groups

The document's groups, in map order.

## Scene.built_map

What a build is made from: without the groups that builds skip and,
unless it is to be played, without what is hidden or shown as outlines
only.

## Scene.filtered

Whether `built_map` leaves anything of the document out.

## Scene.keep_set

Keep the selection as a set of that name, in place of any there was.
Answers how many it holds.

## Scene.set_items

What a set holds that is still in the document.

## Scene.pick_set

Select a set's members, alone or added. Answers how many.

## Scene.layer_shown

A set is a layer too: whether its members are shown.

## Scene.show_layer

Show or hide a set's members as a layer. What another layer still
hides stays hidden. Answers how many changed.

What the layers still off hold stays out of sight.

What is out of sight is not selected.

## Scene.only_layer

Show one layer and hide every other. Answers how many changed.

## Scene.set_words

A set as words a map file keeps: an entity by its place in the map
(`4`), a brush by its entity's place and its own (`0:12`).

## Scene.restore_set

Make a set again from those words, over the entities in map order.

## Scene.select_kin

Step from the selection to its kin: "parent" (the entities that own
the selected brushes), "child" (the selected entities' brushes), "next"
or "prev" (the one selected thing's neighbour in the map). Answers how
many are selected afterwards, or 0 when there is nowhere to step.

## Scene.select_numbered

Select a brush by its entity's place in the map and its own within
it, as a compiler names them (the entity itself when `brush` is below 0).

## Scene.swap_selection

The two selected things change places.

Where each is: an entity at its origin or the middle of its brushes, a
brush at the middle of its box.

## Scene.selection_pivot

The pivot the one selected group keeps for itself, when it keeps one.

## Scene.selection_hub

Where the selection turns and stretches about when nothing says
otherwise: its middle, put on the grid.

## Scene.set_pivot

Give the one selected group a pivot of its own, or take it away.

## Scene.inflate_selection

Push every side of the selected brushes out by a distance (in, when it
is negative). Answers how many brushes changed.

Pushed in until nothing is left: this one stays as it is.

## Scene.carve_selection

Cut the selected brushes out of every other. Answers how many brushes
changed.

## Scene.intersect_selection

Replace the selected brushes with what they all share.

## Scene.hollow_selection

Turn the selected brushes into shells of walls.

## Scene.merge_selection

Join the selected brushes into one, when together they are convex.

## Scene.move_corners

Move the corners of a brush nearest `spots`.

## Scene.move_corners_shared

Move those corners of a brush and, with them, the corners of every
other brush that stand at the same points, as one step: corners that
are shared stay shared. Answers how many brushes changed (none when the
move would leave any of them flat, and then none is changed).

The brush in hand first: if it has no corner there, nothing moves.

No corner of this one is at any of those points.

All of them or none.

## Scene.problems

What is wrong with the document.

## Scene.make_terrain

Add a terrain: a group of two prisms a cell over a base, its heights
kept in its fields. `origin` is the low corner of its underside.

## Scene.terrain_grid

A terrain's grid from its fields: [cols, rows, cell, base], or none
when the entity is not a terrain.

## Scene.set_heights

Give a terrain other heights and build its brushes again from them.

Its brushes were added to or taken from by hand: no longer a grid.

Where it stands now: the low corner of its brushes, wherever it was moved.

## Scene.sculpt_terrain

A stroke of a sculpting brush on a terrain, centred at (x, y).

## Scene.replace_material

Give every side that has one material another: in the selected
brushes, or in every brush. Answers how many sides changed.

## Scene.snap_selection

Put the corners of the selected brushes, and the origins of the
selected entities, on a grid. Answers how many things moved.

The whole document when asked: every brush, and every entity that stands somewhere.

Corners that fall together would leave it flat: it is left as it is.

## Scene.off_grid

How many brushes have a corner, and entities an origin, off a grid.

## Scene.align_selection

Line the selected brushes up along an axis: their low sides, their
high sides or their middles brought to the selection's own.

To the selection's own low, high or middle; or to where it is told.

## Scene.set_mark

Along an axis, the low side, high side or middle of a kept set's box.
None when the set holds nothing with a size.

## Scene.pick_all_faces

Every side of the brushes that have a picked face becomes picked.

## Scene.invert_faces

Within the brushes that have picked faces: the others, instead.

## Scene.extend_faces

Pick, in every brush of the document, the faces that lie in the
plane of a picked face and face its way.

## Scene.adjoin_faces

Pick the faces that lie in a picked face's plane and adjoin it (share
a length of edge with it, or lie over it), and those that adjoin them,
and so on: a floor of many brushes, and not one across the room.

The faces picked now, each with its plane and its outline; those found are added to the end
and looked from in their turn.

Every other face that lies in one of those planes: only these can adjoin.

## Scene.beside_faces

Pick the faces of each brush that share an edge with a picked face of it.

## Scene.wrap_round

Carry a face's material round its brush onto the brush's picked
faces: each takes it from the face beside it that already has it, turned
about the edge they share, starting from the face given. A column's
sides take it one after another, both ways round. Answers how many
faces took it.

How the material lies on each face reached so far, the given one first.

## Scene.prune_sides

Take out the sides that make no face from the selected brushes (from
every brush when `everywhere`), and the brushes that then enclose
nothing, as one step. Brushes with linked faces are left as they are.
Answers [sides dropped, brushes dropped, brushes left alone].

Its links go by the places of its sides, which this would shift.

## Scene.glue_selection

Move the selected brushes so that the side of each that most nearly
faces a plane lies on it (glued against the face that has that plane).

The side that looks back at the plane: glued, the two faces touch.

How far its own face is in front of the plane, at its middle.

## Scene.statistics

Counts of what the document holds: brushes, sides, entities by
class, materials by how many sides have them.

## Scene.make_patch

Add a patch: a group of thin prisms under the surface its control
points bend, the points kept in its fields.

## Scene.patch_grid

A patch's grid from its fields: [width, height, steps, thickness], or
none when the entity is not a patch.

## Scene.set_patch

Give a patch other control points and build its prisms again.

## Scene.hide_selection

Put the selection out of sight (and out of the selection). Answers
how many things were hidden.

## Scene.hide_others

Hide everything but the selection.

## Scene.show_all

Bring everything hidden back. Answers how many things were.

## Scene.shown_map

The document as a map without what is hidden: what is built while
editing.

## Scene.select_field

Select every entity whose field has a value. Answers how many.

## Scene.set_fields

Set several fields on the selection as one step (None removes one).

## Scene.add_brushes

Add brushes to an entity as one step (a duplicator's images made real).

## Scene.flag_selection

Set or clear one bit of the selection's spawnflags (bit 0 is 1).

No options is no field.

## Scene.bump_selection

Add to a number field of every selected item: one that has it, or
every one when `fill`. `wrap` keeps it under that many (an angle's 360).

## Scene.select_named

Select every entity with a targetname. Answers how many.

## Scene.relink

Draw the Fires and Within edges again from the entities' fields.

A group in a group: by the id the other goes by.

## Scene.nested_in

Groups that hold groups (impl/scene.nest.impl.jac)

The group a group is in, the groups it holds, and every group it
holds through those.

## Scene.nest

Put groups in a group, or with None take them out, as one step.
False when nothing changed or a group would be in itself.

A group cannot be in itself, nor in one it holds.

## Scene.tops

Those of some entities whose own group is not among them: a group
picked with what it holds is one thing to name or to move elsewhere.

## Scene.pick_nested

Pick what the picked groups hold, however they came to be picked.
Answers how many it added.

## Scene.regroup

Give copies of groups ids of their own, and what was copied with
them follows: a copy of a group and what it holds is a group apart.

## Scene.set_field_of

Set (or with None remove) one entity's field, whatever is selected.

## Scene.links

Bring the Fires edges in line with the document when it has changed.

## Scene.reach

Everything an entity sets off, directly or through others.

## Scene.fresh_name

A targetname no entity has yet.

## Scene.link

Make one entity fire another: the second gets a targetname when it
has none, and the first's target becomes it.

## Scene.unlink

Stop an entity firing another (or anything, when none is named).

## Scene.logic_nodes

The entities that fire or are fired, placed in columns by how far
from a source they are.

A column further for each firing, as far as the longest chain; a loop
stops being followed once it is as long as the graph.

## Scene.loops

The entities that set themselves off through others.

## Scene.selection_map

The selection as a map: selected brushes as a world's, selected
entities with theirs.

## Scene.insert_map

Add a map's entities and brushes to the document, moved by `offset`,
and select them. A world's brushes join this world, or a new func_group
named `group` when one is given.

A gadget pasted twice is two gadgets, not one wired to the first: a
name the pasted entities give themselves and fire among themselves
gets a new one when the document already uses it, and what fires it
among them follows. A name nothing pasted fires is left alone, so a
door pasted by itself is still opened by what opened the first.

Groups that hold groups come as they were, among themselves: an id
the document already uses gets a new one, and what is in it follows.

A map's first entity says which form it is written in; that is the
file's business, not the entity's.

## Scene.group_selection

Hand the selected brushes to a new func_group: brushes that stay
part of the world but are picked and moved as one.

## Scene.select_solid

Select a brush: alone, or added to (or dropped from) the selection.

## Scene.reshape

Replace a brush's sides (a resize, a cut). Refused when the new sides
enclose nothing.

## Scene.push_side

Move one side of a brush along its normal, and with it every side
linked to it.

All of them or none: a brush left with nothing inside stops the push.

## Scene.side_in

The side of a brush that lies in a plane (-1 when none does).

## Scene.linked_sides

Every side linked to a side, through however many links: each brush
still in the document, with the side of it that is still in the plane.

Outward from the side, a link at a time, each side met once.

## Scene.share_linked

Carry what a step did to sides' materials onto the sides linked to
them, so that faces that are linked share one material and one way of
laying it: each side the step changed, its links given the same edit
(or, with `material`, that material). Added to the step; each linked
side once.

What the step left each brush with, and which of their sides it touched.

## Scene.link_sides

Link a side of one brush to a side of another. They must lie in one
plane. False when they do not, or are linked already.

## Scene.unlink_side

Take a side out of every link it is in. Answers how many links went.

## Scene.link_faces

Link the selected faces that lie in one plane with the first of them.
Answers how many links were made.

## Scene.link_coplanar

Link every pair of sides, among these brushes, that lie in one plane
facing the same way: the faces a cut left in several pieces. Answers
how many links were made.

One plane, and facing the same way: one face in pieces.

## Scene.link_count

How many links there are between brushes still in the document.

A side at a time: two brushes may be linked on more than one side.

## Scene.links_words

The links as a map file keeps them, and back.

## Scene.miter_selection

Cut the two selected brushes on the plane that halves the angle
between them where they overlap, so that they meet in a seam.

Where the two overlap, and where each one's which middle is from there.

Both run the same way from where they meet: no seam between them.

Each keeps the side of the seam its which middle is on.

## Scene.merge_corners

Move one corner of a brush onto another, leaving one where two were.

## Scene.clip_selection

Cut the selected brushes along a plane, keeping "back", "front" or
"both"; with both, the new halves join the selection.

## Scene.selection_middle

The middle of the selection: of its brushes' boxes and its entities'
origins. None when nothing selected is anywhere.

## Scene.turn_selection

Turn the selection by an angle in degrees about the vertical line
through its middle (snapped to `grid`, so quarter turns stay on it).

## Scene.tie_selection

Hand the selected brushes to an entity: a new one of `classname`, or
the world when it is empty. Answers the entity that took them.

## Scene.hand_selection

Hand the selected brushes to an entity that is already there (the
world, a group, a door), as one step. Answers how many changed hands.

## Scene.paint_selection

Give the selected brushes a material (on one side when `side` names
it).

## Scene.add_item

Add an item without journalling it (loading, and Clone's copies).

## Scene.select

Select an item: alone, or added to (or dropped from) the selection.

A group is picked, and let go, with the groups it holds.

## Scene.commit

Keep a finished step: it becomes the newest thing to undo.

## Scene.changed

Deleted items and brushes leave the selection.

A face picked on a brush that has gone, or has fewer sides now.

## Scene.refuses

Why a field cannot take a value ("" when it can). An origin that is
not three numbers leaves an entity nowhere, and a map whose player start
is nowhere does not load.

## Scene.set_field

Set a field on the selection.

## Scene.unset_field

An entity without a class is not an entity.

## Scene.clone_selection

Copy the selection; the copies become the selection.

## Scene.create

Add a new entity and select it.

## Scene.undo

Undo the newest step. Answers its label ("" when there was none).

## Scene.entities

The document as the map's entities.

## Scene.text

The document as an entity lump.

## scene_map

The document as a map: every entity with its brushes.

The kept selections ride in the first entity's fields.

## scene_from_map

A document of a map file's entities and brushes.

A curved patch of the map becomes a patch of the scene: a group
of its own, its control points in its fields.

Where the file laid its material, a control point at a time.

Kept selections come back as sets, and leave the fields.

And the layers that were off are off again.

And the faces that were linked are linked again.

## scene_of

A document of a map's entities.

## spawn_bit

The spawnflags bit that leaves an entity out of a skill or a mode.

## side_flagged

A side with other contents, surface flags or value.

## brush_place

Where a brush stands in a list of them (-1 when it is not there).

## corners_middle

The middle of a brush's corners.

## item_place

Where one of a list is, or -1.

## Scene.drop_set

A layer that was off shows its members again as it goes.

## fires_once

What fires once and never again: a trigger made for it, a monster's
death, a thing picked up, a button or trigger told to wait for ever.
