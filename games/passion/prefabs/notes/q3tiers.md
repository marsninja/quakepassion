# q3tiers

Moves Quake III's arenas are built of, shared by the arena modules from
q3dm9 to q3dm16 and drawn in a prefab's own cells through its `Raising`:
decks over air, hurting pits, the key taken as a cue, edges kept clear of
railings where a pad throws a body over them or a body drops off.

## keep_box

Keep every cell of the box x0..x1, y0..y1 on lift `z` clear of
railings (a pad's landing edge, a drop's lip, a bridge's ends).

## deck

A deck a lift thick with its floor at lift `z` over the cells x0..x1,
y0..y1: a gallery, a bridge, a catwalk, air left under it.

## hurt

Quake III's hurting volume (a trigger_hurt): a box of the prefab's cells
that wounds whoever stands in it, `damage` a second (the floor of a pit,
a pool of lava).

## key_taken

The key (`key_gold` or `key_silver`) lying on a floor, as a cue that
fires when it is taken.

## pit_fall

A pit's fall: over its floor (the box x0..x1, y0..y1 from lift `z`),
in halves along its length as Quake III's pits are cut, the floor hurts
and a touch warns who lands there and, a moment on, lets loose `wakes`
(foes lying in wait over the pit).

## pad_to

A jump pad on the floor at the prefab's cell point (x, y), lift `z`,
that lands a body at (lx, ly) on lift `lz`. Quake III's pads aim the top
of the arc at their target, 96 units over the higher floor, and the body
falls on past it; the target is set short of the landing by as much.

## closets

Closets beyond a room's wall (the cell line y = `side`, the closets
beyond it), one at each of `xs` on lift `floor`, a foe of `foes` (in turn)
in each, behind doors that open when `opens` fires: what waits there
meets the player on the way back (a key's ambush, as the cue graph).

## wake_on

A touch over the box x0..x1, y0..y1 from lift `z` (`high` lifts tall)
that lets loose what lies in wait, `after` seconds on: answers the cue of
the foes to wait on it.

## sliding_pair

A doorway through a wall a cell thick at the cell line `x`, from `y0`
to `y1` on lift `z`, `high` lifts tall, shut by two halves that slide apart
into the wall when touched (Quake III's sliding doors), as air of `space`.
