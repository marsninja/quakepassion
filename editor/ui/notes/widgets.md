# widgets

The studio's controls: boxes that lay their children out in a row or a
column, and the labels, buttons, fields, lists, menus and splitters inside
them. Each is a Widget node; see widget.jac for how they are laid out, drawn
and fed input.

## Box

Children side by side (`across`) or stacked, each as long as it asks for;
the ones that `grow` share what is left.

## Box.fill

Theme colours by name: "" draws nothing.

## theme_ink

A theme colour by name.

## Spacer

Empty room: a fixed gap, or a spring when it grows.

## Header

A panel's title strip.

## PushButton

A button that asks for a console command. `lit` draws it switched on, and
`bold` in the accent colour; `glyph` draws a play, pause, stop or step mark
before the text.

## PushButton.draw

A button of its mark alone has it in the middle.

## draw_glyph

A small mark drawn in a square: play, pause, stop, step, down (a menu's
arrow), right and open (a tree's arrows), left, up, check, cross, plus,
minus, dots (more to choose from) and goto (an arrow to what is meant).

## Check

A check box with its label. Clicking asks for `command` followed by 1 or
0.

## TextField

A line of editable text. Enter (or leaving the field) asks for `command`
followed by the quoted text; Escape puts the old text back. A `live` field
also asks on every change, for searches and filters.

## TextField.cursor

Where the cursor is, where the selection began, and how far the
text has scrolled, in characters and screen units.

## TextField.show

Show `text` as the committed value (no command is asked for).

## TextField.draw

The cursor blinks on the interface's clock.

## TextField.index_at

The character boundary nearest a screen x.

## TextField.follow

Keep the cursor inside the field.

## TextField.key

Other chords belong to the studio.

Typed characters arrive as text; their key events stop here so they
are not taken for shortcuts.

## Scroll

A window onto one taller child, scrolled by the wheel or its bar.

## Splitter

A bar between two widgets of a box that drags the length of `target`:
the widget before it when `after` is false, else the one after it.

## Sash

A bar between two widgets of a box that share its room. Dragged, it asks
for `command` with how far along the box the pointer is, in hundredths of
the box's length: the owner shares the room out by that.

## TreeRow

One row of a tree: `key` is what its commands name.

## TreeRow.branch

Whether it has children, and whether they are showing.

## TreeRow.note

Dim text at the right edge, and the tone of the row's text.

## TreeRow.fixed

A row that stays where it is: it is not offered to be dragged.

## TreeRow.carried

A row that opens and shuts and is a thing all the same: it is
offered to be dragged though its list does not carry headings.

## TreeView

A scrolling list of rows, indented as a tree. The rows are data the owner
replaces; only the visible ones are drawn, so a level's thousand entities cost
no more than a screenful. A click asks for `pick` and the row's key (with
"add" when Ctrl or Shift is held), a click on a branch's arrow for `toggle`,
and a double click for `open`.

## TreeView.drag

When set, a row that is not a heading is offered when pressed, to
be dragged elsewhere, as this word and the row's key.

## TreeView.drop

When set, something dragged and let go on this list asks for this
word with the key of the row it was let go on (empty when on
none) and what was carried.

## TreeView.carry_branches

Whether headings are offered to be dragged as other rows are.

## TreeView.pending

A heading pressed where headings are carried: what a click on it
asks for is kept until the button comes up without a drag.

## TreeView.reveal

Scroll so a row shows.

## TreeView.on

Opened by the click it becomes, not by the press: it may be carried away instead.

A row that is a thing, not a heading, can be dragged elsewhere.

## TreeView.track

Called every frame by the owner: which row the pointer is over.

## Tile

One picture of a gallery: `key` is what its command names and the image
the canvas keeps under that name.

## Gallery

A scrolling wall of pictures with their names under them, as many across
as fit. A click asks for `pick` and the tile's key.

## Gallery.drag

When set, a tile pressed is offered to be dragged elsewhere, as
this word and the tile's key.

## Gallery.pitch

A tile's height with its name and the gap under it.

## Gallery.reveal

Scroll so a tile shows.

## Gallery.track

Called every frame by the owner: which tile the pointer is over.

## Tabs

Pages behind a strip of titles; one page shows at a time.

## MenuItem

One line of a menu: a command with its shortcut text, or a rule.

## MenuPopup

A list of commands that opens as a layer and closes on a choice.

## MenuPopup.starts

A menu too long for the window goes on in further columns: the
item each column begins with, and how wide each column is.

## MenuPopup.line_width

How wide an item needs the popup to be.

## MenuPopup.open_at

Size the popup to its items and put its corner at a point, kept on
the screen. One too long for the window is laid out in columns under
that point, each as long as the window leaves room for.

## MenuPopup.column

A column's items (first, one past the last) and where it begins across.

## MenuPopup.track

Called every frame while open: which item the pointer is over.

## MenuBar

The strip of menu titles along the top of the window.

## MenuBar.track

Called every frame: follow the pointer across titles while a menu is
open, and notice when the menu closed itself.

## ViewArea

The part of the window a scene shows through. It keeps the events that
reached it for the studio to read each frame.

## ViewArea.plain

Whether it shows that it has the keyboard (a view inside a
floating window does not: another window may lie over it).

## ViewArea.on

Keys are the studio's shortcuts whether or not the view has the
keyboard: they pass on.

## GraphNode

One box of a graph view: `key` is what its commands name; `column` and
`row` say where it stands.

## GraphLink

An arrow of a graph view, from one box's key to another's.

## GraphView

Boxes in columns joined by arrows, on a sheet that slides under a drag on
its background and under the wheel. A click on a box asks for `pick` and its
key (a click on the sheet for `pick` alone), a double click for `open`, and
a drag from one box to another for `link` with both keys.

## GraphView.empty

What the sheet says when it has no boxes.

## GraphView.pulling

The box an arrow is being pulled from, and where the pointer is.

## GraphView.reveal

Slide the sheet so a box shows.

## GraphView.track

Called every frame by the owner: which box the pointer is over.

## Dropdown

One value from a list: it shows the chosen label, and a click opens the
list under it. Choosing a label asks for the command beside it.

## Swatch

A patch of one colour: red, green and blue as parts of one.

## Picture

A kept image shown as large as fits, in proportion, on a dark ground.

## Picture.draw

Small images are shown larger by whole steps, so their texels stay square.

## PaletteEntry

One thing a palette can run: the words that run it, how it is used, and
what it does.

## palette_score

How well typed letters find an entry: 4 when its command begins with
them, 3 when it holds them, 2 when its description does, 1 when the letters
appear in the command in that order, 0 when they do not find it.

## Palette

A line to type into with the commands that match it listed beneath, best
first. Enter runs the one that is lit, or what was typed when it has words
after the command; the arrows move the light; Escape closes it. It opens as
a layer over the middle of the window and takes the keyboard.

## Palette.prompt

What the empty field says; and whether this is a list to choose
one thing from (each entry shown by its `usage`, and Enter always
takes the lit one) and not a line to type a command on.

## Palette.matches

The entries the typed letters find, best first.

## Palette.on

Take the lit command's name, ready for its words.

## number_words

A number as a control shows and sends it: whole when it is whole.

## Slider

A number chosen by dragging a knob along a bar, between `low` and `high`
in steps of `step` (any value when it is zero). The command goes out, with
the number after it, when the knob is let go.

## Slider.taken

What it had when the knob was taken, to tell whether it changed.

## Slider.fraction

How far along the bar the knob is, from 0 to 1.

## Slider.follow

Put the knob under a point of the window.

## Spinner

A number shown in a field and changed by dragging across it (a step a
few pixels, ten with Shift) or by the wheel. The command goes out, with the
number after it, when the drag ends or the wheel turns.

## Spinner.from_x

Where the drag began, and what the number was then.

## Spinner.on

A step every four pixels the pointer has gone from where it began.

## Radio

One of several, side by side: a click on another makes it the one, and
runs that one's command.

## Radio.part_at

Which label a point of the window is on, or -1.

## VectorField

Three numbers side by side, each changed by dragging across its own
cell; the command goes out with all three, as one word, when a drag ends.

## VectorField.part

Which cell a drag is in, where it began and what that number was.

## ColourBars

A colour mixed from three bars, red, green and blue, each dragged along;
its patch shows the mix. The command goes out with the three shares (0 to
1), as one word, when a drag ends.

## ColourBars.bar

The bar a row of the window is on, and the area of bar `index`.

## Floater

A window that floats over the rest as a layer of its own, with one widget
inside it. It is dragged by the bar along its top, sized by the corner at
its bottom right, and its cross asks for `command`. What is inside is left
unpainted, for a view to show through.

## Floater.note

What it says along its bottom edge, beside the corner.

## Floater.bounds

Where it may go: the whole stage, unless this has a size.

## Floater.covered

What lies over it (other windows that float above): it paints
nothing there, having left its inside unpainted for them too.

## Floater.taken

What a press took hold of: "move", "size" or "".

## Floater.cross

The cross at the end of the bar.

## Floater.corner

The corner it is sized by.

## Floater.inside

Where the widget inside goes: under the bar, over the foot.

## Floater.settle

Keep it where it may go (on the stage, or within its bounds), and no
smaller than it may be.

Nothing is laid out yet to keep it within: it stays as it was put.
