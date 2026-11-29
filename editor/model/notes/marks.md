# marks

The model editor's marks and handles, with nothing drawn: the lines a
mark on a point is made of, in each of the ways it may be drawn; where the
three handles of what is picked stand; and what is left of a drag when the
model's axes are locked or one handle is pulled.

## MARK_STYLES

The ways a mark may be drawn.

## mark_lines

The lines of a mark at a point, reaching so far from it: a cross along
the three axes, the edges of a box about it, or of a diamond with a corner
on each axis. A style that is none of them is a cross.

Each corner to the four that are not across from it.

## picks_middle

The middle of the picked points (the origin when none is picked).

## handle_tips

Where the three handles stand: so far from the middle along x, y and z.

## drag_along

A drag as one handle takes it: only what of it runs along that handle's
axis (0 x, 1 y, 2 z; any other axis leaves it whole).

## drag_kept

A drag with some axes locked: `locked` names them ("x", "yz", ...), and
nothing moves along a locked axis.

## locked_axes

The axes a word locks, in order and each once: "zx" is "xz", and a word
of anything else ("off", "none") locks nothing.

## tints_carried

The colours a part's points carry once a tool has remade them: a point
that is where it was keeps its own, and one the tool made, or moved up the
list, takes the colour of the nearest point there was. `tints` has one
colour a point (below zero for a point with none), or nothing when the part
has no colours, and then it still has none.

## tint_word

A colour as six letters of sixteen ("ff8800"), or "none" below zero.

## word_tint

The colour such a word names (with or without a # before it): below zero
when it names none.

## face_light

How bright a face is drawn when the model is drawn solid: lit from above
and a little to one side, and never dark, so that a face turned away from
the light can still be made out. From 0.35 to 1.
