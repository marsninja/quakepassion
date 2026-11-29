# steps

Steps of a build beyond the studio's own. A recipe is a row of commands
kept under a name; a step for another program is a command line run over
the scene written out as a map; and what such a program says is read for
the entities and brushes it speaks of, so that they can be gone to. A built
level is also known by a mark made from what it was built of, so that the
same thing is not built twice.

## Place

Something a compiler spoke of: an entity and one of its brushes as the map
numbers them (the brush -1 when it named none), and the line it said.

## recipe_steps

The commands of a recipe: its words apart at each semicolon.

## step_line

A command line for another program with the scene's map put in: %map% is
the file's path (in quotes when it has a space in it), %dir% its folder and
%name% its name without the ending.

A path with a space in it goes in quotes, to stay one word.

## number_after

The whole number that follows a word in a line, past what punctuation
lies between ("entity 4", "Entity #4:", "brush=12"), or -1.

## place_of_line

Which entity and brush a line of a map's text lies in, by the numbered
comments the studio writes before each.

## places_named

The places a compiler's words speak of: every line that names an entity
by number, with the brush if it names one, and, given the map's own text,
every line that names a line of it.

As compilers name a place in a file: its name, a colon, the line.

## text_mark

A short mark that two texts share only if they are the same, as near as
makes no difference: two sums over the letters and the length.
