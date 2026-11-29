# controls

More of the toolkit's controls: a field that offers a list of choices and
narrows it to what is typed, and a box for a passage of several lines.

## ComboList

The list a combo holds open under itself. Clicking a row asks for
`command` followed by that row.

## ComboList.most

How many rows show at once.

## ComboList.fit

Sit under a field, or over it where the window leaves no room below.

## ComboList.step

Light the row `count` rows on, stopping at the ends.

## ComboList.draw

How far down the list this window of it is.

## ComboList.track

Called every frame while open: a pointer that moves lights the row
it is over.

## Combo

A field that offers `choices` in a list under itself. Typing narrows the
list to what matches; the arrows walk it and Enter takes the lit row. What
is typed need not be a choice: Enter with no row lit asks for it as it
stands, like a plain field.

## Combo.typed

Whether the words have changed since the field took the keyboard:
until they do the whole list is offered.

## Combo.listed

The list, while it is open.

## Combo.list_choices

Open the list on what matches, or shut it when nothing does.

## Combo.on

The press is on the list, which asks for its own row: what
was typed to find it is let go.

## Combo.key

The first Escape puts the list away; the next leaves the field.

## TextArea

A box for a passage of several lines, wrapped to its width. Enter begins
a new line; Ctrl+Enter, Tab or a press elsewhere asks for `command` followed
by the passage as one line, its line breaks written as a backslash and an n
(the way a map's field holds them). Escape gives the change up. With
`numbered` every line has its number beside it.

## TextArea.rows

How many rows tall it asks to be.

## TextArea.indents

Whether a new line begins as far in as the line it was begun from.

## TextArea.top

The first row on show.

## TextArea.starts

Where each row begins, and the words and width that was worked
out for.

## TextArea.aim

How far across the cursor keeps to while it goes up and down.

## TextArea.show

Show `text` as the committed value (no command is asked for).

## TextArea.gutter

How much of its left the line numbers take.

## TextArea.words_left

Where the words begin, across the screen.

## TextArea.rows_seen

How many rows show at once.

## TextArea.lay

Break the words into rows for the width there is. Answers the words.

Twice less once: how far one more of it moves the next on.

## TextArea.place_across

The place in `row` nearest a distance across it.

## TextArea.place_at

The place in the passage nearest a point on the screen.

## TextArea.follow

Keep the cursor's row on show.

## TextArea.draw

The numbers of the lines, each beside the row that begins it.

The selection runs on past this row's end.

How far down the passage this window of it is.

## TextArea.climb

Move the cursor a row up or down, keeping how far across it is.

## TextArea.key

Other chords belong to the studio.

A row the words ran over the end of ends before its last
space, so that the cursor stays on it.

Typed characters arrive as text; their key events stop here so they
are not taken for shortcuts.

## DockGrip

A bar at the top of a panel that docks it where it is dragged: let go
near the window's left or right edge, the panel docks on that side; let go
in between, it floats there. It asks for `ed_dock <panel> at <x> <y>`
with where it was let go, and while it is dragged says where the pointer is
for the one who shows where it will land.

## DockGrip.heading

As tall as a panel's header, standing in for it.

## DockGrip.draw

Three rows of dots: a thing to take hold of.

## dock_place

Where a panel let go at `x` of a window `width` wide docks: on the left
or the right within a fifth of the window's width of that edge, else it
floats.
