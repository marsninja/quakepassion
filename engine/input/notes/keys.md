# keys

The keyboard and mouse buttons as a graph of keys (keys.c, cl_keys.c).

Each Key node is one of the originals' key numbers: its name as configs write
it (Key_KeynumToString), the raylib inputs that press it, whether it is down
and the command bound to it (Q3's qkey_t). The PollKeys walker turns this
frame's raylib state into key events; bindings are data the console's bind,
unbind, unbindall and bindlist commands edit, and that the game's default.cfg
and the user's configuration fill.

## Key

One key number: `inputs` are raylib key codes, mouse button numbers (for
MOUSE1-5) or the wheel direction (for MWHEELUP/MWHEELDOWN).

## KeyEvent

A key going down (or repeating while held) or up this frame.

## KEY_NAME_CODES

Key_StringToKeynum's names for the keys raylib reports: the originals' key
names (Q1 keynames[], Q3's keypad and COMMAND additions) with the raylib codes
that press each. Printable keys are named by their unshifted character.

## KEY_SPELLINGS

The key names that stand for a character a config cannot write bare.

## Keyboard.boot

Key_Init: one node per key the platform can press.

## Keyboard.key

Key_StringToKeynum: the key a config or the console names, or None.
Single characters name themselves (letters in lower case, as Q3); other
names match case-insensitively. With `make`, a character no key sends
(such as "~" or "+") still gets a key so it can hold a binding.

## Keyboard.any_down

Q2 anykeydown (CL_FinishMove's BUTTON_ANY): any key or button held.

## Keyboard.poll

This frame's key events and typed characters (Sys_SendKeyEvents).

## Keyboard.release_all

Key_ClearStates: forget which keys are down (and send the key up
commands for the button bindings they hold).

## Keyboard.keys_for

The keys whose binding is exactly `command` (M_FindKeysForCommand).

## Keyboard.set_binding

Bind `command` to the key named `word`; an empty command unbinds.

## Keyboard.binding_lines

Key_WriteBindings: an `unbindall` and a `bind` line for every bound key.

## Keyboard.command

bind, unbind, unbindall and bindlist (Key_Bind_f and friends).

## Keyboard.declare

Declare the key commands with the shell.

## key_canonical_name

The canonical spelling of a key name: one character as itself (letters
lower case, ";" as SEMICOLON), other names upper case.

## key_config_word

A key name as a config line writes it: quoted when it is a character the
command parser would take apart.

## PollKeys

Sys_SendKeyEvents: compare each key's raylib state with its last one. A
wheel notch is a press and release in the same frame, as the originals sent
K_MWHEELUP down and up together.

## BoundKeys

The bound keys in key order (every one, or those bound to `command`).

## key_event_commands

Key_Event's commands for a key: a binding of button commands (a leading
"+", Q3 allowing several joined by ";") gets the key's name appended so the
release can be matched, and its release sends the "-" forms; any other binding
runs once on the press.
