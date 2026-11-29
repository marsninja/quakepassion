# scripts

A project's scripts: Jac walkers written beside the project and run by
the jac toolchain in a process of their own, on the level as a graph (see
editor/document/scripting.jac and editor/userland/qp.jac). A script is
edited in a box with what the compiler says of it beside, attached to
entities, run by hand on the level or the selection, and run when the
entity it is attached to fires in a game played from the studio. All a
script can do is ask: set a field, fire, pick, say, add an entity.

## ScriptRun

A script started in the background at play time: what it was for, and
the files it leaves when it is done.

## Scripts.editing

The script in the box, what was last said of it, how much of the
played game's firings has been seen, and what is still running.

## Scripts.named

A script's file name with its ending, and the module it is imported as.

## Scripts.files

The scripts there are, by file name.

## Scripts.prepare

Write what a run needs beside the scripts: the library, the level,
and the lines that start the walker. Answers the launcher, where what
it asks will be, and where what is said will be.

## Scripts.tidy

Forget a run's own files.

## Scripts.apply

Do what a script asked, in the document: fields set, entities picked
and added, things said. Answers how many things were done.

## Scripts.run_now

Run a walker now and do what it asks. Answers what it asked for, or
None when it could not be run; what went wrong is said.

## Scripts.check

What the compiler says of a script, as notes for the box and lines
of the log; the walkers it has follow when it is sound. The classes
the scripts declare are given to the studio as an add-on.

Every script's classes together, as the add-on the studio reads.

## Scripts.show

Show a script in the box, with what was last said of it.

## Scripts.command

Saved, and asked of the compiler at once: what it runs as from now on.

## Scripts.tick

In a game played from the studio: when an entity that has a walker
fires, the walker is run in the background, and what it asks (to fire
something, to say something) is done when it has finished.
