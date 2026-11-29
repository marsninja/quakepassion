# gltf

Models written out and read in as glTF, the form engines and modelling
programs trade in now. A glTF is a description in JSON beside the numbers
it describes; a `.glb` is both in one file, which is what is written here,
and either is read. glTF's y is up and Quake's z is, so points are turned
on the way out and back on the way in.

What is written is the model as it stands at one frame: a mesh of one
primitive a part, each with its points, the way each faces, its places on
the skin and its triangles. What is read is every triangle primitive of
every mesh, as a part each; what a file says of where its meshes stand in
a scene is not followed, nor are files that keep their numbers in another
file beside them.

## Json

A JSON value: "null", "bool", "number", "text", "list" or "object". A
list's items are in `items`; an object's are too, beside their `names`.

## Json.of

An object's value of a name, or none.

## Json.whole

An object's whole number of a name (`otherwise` when it has none).

## Json.words

An object's words of a name (nothing when it has none).

## Json.listed

An object's list of a name (empty when it has none).

## json_value

Read one value from `text` at `cursor[0]`, which is left after it. None
when what stands there is no JSON.

## json_read

JSON text as a value. None when it is not JSON, or more follows it.

## json_text

Text as JSON has it between its quotes.

## base64_bytes

The bytes base64 text stands for. None when it is not base64.

Keep only the bits not yet given out.

## facings

The way each point of a mesh faces: the triangles round it, averaged.

## write_glb

Meshes as one `.glb` file's bytes: a mesh of one primitive a part, each
part's name kept. Empty when there is nothing to write.

The triangles, then the points, the ways they face, and their places on the skin.

## accessor_numbers

One accessor's numbers, so many to an item. Empty when it cannot be read
(numbers kept in another file, a kind this does not read, a view that runs
past its buffer).

A byte, two or four, with or without a sign, or a float: glTF's six kinds of number.

## read_gltf

A glTF's meshes as parts: the bytes of a `.glb`, or of a `.gltf` that
keeps its numbers inside itself. None when it is neither, or holds no
triangles this reads.

Numbers kept in a file beside this one are not gone after.
