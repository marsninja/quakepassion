# project

A project: a folder of one's own with a manifest at its top and, under it,
`scenes/` (a map file a scene), `prefabs/`, `textures/` (image files used as
materials) and whatever add-ons it lists. The manifest is text, a line a
fact, written the same way every time so that two versions of it compare
line by line:

    // A QuakePassion project.
    name "The keep"
    game passion
    start yard
    material blockout
    build quick
    bake 128
    scene hall
    scene yard
    addon classes/traps.txt
    recipe fine "ed_build full; ed_bake 128"
    link stone "/home/me/pictures/stone"
    list walls q1:e1m1/tech04_1 link:stone/rough.png

An add-on is a text file too: lines of entity classes, in the form the
studio's own table has them, after the word `class`.

## Project

What a project's manifest says.

## Project.start

The scene opened with the project, and the scenes it has.

## Project.material

What a new brush is made of, how levels are lit (full, quick or
flat) and how wide a bake's cells are (0 for no bake).

## Project.links

Folders of image files it uses where they lie, by a name of its
own for each, and lists of materials it keeps together by name.

## Project.other

Lines it did not understand, kept as they were.

## manifest_words

A line's words: apart at spaces, with what is in double quotes one word.

## manifest_word

A word as a manifest writes it: in quotes when it has a space or is empty.

## file_name

A name fit for a file: letters, digits, - and _ ("" when none are left).

## read_project

A bake by the brushes' own planes (editor/compile/bake.jac).

## addon_classes

The entity classes an add-on's text holds: each line after the word
`class`, as the studio's table has a class.

## addon_folders

The folders an add-on's text names beside its classes: a line `textures
<folder>` for image files to use as materials and `prefabs <folder>` for
prefabs, each a path from the add-on's own file. What it does not name is
not there.

A folder of the add-on's own: nothing above its file, and nothing from the root.

## addon_label

What an add-on's materials and prefabs are named under: its file's name
without what follows the last dot, in small letters, with anything but
letters, digits and underscores made an underscore.
