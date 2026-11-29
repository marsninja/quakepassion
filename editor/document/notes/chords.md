# chords

The studio's own keys, held by the engine's binding system: a keyboard
of the engine's (its key nodes, its names for them and its walkers) for
each way Ctrl and Shift can be held, apart from every game's keyboard. A
chord is a key with `ctrl+` and `shift+` before it.

## CHORD_LAYERS

The four ways Ctrl and Shift are held, as a chord begins.

## chord_parts

A chord as how its modifiers are held and the word for its key: the
modifiers in either order, capitals ignored. No key when it names none.

## layer_of

The keyboard for a way the modifiers are held, made and given its keys
the first time it is asked for.

## bind_chord

Bind a chord to a command ("" lets it go). Answers the chord as it is
kept, or "" when its key is none the engine knows.

## chord_command

What a key runs with the modifiers held so ("" when nothing).

## bound_chords

Every chord that is bound and what it runs, in the order of the chords' words.
