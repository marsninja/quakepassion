# idle_work_tests

Idle entities stay cheap: settled monsters, far riders and out-of-reach
volumes skip their collision work without changing what happens.

## floor_map

A floor slab (hull 0) and a far-away block (hull 1), player-expanded.

## test settled monsters rest until a mover near them changes

A change far away leaves it settled.

Its floor going away drops it within one support check.

## test settled monsters resume moving when moved or pushed

Carried or teleported elsewhere, it checks its new footing.

## test lasers trace and burn on their tenth-second think

Burns at the first think and again after each tenth of a second.

## test bsp sweeps keep the earliest hit and start-solid across split spans

A two-plane BSP: solid where x > 64 and, behind a z split, where z < 0.
