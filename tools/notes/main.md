# main

QuakePassion's tools as one program, a command for each:

    neojac run tools -- <command> [argument...]
    neojac run tools -- help

A tool is a module of `tools/` whose `run_<command>` takes the arguments after
the command's name; what else it reads (its `QP_*` variables) is in its own
notes. A tool that fails exits with a status of its own.

## Command

A tool by the name it is run by, what it does in a line, and its function.

## usage

The commands, a line each.
