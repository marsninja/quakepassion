# scripting

A project's scripts: Jac walkers that the studio runs outside itself.

The studio is one native program and cannot take new code in. A script is
run by the jac toolchain in a process of its own, on a copy of the level
made into a graph (editor/userland/qp.jac: a Level that holds Things, with
Fires edges between them), and all it can do to the studio is ask: a line
for each thing asked, of a few kinds the studio knows. What is here writes
the level for a script, writes the few lines that start one, and reads back
what it asked, what the compiler said of it, and what it declares.

## ASK_KINDS

The kinds of thing a script may ask: set a field, fire an entity, pick
one, say something, add an entity. A line of any other kind is not read.

## json_word

Text as a word of JSON: in quotation marks, with what would break it written out.

## scene_json

A level as a script is given it: its name and game, what is happening
(`run` when asked for by hand, `fired` when its entity fires in a played
game), words handed to it, the number of the entity it is attached to
(below zero for the level itself), and every entity by its number with
its fields.

## launcher_text

The few lines that run a walker of a script: read the level, set the
walker down on what it is attached to (or on the level), write what it
asked. `module` is the script's file without its ending.

## asked_words

The words of a line a script asked: its kind bare, the rest as words of JSON.

## read_asked

What a script asked for, a list of words each, in order: only the kinds
the studio knows, and only when they have the words that kind needs.

## script_walkers

The walkers a script declares, by name, in its order.

## script_classes

The entity classes a script declares: every `node` that derives from
Thing, as a line of the studio's class table. Its fields are what it
`has`, numbers and text told apart, with what each begins as; what the
node says of itself in a doc string before it is the class's help.

What it has: up to the brace that closes it.

## said_faults

What the compiler, or a script as it ran, said was wrong: each fault by
the line of `file_name` it is at (0 when it names none) and its words.

## starter_script

A script to begin from: one walker that says what it stands on.

## library_text

The library the scripts import, as its file.
