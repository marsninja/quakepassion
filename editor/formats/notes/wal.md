# wal

A Quake II wall texture's own facts. A WAL file begins with its name,
its size, where its four sizes of picture are, the name of the texture that
follows it in an animation, and three numbers a map compiler gives every
face that uses it unless the face says otherwise: its surface flags, its
contents and its value (how much light it sheds). Those are read here, and
written back into the file without touching its pictures.

## WalFacts

What a WAL says of itself.

## WalFacts.next_name

The texture shown after this one, when it is one of a chain.

## held_name

A name kept in so many bytes, up to its first nothing.

## SURFACE_FLAGS

What a surface flag's bit is called.

## wal_facts

Read a WAL's facts, or none when the bytes are too few to be one.

## wal_with

The file with other facts: its flags, contents, value and the texture
that follows it. Its name, size and pictures are as they were. Empty when
the bytes are not a WAL.

## flag_names

The names of the flags set in a number, in the order of their bits.

## flag_named

A number with a flag set or cleared by name; the number as it was when
the name is none of them.

## quake_frames

The frames of a Quake texture that is one of an animation: a name that
begins with + and a digit (or a letter from a to j, the frames shown while
its button is pressed) is followed by the others of its row that the names
given hold, in order. One name alone when it is not animated.
