# workbench

A mode that takes the window from the game: the studio.

The engine knows only this interface. The editor package implements it and
main.jac attaches it to the App, so engine/ never imports editor/. While a
workbench is active the simulation stands still: the host hands it the
frame's keys, draws the level from each camera it asks for, and lets it draw
over the result.

## SceneView

One camera's view of the level, drawn into a rectangle of the window
(screen units). A positive `span` makes the view orthographic, that many
world units across the rectangle's height.

## SceneView.everything

Draw every surface, ignoring the PVS (a camera outside the level
sees nothing otherwise).

## SceneView.wire

Draw the level as the edges of its triangles, or not at all (the
workbench then draws what it wants of it).

## SceneView.over

It lies over views drawn before it: what they drew in its
rectangle, and how deep, is cleared first.

## SceneView.near

An orthographic view held to a band of depth: what the level draws
lies between `near` and `far` along the line of sight from the eye
(both nothing for every depth). The workbench's own drawing is not cut.

## Workbench

The methods are abstract so that a workbench in another module is reached
through the base: a class nothing in its own module derives from or declares
abstract is laid out without a vtable, and calls on it bind to its own
bodies.

## Workbench.holding

A game being played from the workbench is held still: its time
moves only by the ticks still owed to it.

## Workbench.declare

Declare the workbench's commands and cvars. Its commands are owned by
"studio", and come back through `command`.

## Workbench.command

Run one of the workbench's commands.

## Workbench.frame

One frame while active: the keys that went down or repeated, the text
typed, and the modifiers held.

## Workbench.played

One frame of a game while the workbench is not active: the game time
that frame moves by. For watching a game played from the workbench.

## Workbench.views

The cameras to draw the level from this frame.

## Workbench.draw_scene

Draw into a view's scene, inside its 3D mode.

## Workbench.draw

Draw over the finished views, in screen units.

## Workbench.draw_over_game

Draw over a game being played while the workbench is not active, in
screen units, before the console and the menu (what is watched as it
runs: a graph of what fires, say).

## Workbench.build_level

A level's data when the workbench is where it comes from (a scene
being edited), built afresh for each load; none for a level the game
loads from its own files.

## NoWorkbench

No workbench: what an App has until one is attached.
