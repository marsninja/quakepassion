# plant_parts

Set-pieces Quake II's plant and base levels share (power1, power2, cool1,
waste1..3, biggun, hangar1), drawn through a prefab's `Raising` and wired
through its `Cue` / `Fires` graph: charges going off one after another,
panels that spark now and then, stashes behind panels that break when
shot, hurting volumes in liquid, doors in a way out that a cue opens,
squads that appear when a cue fires.

## open_ways

The way in (unless the prefab is where a level begins, which nothing
leads into) and every way out taken, cut through the walls as the air of
`space`.

## taken_way

Whether one of the prefab's ways out was taken: the port at `index` of
its `leaves`.

## charges

Charges going off one after another when `cue` fires: one at each of
`points` ([x, y, z], the prefab's cells, z in lifts), `gap` seconds after
the last (Quake II's chained target_explosions, each on a relay's delay).

## sparking

A broken panel that sparks every `seconds` or so (a func_timer firing a
target_splash), at (x, y), `z` lifts up, spraying the way `direction`
goes.

## shelling

Distant fighting: a timer every `seconds` setting off a run of charges
at `points` (the original's timed explosion chains outside the walls).

## hurting

A hurting volume over a box of the prefab's cells (Quake II's
trigger_hurt, as round its slime and its machines' fans): `damage` a
second to whoever is in it.

## stash

A stash in a wall: a closet two cells wide and two deep beyond the wall
line `line` (a line of y; of x when `along_y`), `at` to `at` + 2 along the
wall on lift `z`. The room lies on the side `out` says (+1: at `line` and
beyond; -1: short of it), the closet on the other, its mouth a panel that
breaks when shot. Reaching it counts as a secret. The cells it takes must
be rock.

## crate_pile

Crates stacked against a wall that break apart when shot (Quake II's
func_explosive boxes): a pile of `count` crates two cells square from the
cell (x, y) on lift `z`, the way `direction` goes along the wall, every
other one a lift taller.

## port_door

A door in a way out the prefab took that rises only when `cue` fires:
across the opening in its wall (port on its face), as tall as the port.

## squad

Foes that appear when `cue` fires (Quake II's TRIGGER_SPAWN), one of
`kinds` (in turn) at each of `spots` ([x, y, z], z in lifts), facing
`angle`.

## keep_box

Keep a run of cells along x (y0 = y1 - 1) or y clear of railings: the
cells x0..x1, y0..y1 on lift `z`.

## plat

A plat over the cells x0..x1, y0..y1 that waits at lift `bottom` and
rides up to `top` when stood on, its foot and head kept clear of
railings.

## laser

Quake II's laser: a beam from (x, y), `z` lifts up, to (tx, ty, tz)
(the prefab's cells, z in lifts), burning whoever crosses it; on from the
start when `on`, and switched over each time its cue fires. A laser's cue
must fire nothing (its `target` is where it aims).

## quake

Quake II's earthquake at (x, y), `z` lifts up: when its cue fires, the
ground shakes for `seconds`.

## key_doors

A door across the gap x0..x1 (the cell line `x0`, a cell thick) from
`y0` to `y1`, lifts 0 to 8, in two leaves that rise apart, each wanting
`key` (Quake II's paired security doors).
