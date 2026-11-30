# support

What the acceptance runs share. They need the games' files, most a desktop,
and some an hour, so `neojac test` passes over them unless it is asked:

    QP_ACCEPTANCE=1 neojac test tests/acceptance/map_sweep_tests.jac

A run that passes prints nothing, as any test. To read what one says as it
goes, build its runner and run that: `neojac test <file> -o /tmp/run`, then
`QP_ACCEPTANCE=1 DYLD_LIBRARY_PATH=vendor /tmp/run` (`LD_LIBRARY_PATH` on Linux).

## wanted

Whether the acceptance runs were asked for (`QP_ACCEPTANCE=1`). Each test
returns at once where they were not.

## game_binary

The built game a run drives: `QP_BINARY`, or `qp/qp` as `neojac build qp -o qp`
leaves it.
