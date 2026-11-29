# districts

Curated district palettes; source formats retain independent namespaces.

Material indices are fixed whether or not assets are loaded: six districts of
five slots (floor, wall, ceiling, trim, accent), then liquids, set-piece
surfaces and emissive lamp colors. Headless generation uses the same indices.

What fills the slots is data: the table below, with whatever a file kept
beside the settings says in its place (`districts_path`). The file is text,
a line a fact:

    district 0 Stone Keep
    0 floor q1:e1m2/stone1_3
    4 accent q3:textures/gothic_wall/iron01_e

A line names a district (by number) and either its name or one of its slots
and the material there; districts and slots it does not speak of stay as the
table has them, and a material that cannot be found is passed over for the
table's own, so a file can never leave a level without a surface.

## DISTRICT_NAMES

District names double as the in-game briefing vocabulary.

## DISTRICT_TEXTURES

(source, map or directory, name) per district slot.

## DistrictTable

The districts as data: what each is called, and for each of its slots
where its material comes from (source, map or directory, name).

## district_table

The table as it is built in.

## material_word

A slot's material in one word, as the studio names materials:
`q1:e1m2/stone1_3`, `q2:e1u1/floor3_1`, `q3:textures/base_wall/concrete`.

## material_spec

Where a material named in one word comes from, or none when the word does
not name one (a Quake texture is named with its map: `q1:<map>/<name>`).

## table_text

The table as text: every district's name and every slot's material.

## table_from

A table with what a text says in place of what it had. Lines that say
nothing a table can hold are passed over.

## districts_path

Where the districts' table is kept when it is not the built-in one:
QP_DISTRICTS, else beside the studio's other edits (QP_OVERRIDES, else a
folder beside the settings).

## kept_table

The table levels are made with: the built-in one, with what the kept
file says in its place.

## district_names

What the districts are called, as the kept table has them.

## LAMP_RGB

Lamp colors: six district tints, then gold, silver, green, red and white
accents for objectives, teleporters, switches, guardians and extraction.

## editor_material_names

What a generated level's textures are called as materials an editor can
find again: a Quake texture goes by its name alone in the level
(`q1:stone1_3`) and by its map and name as a material (`q1:e1m2/stone1_3`).
The others are called the same in both.

## load_materials

What the table asks for is not there: the slot keeps its own.
