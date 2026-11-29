# console

The drop-down console (console.c, keys.c Key_Console, cl_console.c).

It slides down over the top half of the view at scr_conspeed, drawn in each
game's own style: Quake's gfx/conback.lmp and Quake II's pics/conback.pcx
sliding down with the conchars text (Con_DrawConsole), Quake III's scrolling
"console" shader with its red rule and the bigchars sheet drawn as small
characters (Con_DrawSolidConsole). Without the game's art it falls back to a
plain panel. Typing edits one line with a cursor; Enter runs it, Tab completes
command and cvar names (listing them when several match, as Q3), Up and Down
walk the last 32 lines, PgUp, PgDn and the wheel scroll back.

## CONSOLE_COLORS

Q3's g_color_table for ^0 to ^7.

## Console.toggle

Con_ToggleConsole_f: drop the console or put it away, clearing the typed
line (Key_ClearTyping).

## Console.advance

SCR_RunConsole: slide toward half the screen (open) or away.

## Console.key

Key_Console: a key pressed while the console is down. Returns whether
the console used it (keys it does not use run their bindings).

Q3 Console_Key: ctrl-L clears the console text.

## Console.type_text

Printable characters typed this frame. The console key's own
characters open and close it and are not typed (consolekeys['`']).

## Console.submit

Enter: print the line, remember it and run it.

Q3 lets console lines start with a slash or backslash.

## Console.complete

Tab (Q3 Field_CompleteCommand): complete the command or cvar name being
typed (or the cvar after set, seta, reset, toggle and vstr); several
matches are listed and the line grows to what they share.

## Console.draw

Draw the console `frac` of the way down a `width` by `height` screen, in
the style of `game` when its art is loaded.

The text keeps about 80 columns: 8-pixel cells scaled by the width
(Q3's small characters are twice as tall).

Con_DrawSolidConsole: the scrolling console shader, a red rule.

Stage 1 replaces what is below (blendFunc GL_ONE GL_ZERO:
added onto black), stage 2 adds (blendFunc add); both
scale 2 1 and scroll.

Draw_ConsoleBackground: the whole picture slides down.

Con_DrawInput: "]" and the line, scrolled to keep the cursor shown.

## Console.draw_plain

The console without the game's art: a dark panel and the default font.

## console_rows

The log's lines wrapped at `columns` (Con_Linefeed's line width).

## console_visible

Text without Q3 colour escapes (^0 to ^9).

## console_cut

Where to cut `text` so `columns` visible characters stay on the row.

## console_text

A console row in the character sheet; Q3 rows change colour at ^N.
