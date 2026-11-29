# readout

The developer's readout: what the figures the system gives are, in the
words the status bar shows.

## resident_megabytes

The megabytes `ps -o rss=` says a program holds in memory: it answers in
kilobytes, with spaces about the figure (0.0 when it said nothing that is a
number).

## memory_words

A count of megabytes as the readout shows it: whole megabytes, and from
a thousand of them gigabytes to one place. Nothing when it is not known.

## flash_level

How brightly something that fired is shown: 1 as it fires, falling to
nothing over `span` seconds; 0 for what has not fired (`last` below zero).

## graph_places

Where the boxes of a graph laid out in columns go in a panel: [x, y] of
each box from the panel's corner, `wide` and `tall` a box with `gap`
between, and the panel's own [width, height] last.

## JOURNAL_MARK

What the journal of a scene's edits keeps on disk beside its autosave:
the state the scene was left in by each of its latest steps, each under
the step's name. A step's block begins with a line of its own:
`//@step <name>`, and what follows, to the next, is the map.

## read_journal

The steps such a text holds, in order: [name, map text] each.
