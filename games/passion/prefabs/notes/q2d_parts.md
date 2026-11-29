# q2d_parts

Shapes the cities, the boss levels, the cooling facility and the waste
dump share to break a hall into the rooms their originals have, drawn in a prefab's own cells through its `Raising`:
partition walls whose openings stand on a sill, chambers walled off in a
hall's corner, a step up to a way.

## wall_x

A wall a cell thick in the column `x` from y0 to y1, lifts z0 to z1, its
openings `gaps` ([y0, y1] each) of `space`'s air, `door` lifts high on a
sill `sill` lifts over z0 (a threshold: one lift is stepped over).

## wall_y

A wall a cell thick in the row `y` from x0 to x1, lifts z0 to z1, as
`wall_x`, its `gaps` ([x0, x1] each).

## chamber

A chamber walled off in a hall: the box x0..x1, y0..y1 solid from lift z
to z1, a room inside it `high` lifts tall at most (walls a cell thick), its mouth
three cells wide on the face `face` (0 +x ... 3 -y) from `at` along that
face, on a sill a lift high. Answers the room.

## step_way

The step up to a way (the prefab's port, on the floor a lift over the
floor of its room): a landing `depth` cells deep before its opening, so what
lies beyond is a step apart from the room.

## step_ways

The steps up to the ways in and out of a prefab that stand on the lift
`floor` (a lift over its room's floor), as `step_way`; a way into where a
level begins leads from nothing and needs none.
