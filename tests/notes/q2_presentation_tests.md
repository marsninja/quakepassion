# q2_presentation_tests

Quake II's 2D screens: the help computer's layout program, the inventory
list with its hotkeys and selection, the help computer's beeps and the
status bar's damage flashes.

## test the help computer layout follows p_hud.c HelpComputer

A quote in a message cannot end its string early.

## test the Q2 inventory lists carried items in itemlist order

CL_DrawInventory searches the bindings for "use <item>", whatever the
case, and shows the lowest-numbered key.

Nothing bound: an empty column, not Quake II's defaults.

## test invnext and invprev step through every usable item, weapons included

SelectNextItem: itemlist order, skipping armor, ammo and keys (no use).

SelectPrevItem walks it backwards, wrapping at the top.

From no selection (-1) the scan starts at either end.

ValidateSelectedItem keeps what is carried and moves on from what is spent.

## test the help computer beeps on three frames that are multiples of 64

Use_Target_Help at 10.0 s (frame 100): no sound of its own.

G_SetClientSound beeps when !(level.framenum & 63): frames 128, 192, 256.

Three in all; the icon keeps blinking until the computer is read.

News that arrives on such a frame beeps with it.

Read: no more.

## test the help computer's objectives outlast the level and its saves

game.helpmessage1/2 go on into the next level of the game.

WriteGame keeps them; loading puts them back.
