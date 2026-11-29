# input

Input sampling. The only place (with keys.jac) that reads raylib input state;
everything downstream consumes an Intent.

Keys and mouse buttons run the commands bound to them (keys.jac). The input
layer owns the button commands (+forward, +attack, ...) and the one-shot ones
that ride in the move (impulse, weapon, weapnext, invuse, centerview, ...),
and each frame turns the buttons, the mouse and the input cvars into an Intent
as CL_BaseMove, CL_AdjustAngles and IN_MouseMove built a usercmd.

Mouse-look follows the raylib_shooter's battle-tested pattern for quirky
platforms (WSLg especially): the cursor starts free and is captured on a
click; deltas come from absolute position diffs with a warmup period and a
spike clamp, not GetMouseDelta.

Native pathway: raylib bound through the C-FFI by logical name from the
staged sibling library (see renderer.jac for the linking note).

Function bodies live in impl/input.impl.jac.

Implementations for the input module: mouse-capture lifecycle, the buttons
and the per-frame usercmd. Declarations (and the raylib import) live in
input.jac.

## Intent

One frame's usercmd: movement as fractions of the running speed (1.0 runs,
0.5 walks), view turns in radians, and this frame's one-shot requests.

## Button

kbutton_t: a button held by up to two keys (`holders`, by key name; "" for
the console), with the frame's state bits: 1 down, 2 went down, 4 went up.

## Button.press

KeyDown.

a repeating key

"Three keys down for a button!"

still down

## Button.release

KeyUp.

Typed at the console: let go whatever holds it.

up without a matching down (a key held through a menu)

## Button.fraction

CL_KeyState: how much of the frame the button was down (0.25 pressed and
released, 0.5 pressed, 0.75 released and pressed again, 1.0 held).

## Button.active

Down now or pressed at some point this frame (`state & 3`).

## ReadButtons

Read every button's state for this frame's move (CL_KeyState, `state & 1`,
`state & 3`) and clear its frame impulses.

## ReleaseButtons

Let go of every button.

## InputCvars

The cvars the input layer owns (cl_input.c, in_win.c).

## BUTTON_NAMES

The buttons the binds press (CL_InitInput's in_* kbuttons; Q3's +scores and
+button2).

## Controls

The input layer: its buttons, its cvars and the one-shot requests the
commands leave for the next move.

## Controls.declare

Create the buttons and declare the input commands and cvars.

## Controls.command

Run one of the input layer's commands.

Q1 weapons.qc ImpulseCommands: 1-8 choose a weapon, 10 and 12
cycle; the others go to the game (9 and 255 are its cheats).

## Controls.sample

This frame's Intent from the buttons, the mouse and the pending
requests; the frame's impulses and requests are then cleared.

CL_AdjustAngles (Quake's pitch grows looking down; ours looking up).

CL_BaseMove, with Q2/Q3's cl_run: the speed key walks while it is set.

IN_MouseMove: sensitivity scales the motion; the mouse turns, looks and
(with +strafe, or without mouse look) moves.

Q2 and Q3 jump with +moveup; +jump works in every game.

## Controls.full_move_speed

Units a second of a full (run speed) move command: cl_forwardspeed
times cl_movespeedkey. Intent.move is a fraction of it.

## Controls.release_all

Let go of every button.

## mouse_motion

The captured mouse's movement since the last frame, in pixels.
