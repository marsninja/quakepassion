# cvar

Console variables (cvar.c): named, typed settings that the subsystems owning
them register with the shell (Cvar_Get) and then read through the node they
hold, as the engines kept a `cvar_t *` to each of theirs.

A cvar keeps its text as typed and the number parsed from it (cvar_t string
and value). Registration gives it a kind that validates assignments (Q3's
Cvar_CheckRange): numbers are clamped to their bounds, integers truncated,
booleans held as 0 or 1. A cvar may answer to other games' names for the same
setting (`s_volume` for `volume`, `cg_fov` for `fov`), so each game's configs
and habits work while the engine keeps one value.

## CVAR_ARCHIVE

cvar_t flags (Q3 q_shared.h): ARCHIVE cvars are written to the user's
configuration, ROM ones only display, USER_CREATED ones were made by `set`
before any subsystem registered them.

## ConsoleName

What the console can name: a cvar, a command or an alias.

## ConsoleName.answers

Whether the console text `word` names this (case-insensitively).

## Cvar.postinit

Cvar_Get: a cvar holds its reset value from the start, before any
shell registers it (Shell.register may then adopt a value typed before
it existed).

## Cvar.assign

Cvar_Set: validate `value` for the kind and store it; True when the
value changed.

## Cvar.on

A boolean cvar's state (any non-zero value).

## Cvar.flag_letters

Q3 Cvar_List_f's flag column.

## cvar_number

atof: the number a cvar's text starts with (0 when it has none).

## cvar_number_text

A cvar number as the console shows it: integers without a decimal point,
other values without trailing zeros.
