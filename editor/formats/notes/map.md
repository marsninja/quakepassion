# map

The .map text format: entities as key/value pairs, each holding the
brushes that make it.

Read and written here in its classic form (Quake, with Quake II's three
trailing numbers) and its Valve 220 form, whose faces carry their texture
axes outright; a face read in either form reads back out as it was. The
studio's own scenes are .map files in the Valve 220 form, so every other
Quake editor can open them.

## MapPatch

A curved patch as a Quake III map keeps it: `width` by `height` control
points, row by row, and its material.

## MapPatch.places

Where each control point lies on the material, in texels, two
numbers a point in the order of `points`; empty when not said.

## MapItem

One entity of a map: its fields in order, its brushes (each the list of
its sides), and its curved patches.

## MapFile

A map as read: its entities, and what could not be read.

## MapFile.form

"valve" when any face was written with texture axes, "primitives"
when any brush was a Quake III brushDef, else "classic".

## MapFile.skipped

Blocks of a kind that is not read.

## map_tokens

The words of a map: quoted strings (marked by a leading quote), brackets
and parentheses on their own, and everything else split at spaces. A brace
counts only when it stands alone, since texture names may begin with one.

## MapCursor

Reads a token list from where it stands.

## MapCursor.skip_block

Pass over a block already opened, with whatever it nests.

## read_side

Read one face: three points, a texture name, and its mapping in either
form. None when the points are in a line.

Quake II's contents, surface flags and value follow when present.

## map_number

Whether a word is a number (and so not the start of the next face).

## read_map

Read a map's text.

A block of a kind this does not read.

## read_patch

A Quake III curved patch, from after its `patchDef2` word to the brace
that closes it: the material, the size, then `width` rows of `height`
control points, each a place and two texture coordinates. Kept row by row
of `width` points. None when the size is not odd by odd.

Beside each point, where it lies on the texture, in whole repeats of it.

Anything a later format adds.

## read_primitive

A Quake III brush written as `brushDef`: each side three points, a
texture matrix and a material. The matrix says how the material lies in
repeats of its texture, so the texture's size is wanted to read it: `sizes`
gives it by the material's name as the file has it (64 by 64 when it does
not).

Its contents, flags and value, when it has them.

## map_decimal

A number as a map writes it: whole when it is whole, else to six places
without trailing zeros.

## map_fine

A number of a texture matrix: to ten places, since a step of a unit is a
small share of a texture and maps are large.

## side_points

Three points of a side for writing: the ones it was read with, else three
corners of its outline, which lie on its plane in the map's winding.

## map_materials

The materials a map names, each once, in the order met: its brushes'
sides and its patches.

## patch_lines

A patch as a `patchDef2` block's lines: its material, its size, and its
control points a column at a time, each with its place on the texture in
repeats. Without places of its own the texture is spread once over it.

## write_map

Write a map. `form` is "valve" (texture axes on every face), "classic",
or "primitives" (Quake III's `brushDef`, a matrix a face, for which `sizes`
gives each material's texture size by its name; 64 by 64 when it does not);
`quake2` adds each face's contents, flags and value. Without `comments` the
lines that number entities and brushes are left out, and with `whole` every
plane point is written as whole numbers, for tools that read nothing else.
An entity's curved patches are written as `patchDef2` in any form.

What other editors look for to pick the form.

A side that carries any of the three keeps them, whatever the map is for.

## map_renamed

A map with its materials called other names: every side and patch whose
material `names` has takes the name it gives; the rest keep theirs.
