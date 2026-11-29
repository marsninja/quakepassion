# level_teardown_tests

Level teardown destroys the last level's whole graph: the world, whatever
is connected to it in either direction, and the collision trees beside it.

## test teardown gathers everything connected to the world and its roots

Splits only point at areas: reached backwards from them.
