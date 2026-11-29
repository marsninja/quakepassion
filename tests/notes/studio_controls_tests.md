# studio_controls_tests

Run frames until the scripted steps are played, plus one to settle.

## combo_stage

A stage with a combo along its top.

## area_stage

A stage with a box for a passage: along its top, or `wide` across at its left.

## test a passage breaks at its line breaks and after the last space that fits

A word too long for a row is broken where the row ends.

## test a place in a passage is on the last row that begins at or before it

A row the words ran over the end of keeps all of them.

## test a combo takes what is typed when no row is lit

Nothing matches, so no list is held open.

## test the cursor of a passage goes up and down keeping how far across it was

Escape gives the change up.

## test a passage wraps to the width of its box, and a press elsewhere asks for it

The second row is under the first: a press there puts the cursor in it.

## test a row that begins a line has the line's number, and one that goes on with it has none

"ab cd" over two rows, then a line of its own.

## test a numbered box keeps its numbers to the left of where a press lands

The numbers take four small characters and a gap: the words begin after them.

A page up from the first rows ends at the passage's beginning.

## test a box that indents begins a new line as far in as the line it was begun from

A press past the end of the second line puts the cursor at its end.

From a line that is not set in, the new one is not either.
