# q3late_parts

Shapes the later Quake III arenas' stretches share (q3dm17 to q3dm19 and
the tourney arenas), drawn in a prefab's own cells through its `Raising`:
decks floating over a void, the void's burning floor and its teleporters
back up, jump pads that keep the edges they throw over, hurts, ambushes
woken a while after a touch, and stairs that fly free of the floor.

## deck

A deck: solid over the cells x0..x1, y0..y1 from `thick` lifts under lift
`z` up to it, so its top is a floor at `z` with air under it.

## keep_box

Keep every cell of the box x0..x1, y0..y1 on lift `z` clear of railings.

## hurt

A hurt: a box of the prefab's cells that wounds whoever is in it
`damage` points at a time (the void's fall, lava's burn, a charged trench).

## void_floor

The floor of a void, the cells x0..x1, y0..y1 on lift `z`: it burns
whoever falls to it, and teleporters along its middle send them back up
to (tx, ty) on lift `tz`, facing `angle` (the arenas' void, made a way
back rather than a death). One every `every` cells along x.

## throw

A jump pad at (x, y) on lift `z` that lands a body at (lx, ly) on lift
`lz`: its target is set where the arc tops out (96 units over the higher
floor) so that the fall from there ends at the landing. Keeps clear of
railings the cells of the takeoff's edge `lip` ([x0, y0, x1, y1] on lift
z) and of the landing's edge `land` (on lift lz), either left out when
empty.

## void_pads

The void's floor, the cells x0..x1, y0..y1 on lift `z`: it burns
whoever falls to it, and jump pads on it throw them back up (as
q3dm19's pad at the foot of its void does): each of `pads` [x, y, lx,
ly, lz] from (x, y) on the floor to (lx, ly) on lift lz, the landing's
edge `keeps` ([x0, y0, x1, y1, z] each) clear of railings.

## wake_later

Foes woken a while after a touch: a cue for `foe(..., waits=)` fired
`seconds` after `touched` fires (the arenas' items respawning, made foes
that come for the player when the timer runs out).

## flying_stair

A stair whose steps fly free of what is under them: `steps` blocks a
cell along the way `direction` goes (0 +x ... 3 -y) from (x, y), `width`
across, each `thick` lifts thick, the first's top on lift z + 1.

## columns

Columns a cell square from lift z0 to z1 at each of `spots` ([x, y]).

## hint

A hint shown once to whoever walks into the box, as the arenas' voice
calls out what lies ahead. Answers its cue.

## floor_slab

A floor slab over the cells x0..x1, y0..y1, its top a floor at lift `z`
(`thick` lifts thick), but for the `holes` ([x0, y0, x1, y1] each) cut
through it as air of `space`: a stairwell, a shaft, an atrium.

## slide_door

A door that slides aside into the wall when touched: a slab of the
prefab's cells x0..x1, y0..y1 from lift z0 to z1, moving the way
`direction` goes (0 +x ... 3 -y) into solid beside it, and back a while
after (the original's doors that open as a body comes up to them).
