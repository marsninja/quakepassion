# registry

What the studio knows about entity classes: which exist, whether they are
made of brushes, what each field means and what kind of value it takes, and
what the spawnflags' bits are called. The inspector and the class list are
built from this; a class it does not know is still editable field by field.

The table is text, a line a class:

    name | point or brush | games | what it is | fields | spawnflags

A field is `key:kind:default:choices`, with kinds n (number), t (text),
a (angle), v (three numbers), c (colour), l (the targetname it fires),
k (its own targetname) and o (one of `value=label;...`). Spawnflags are the
bits' names from 1 upward, an empty name for a bit not used.

## FieldInfo

One field of a class.

## FieldInfo.kind

"number", "text", "angle", "vector", "color", "link", "name", "choice" or "flags".

## FieldInfo.choices

For a choice: (value, label) pairs.

## ClassInfo

One entity class.

## COMMON_FIELDS

What a field means wherever it appears, when a class does not say.

## CLASS_TABLE

The rest of the classes the games' own levels use, with the fields those levels give them.

## CLASS_CACHE

The table, read once.

## read_field

A field from its `key:kind:default:rest` words. `rest` is help, or for a
choice the `value=label;...` list.

## common_field

What a field means when its class does not say (or is not known).

## read_class

A class from a line of the table, or none when the line is not one. A
line may stop after what the class is: its fields and spawnflags are then
none.

## ADDED_CLASSES

The classes added to the table by add-ons, by name.

## add_classes

Add classes to the table from lines in its form, as an add-on has them.
Answers the names taken: a class the studio has of its own is left as it
is, and one added before is replaced.

## drop_classes

Take classes an add-on added out of the table again.

## field_of

How a field of a class is edited: the class's own word on it, else what
the field means everywhere. `spawnflags` is flags when the class names its
bits.

## names_offered

The names a field of one kind could be given, from the fields of every
entity of a map: for a link, each name an entity is fired by; for a name,
each name some entity fires. In order, each once.

## class_names

The classes a game has ("" for every game), by name.

## class_family

The family a class belongs to: the word before its first underscore.

## flag_set

Whether a bit of a spawnflags value is set (bit 0 is the value 1).

## flag_put

A spawnflags value with a bit set or cleared ("" when none are left).
