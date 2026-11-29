# passage

Working text out for the toolkit, with nothing drawn: where a passage of
several lines breaks to fit a width, which row a place in it falls on, how
a passage is written as the one line a map's field holds, and which of a
list of choices what was typed asks for.

## row_starts

Where each row of a passage begins. A new row follows every line break,
and wherever the words would run past `room`: after the last space that
fits, or inside a word that is too long by itself. `widths` says how wide
each character draws.

The place after the last space of the row being filled.

## row_of

The row a place in the passage is on.

## row_span

Where a row begins and where its words end: before its line break, when
it ends in one.

## row_line

The number of the line a row begins, counting from one, or 0 for a row
that goes on with the line the row above it began.

## passage_line

A passage as the one line a map's field holds: its line breaks written
as a backslash and an n, the way the games read them.

## passage_of

The passage such a line holds.

## combo_matches

The choices what was typed asks for: those that begin with it first, then
those that hold it elsewhere, each in the order given and capitals ignored.
Nothing typed asks for them all.

## list_first

Which row of a list should be shown first so that row `lit` is among the
`most` rows on show, moving as little as it can from `first`.
