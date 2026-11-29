# ui_tests

Run frames until the scripted steps are played, plus one to settle.

## test a box gives fixed children their length and shares the rest among the growing

800 - 20 padding - 10 gaps - 100 fixed = 670, shared 1:3 with the
remainder going to the last.

## test a column stacks its children and nested boxes ask for what they hold

A row of labels is one row tall plus its padding.

## test keys no field takes are left for the studio's shortcuts

The field edits with Delete and swallows the typed letter; F5 passes.

## test a scroll window moves its child and clips it

The row scrolled out of view cannot be clicked through the window's edge.

## test a menu opens as a layer, runs its command and closes

Quit is the third line: 4 padding, a 22 row, a 7 rule.

Moving across the bar with a menu open switches menus; a disabled
item does nothing; a press outside closes the menu.

## test a fixed size counts along the parent's axis only

The label is 96 wide and the row one row tall, not 96 tall.

## test a gallery lays tiles across, draws the kept pictures and picks by click

(400 - 10 - 6) // 78 tiles across.

The wheel scrolls a row at a time, no further than the last row.

## test a graph view picks a box by a click, links two by a drag and slides its sheet

A drag from the button to the light asks for a link between them.

A click on the sheet picks nothing; a drag on it slides the boxes.

## test a dropdown opens its list under it and a choice runs that label's command

The third line of the list.

## test a picture is shown as large as fits, in proportion

A square image in a wide space: as tall as the space, in its middle.

## test a palette finds commands by what is typed and runs the one that is lit

The arrows move the light; words after the command are run as typed.

Escape closes it and runs nothing.

## test a slider's knob follows a drag and its number goes out when it is let go

The bar runs from 6 to 294: its middle is fifty, on a step of ten.

Dragged past the end it stops there; let go where it was taken, it says nothing.

## test a spinner is scrubbed by a drag and stepped by the wheel

Forty pixels to the right: ten steps.

Back past its lowest it stops there.

## test a vector field changes the number whose cell is dragged, and sends all three

The third cell: twenty pixels are five steps of eight.

## test colour bars mix a colour from three shares

Halfway along the green bar.

The blue bar, to nothing.

## test a tile or a row pressed and dragged away is dropped on the widget it is let go over

A tile dragged into the view: picked as a press picks it, and dropped where the button comes up.

A row of the tree likewise; a heading is not something to carry.

A click that goes nowhere drops nothing, and neither does a drag let go where it began.

While it is carried its name is drawn beside the pointer.

## test a menu too long for the window goes on in columns, and one that fits is as it was

Five items fit: one column where it was asked for.

Twelve fit the window though not under the point: moved up, still one column.

Forty do not fit the window at all: columns under the point, each as long as there is room for.

The first item of the second column is at the top of that column; a click there runs it.

Near the right edge it is moved left so that every column shows.
