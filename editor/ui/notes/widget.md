# widget

The studio's interface is a graph.

A Stage holds layers; each layer is a tree of Widget nodes joined by Child
edges. Every frame three walkers travel it: Arrange lays the widgets out,
Paint draws them depth first, and Pick finds the widget under the pointer.
Input reaches a widget on a Deliver walker that climbs the Child edges
backwards until some widget takes the event.

Widgets ask for things by emitting console commands on the Stage, so anything
a click can do can also be typed, bound to a key or scripted.

## UiEvent

Something that happened to a widget: press, release, click, double, drag,
wheel, key, text, focus or blur. Positions are screen units.

## Widget.clip

The part of the area its parents leave visible.

## Widget.size

Length along the parent's axis: `size` when set, else what wanted()
answers; `grow` shares out what the fixed widgets leave over.

## Widget.along

Whether that axis runs across (kept by adopt and Arrange).

## Widget.hint

Shown in the hint bar while the pointer is over the widget.

## Widget.modal

As a layer: `modal` keeps the pointer from the layers beneath, and a
`transient` layer closes when a press lands outside it.

## Widget.lays_across

Whether children are laid out side by side.

## Widget.fixed

The fixed length asked for along an axis: `size` on the parent's
axis, nothing on the other.

## Widget.clear

Let every child go.

## Widget.find

The first widget named `name` in this subtree.

## Widget.wanted

The length this widget asks for: its width when `across`, else its
height.

## Widget.place

Give every child its area.

## Widget.draw_over

Draw over the children.

## Widget.on

Take an event. True stops it climbing to the parent.

## Widget.track

Follow the pointer between events (which row it is over): called
each frame by whoever owns the widget.

## Widget.solid

Whether the pointer lands on this widget rather than passing through.

## Widget.focusable

Whether a press gives this widget the keyboard.

## Widget.tabbed

Whether Tab stops at this widget on its way round those that take
the keyboard.

## Widget.flies

Whether its hint is shown beside the pointer when the pointer rests
on it (a surface that is worked on says no).

## Widget.asks

The command this widget asks for, when it asks for one: what help
is looked up by.

## Arrange

Lay a tree out: each widget places its children, which are clipped to what
is visible of their parent.

## Paint

Draw a tree depth first, so children cover their parent and later siblings
cover earlier ones. A widget draws again as the walker leaves it, over its
children.

## Pick

Find the solid widget drawn last under a point: the walk follows the paint
order, so the last one it meets is the one on top.

## Deliver

Carry an event up from a widget through its parents until one takes it.

## Focusables

Gathers the widgets Tab goes round, in the order they are laid out.
What is not shown is passed over with everything in it.

## Stage

The interface: its layers from the bottom up, where the pointer is, which
widget holds the pointer or the keyboard, and the commands widgets asked for
this frame.

## Stage.loose_keys

Keys and text no widget took: the studio's shortcuts.

## Stage.offered

Something a widget offers to be dragged elsewhere: what it is (as
a command's words), what to call it while it is carried, where
the pointer was pressed, and whether it has been dragged far
enough to be carried.

## Stage.rested

How long the pointer has rested where it is, and whether a hint
is shown beside it once it has rested a while.

## Stage.next_focus

Give the keyboard to the next widget that takes it after the one
that has it (the one before, going `back`), round again at the end.
False when there is no other.

## Stage.flyover

The hint to show beside the pointer now: that of the widget it has
rested on a while, when hints fly and nothing is held or carried.

## Stage.offer

Offer what was just pressed to be dragged to another widget. It is
carried once the pointer has gone a little way with the button down,
and dropped (a "drop" event, its text what was offered) on the widget
under the pointer when the button is let go.

## Stage.open

Add a layer above the others.

## Stage.close

Forget pointers into the layer that left.

## Stage.dismiss

Close every transient layer (menus, lists).

## Stage.emit

Ask for a console command.

## Stage.focus_on

Give the keyboard to a widget, or to none.

## Stage.hint

The hint of the widget under the pointer, or of the nearest parent
that has one.

## Stage.pick

The solid widget under a point, looking through the layers from the
top; a modal layer hides the ones beneath it.

## Stage.frame

Run a frame: lay the layers out and route the frame's input.

A press outside the transient layers closes them.

Dragged far enough to be meant: it is carried now.

Carried and let go within the widget it came from:
a row put on another row of its own list.

What was carried is dropped on what is under the pointer.

The button came up somewhere this did not see.

On to the next field, or back to the one before.

## Stage.paint

Draw every layer, bottom first. Answers how many widgets drew.

What is being carried, beside the pointer.

The hint of what the pointer rests on, beside it and inside the window.
