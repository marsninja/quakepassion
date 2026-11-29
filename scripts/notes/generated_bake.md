# generated_bake

Bake one game's generated assets without starting the game: the whole
pack, or only the names under some prefixes, into an archive of its own.

    jac build scripts/generated_bake.jac --native -o .jac/qp-bake
    .jac/qp-bake q3 /tmp/gen                       # all of Quake III
    .jac/qp-bake q1 /tmp/gen sound/ progs/         # only these folders

The archive is written as `<folder>/<game>/zzzz-generated.pak` (`.pk3` for
Quake III), as the game writes its own, so it can be laid over a game with
QP_GENERATED_DIR=<folder>; a partial one is for comparing a family of assets
quickly, not for playing. QP_BAKE_LIST=1 bakes nothing and lists each name
with its kind, the family that makes it and its Quake III shader role.

## with entry

What the generator makes of each name: its kind, the family that
makes it, and (Quake III) the role its shaders give it.
