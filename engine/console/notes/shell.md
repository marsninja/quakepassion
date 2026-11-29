# shell

The command shell (cmd.c, cvar.c): the graph of names the console knows and
the command buffer that runs text through them.

A Shell node declares every cvar, command and alias. Subsystems register the
cvars and commands they own; the shell runs the ones it owns itself (set, seta,
toggle, reset, cvarlist, cmdlist, alias, echo, wait, vstr, cvar_restart,
clear) and hands the others back to their owner. Text reaches it through the
command buffer (Cbuf_AddText / Cbuf_InsertText), which splits lines on `;` and
newlines outside quotes and stops at `wait` until the next frame.

## Command

A command; `owner` names the subsystem that runs it ("shell" for the
shell's own).

## Alias

Cmd_Alias_f: a name standing for a line of commands.

## ConsoleLog

The console's text: printed lines, oldest first (con.text), capped like
the originals' fixed scrollback.

## FindName

Find the cvar, command or alias a word names.

## Roster

Every declared name, sorted by kind, whose name matches `pattern` (Q3
Com_Filter's `*` wildcard; empty matches all).

## Execute

Cmd_ExecuteString: walk to the node the first word names. A cvar is shown or
set (Cvar_Command), an alias's text runs next, and a command runs here when the
shell owns it or is handed back through `forwarded` for its owner.

## ResetCvars

Cvar_Restart_f: every cvar that is not read-only back to its default.

## Shell.boot

Declare the shell's own commands (Cmd_Init, Cvar_Init).

## Shell.register

Cvar_Get: declare an owner's cvar. A cvar of that name (or of one of its
aliases) that `set` made earlier gives up its value to it.

## Shell.command

Cmd_AddCommand.

## Shell.set_cvar

Cvar_Set2: set (or, unless it names something else, create) a cvar.

## Shell.cvar_command

Cvar_Command: show a cvar, or set it to the first argument.

## Shell.run_alias

Cmd_ExecuteString's ALIAS_LOOP_COUNT: a runaway alias stops.

## Shell.add_text

Cbuf_AddText: run `text` after what is already buffered.

## Shell.insert_text

Cbuf_InsertText: run `text` before what is already buffered.

## Shell.next_command

Cbuf_Execute's next command: the words of the next non-empty line, or
none when the buffer is empty or a `wait` holds the rest for next frame.

## Shell.run

Run one command; a command another subsystem owns is returned for it.

## Shell.execute_text

Run text now, handing back what other owners must run (for callers
without a dispatcher, such as tests and configs of shell commands).

## Shell.completions

Command and cvar names starting with `prefix` (with the other games'
names of the cvars), sorted.

## Shell.archive_lines

Cvar_WriteVariables: `seta` lines for every archived cvar.

## Shell.sorted_cvars

The cvars whose names match `pattern`, sorted by name.

## Shell.builtin

The shell's own commands.

## Shell.alias_command

Cmd_Alias_f.

## command_line_end

Where the first command of `text` ends: a newline, or a `;` outside quotes
and `//` comments (Cbuf_Execute).

## command_tokens

Cmd_TokenizeString: a command line's words. Blanks separate words, double
quotes keep one whole, and `//` and `/* */` comments are skipped.

## command_line_text

Cmd_StuffCmds_f: the command line's "+command args" runs as console
lines (`+map e1m2 +god` runs `map e1m2` then `god`).

## quote_command_word

A word as a config file writes it: quoted, as Key_WriteBindings and
Cvar_WriteVariables do (quotes inside cannot be kept).

## name_matches

Q3 Com_Filter: `*` matches any run of characters, `?` any one; otherwise
names match case-insensitively. An empty pattern matches everything; a pattern
without wildcards matches names containing it.
