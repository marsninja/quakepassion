# needs

The files an entity's fields name: the sounds it plays and the models it
is drawn as, by the game's own rules for where they are kept. Whether an
archive holds them is for whoever has the archives to say.

## sound_file

The file a sound field names: Quake and Quake II keep sounds under
`sound/` and name them from there; Quake III names them from the top. A
name beginning with `*` is a player's own sound, kept with each model, and
names no one file.

## model_file

The file a model field names. `*3` is one of the level's own brush
models, and names no file.

## needed_files

The files an entity's fields name, as (field, file): its `noise` and
`music` as sounds (Quake III's music may name two, an opening and a loop),
its `model` and `model2` as models.

## missing_files

Those of the needed files that are not among a game's files (names are
matched whatever their case, as the games match them).

## held_names

A game's file names as a set to look names up in, whatever their case.

## names_file

Whether an entity's fields name a file: by the file its game would look
for, or by the very words of the field (a sound named `misc/talk.wav` is
found by that, and by `sound/misc/talk.wav`). Case does not matter.

## file_field

What kind of file a field names, by its key: "sound", "model", or ""
when it names none.

## field_choices

The values a field of that kind can take in a game, from the game's
files, as the field would name them: Quake and Quake II name a sound from
`sound/` on, Quake III from the top; a model is named whole. Sorted.

## material_spots

Where a material's picture is kept, as (game, file) in the order to try:
Quake II's as a WAL under `textures/`, Quake III's as a TGA or a JPEG by
its own name, an image file of the project's as ("file", its path under
the project's textures). Quake's are kept inside its levels, and a plain
name is nobody's: for those, none.
