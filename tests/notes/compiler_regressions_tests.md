# compiler_regressions_tests

Defects of the compiler and its runtime that this project met, a test each:
what failed is the test's name, and the fix and its own coverage are upstream
(docs/jac-native-fixes.md lists them). Each was once a program of its own
under `repros/`; here they build into one runner and run with the unit suites.

The two that read Quake III's archive (`QP_ASSETS`, default `~/quake-assets`)
return at once where it is not installed.

## Spot

A place a walker of these tests stands on.

## Flood

Visits a place's neighbours from a list, an index at a time: the visit that
was once emitted malformed inside a loop. The test spawns it ten thousand
times, to exercise ownership across repeated visits and not only compilation.

## build_and_run

Build the program in a folder with the neojac that is running the tests, run
it, and give what it printed.

## directory_names, entity_origin, lightmap_byte

What an asset loader does with a directory's names, an entity's fields and a
lightmap's bytes: each was accepted by the language and refused natively.

## quake3_archive

Quake III's first archive, or nothing where the game is not installed.
