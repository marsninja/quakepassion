# passion_level_tests

## passion_assets

Where the three games are kept (QP_ASSETS, else ~/quake-assets), or ""
when Quake's is not there, or when slow tests are not asked for: making a
level under `jac test` takes about half an hour (QP_SLOW_TESTS=1 runs it;
`QP_LEVELS=trace-e1m1 .jac/qp-forge` makes the same level natively in
under a minute).

## test a level made from e1m1's essence proves, its floors rise again and its slime stays slime

Its own graph, read off the made level, proves: the way out is
reached from the start whatever is done on the way.

The graph it was proven by is kept, for its breadcrumb trail.

A floor that lowers comes back up a few seconds later, touched rather
than fired once (a one-way floor would strand a player).

e1m1 has slime, which stays slime (contents 16), never lava.
