# passion_forge

Make Passion levels as the game makes them and say how each went: the
essence picked, each candidate's proof and budget, and how long each stage
took.

    jac build scripts/passion_forge.jac --native -o .jac/qp-forge
    QP_LEVELS="v4-1 v4-1-2 trace-e1m1" DYLD_LIBRARY_PATH=vendor .jac/qp-forge

QP_ASSETS is the folder holding id1, baseq2 and baseq3 (default
~/quake-assets); QP_FORGE_LIGHT=0 leaves the light out.

## with entry

QP_FORGE_GRAPH=<folder>: the last candidate's own level graph,
as read off it to prove it, written there.

QP_FORGE_AT="x y": the last candidate's sculpture in the column
at that point of the made level (its grounds, its air).

QP_FORGE_ENTITIES=<folder>: the last candidate's entities written
there, a line each of its fields (key=value, tab between), to
count its mechanics.
