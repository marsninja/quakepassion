# q2_works

Works the Quake II stretches of the hangars, the labs, the command
centre, the strike, the space port, the cities and the boss levels share,
drawn in a prefab's own cells through its `Raising`: decks over floors,
panels that spark, charges going off one after another, stashes behind
panels that break, squads that appear when a cue fires, and doors over
the ways out that a cue opens.

Each wiring goes through the `Cue` / `Fires` graph, as the stretches'
own do.

## deck

A deck of floor a lift thick, its top at lift `z`, over the cells
x0..x1, y0..y1 (a gallery, a catwalk, a mezzanine): air under it stays
air, so a floor below runs on under it.

## keep_box

Keeps every cell of the box x0..x1, y0..y1 on lift `z` clear of
railings (where a stair lands, a catwalk meets a gallery, a drop is
walked off).

## sparking

A panel that sparks now and then: a timer firing sparks at (x, y), `z`
lifts up, out the way `direction` goes (0 +x ... 3 -y).

## blast_chain

Charges going off one after another when `cue` fires: a chain of
relays, each `step` seconds after the last, each setting off a blast at
its point ([x, y, z], z in lifts). Answers the chain's last relay.

## stash

A stash in an outcrop: a block of solid four cells square at (x0, y0)
on lift `z`, `high` lifts tall, a closet two cells square in its middle
behind a panel on its face the way `direction` goes (0 +x ... 3 -y) that
breaks when shot; the closet counts as a secret and holds `item`. The
panel's cells are air under it, so the closet opens once it breaks.
Answers the panel's cue (its breaking).

## squad

Foes that appear when `cue` fires (Quake II's TRIGGER_SPAWN): one of
`kinds` (in turn) at each of `spots` ([x, y, z] each, z in lifts),
facing `angle`.

## held_door

A door over the way out `port` of `prefab` (in its own wall, on the
port's floor) that opens only when `cue` fires; a hint at it for whoever
comes to it first (the originals' "This door is opened elsewhere").

## rounds

A foe walking a round of `points` ([x, y] each, the prefab's cells) on
lift `z` while idle.

## beamed

A closet sealed in the rock under or beside a stretch (`x0`, `y0`, on
lift `z0`) whose foe is brought in to (tx, ty) on lift `tz` when `cue`
fires (`summon`), with a blast where it lands.

## hidden_closet

A hidden closet in an outcrop, as `stash`, but behind a stretch of the
outcrop's wall that opens back and aside when shot (a secret door).
Answers the secret's cue (its finding).

## shatter_row

Glass panes that shatter one after another when `cue` fires, `step`
seconds apart (the labs' tanks bursting in turn): each pane a breakable
box [x0, y0, z0, x1, y1, z1] of the prefab's cells (in air carved for
it), a blast at it, and the foe behind it (at `inside`'s point [x, y, z],
one of `kinds` in turn) appearing as it goes. Answers the chain's last
relay.

## laser_burst

A security laser (Quake II's target_laser) set at (x, y), `z` lifts up,
beaming the way `direction` goes (0 +x ... 3 -y) and burning what it
crosses: when `cue` fires it comes on, and `seconds` on it goes off.

## key_taken

A key (`key_gold` or `key_silver`) on a floor at (x, y), lift `z`, as a
cue: its taking fires what it is wired to.

## closets

Closets beyond a room's wall line y = `side` (the closets beyond it,
three cells square), one at each of `xs` on lift `floor`, a foe of `foes`
(in turn) in each, their doors opening when `cue` fires.

## splashing

Shells falling in water now and then: a timer throwing up a spray of
water at (x, y), `z` lifts up (the surface).

## barrels

Barrels or crates on a floor (lift `z`) that burst when shot: `count`
of them two cells square and two or three lifts high, two cells inside
the box x0..x1, y0..y1 and two cells off each of `clear` ([x0, y0, x1,
y1] each, the ones placed added to it), so no gap they leave is too
narrow for a body.

## pad_to

A jump pad at (x, y) on lift `z` that lands a body at (lx, ly) on lift
`lz`: the pad aims the top of its arc, so it is aimed short of the landing
by the share of the arc spent rising.

## hurting

A box of the prefab's cells that hurts whoever stands in it (`damage`
a tenth of a second): an exhaust, a vent to the vacuum, a machine's works.
