# input

One frame of pointer and key input for the studio's interface.

A UiSource turns either the real mouse or a queue of scripted steps into a
UiInput. Scripted steps come from console commands (ui_move, ui_click,
ui_drag, ui_key, ui_type, ...), so a config file can drive the interface
exactly as a hand would, one step a frame, for validation runs.

## UiInput

What the pointer and keys did this frame. `keys` are the key names that
went down or repeated (engine/input/keys.jac's names); `text` is what was
typed.

## UiStep

One scripted step: move, down, up, double, wheel, key, type, shift, ctrl,
alt or idle.

## UiSource

Where the interface's input comes from. Once a step has been scripted the
real mouse is ignored for the rest of the run, so a validation run does not
depend on where the cursor happens to be.

## UiSource.press_time

The last press, for double clicks: seconds and place.

## UiSource.pending

Scripted steps not yet played.

## UiSource.read

This frame's input. `keys`, `text` and the modifiers are the real
keyboard's, used while nothing is scripted.

A third click starts over rather than doubling again.

## script_click

Queue a click at a point: move there, press, release.

## script_drag

Queue a drag from one point to another over `frames` frames.
