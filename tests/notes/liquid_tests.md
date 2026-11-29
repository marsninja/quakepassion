# liquid_tests

## brush_pool

A pool of `kind` whose volume is its brush for points (as load_liquids
builds them), 200 across with its surface at z = 0.

## test a box swept down into a liquid meets its surface

BotGetAirGoal's box, 4 high: it meets the surface 2 units above it.

Its edge reaches the pool from beside it, where a point would miss.

A box starting in the liquid has no surface to find.

## test bots are immersed as the player is, swim by it and burn in lava

Monsters keep their own rules.

Swimming straight up by its steering, it rises instead of sinking.

P_WorldEffects: lava burns 30 a water level every 0.7 s.
