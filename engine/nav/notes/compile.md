# compile

The engine's own navigation compiler: a level's AAS made from the level
itself, for maps that ship none (all of Quake's and Quake II's, and any
other map without its `.aas`).

Botlib's bspc carved a map's brushes into convex areas. Here the engine's
own collision does the carving, with the player's box, so what the router
believes is exactly what the player meets: clip hulls, clip brushes and
patches included, in all three games alike.

- Places to stand are flooded outward from every point the map says a body
  can be (starts, spawns, teleporter exits, items, monsters), one grid
  column at a time. Each is a `NavSpot` node; each way between two is a
  `NavStep` edge: walked (steps of up to 18 units included), jumped up onto
  (a barrier), dropped off a ledge, jumped across a gap, teleported or
  lifted by a plat. The flood is the `FloodFloors` walker.
- Movers are compiled where a player needs them: doors open (an extended
  bridge is a floor), plats at the top. Each spot a door closes over keeps
  the door's model, as botlib's AREACONTENTS_MOVER areas do, so routes know
  where they run into it.
- Spots on one floor are merged into convex rectangles: the areas. Each is
  a thin box at its floor's height, and an axis-aligned tree locates them.
- The steps between areas become reachabilities, one per pair and kind,
  and the result is an `Aas` the router reads as it reads the games'.

## NavRules

How a body moves, for the compiler: the grid's cell, a step, the highest
barrier a jump clears, the furthest fall taken, run and jump speeds and
gravity. Quake's, Quake II's and Quake III's players share all but the run
speed (sv_maxspeed 320, Q2's 300).

## NavRules.water_jump

How fast a water jump lifts a body out (Q1 CheckWaterJump).

## NavRules.reach

The longest gap jump looked for, in cells.

## NavRules.area_cells

The widest an area grows, in cells, and how far its floor may rise.

## NavSpot

A place a standing body's origin can be: the middle of grid cell
(`column`, `row`) at the height the box rests at there.

## NavSpot.mover

The door this spot is in when the door is shut (its BSP model).

## NavSpot.ledge

Whether some way out of it is a drop or nothing at all: where
gap jumps are looked for; and the directions walked out of it
(bits 1, 2, 4, 8 for +x, -x, +y, -y).

## NavSpot.grounded

On a floor (else floating in a liquid: a place to swim), and with
the head under (no air there).

## NavSpot.pose

1 when found with the movers posed for travel (doors open, plats
up); 0 when found with them where the level starts them (a floor
that drops, a bridge that is there until it moves).

## NavStep

A way from one spot to another and how it is taken (botlib's travel
types). `model` is the plat a lift rides.

## NavGrid

The spots found so far, by grid column, and the collision they were
found in (movers posed for travel).

## NavGrid.mover_models

The BSP models of the doors and plats: a spot standing on one is
that mover's.

## NavGrid.pose

The pose new spots are found in, and where they may be (none: anywhere).

## NavGrid.lifted

The movers already joined as lifts.

## NavGrid.allowed

Whether a new spot may be added at `point` (inside the region).

## NavGrid.find

The spot of column (`column`, `row`) at about height `z`, or -1.

## NavGrid.ground

Where a box let down from `top` comes to rest, at most `depth` below:
the origin's height on a floor flat enough to stand on, or None (in
solid, over nothing, or on a slope it would slide down).

## NavGrid.moves

The ways from `spot` into the column beside it (`across`, `along`):
each the height arrived at and the travel type. A walk (or a step up or
down a stair), a drop off a ledge, or a barrier jumped up onto.

In water a body swims on at its height while the water goes on.

A body put there must fit: a sweep that ends touching a wall
reports no hit, but a body set down there is in it.

Let down from its own height it starts in the floor beside (a
lip a few units up that the level sweep slipped past): try it
as a step up instead, below.

The highest a body here climbs to: a barrier's height, or out of
the water higher (Q1 SV_WaterJump: the water jump rises at its
own speed, no gravity on it, until the body is clear of the
water, then on as a jump): about a body's height over the surface.

Out of the water onto a ledge: no jump off a floor there,
but the water jump (Q1 CheckWaterJump), facing the wall.

## NavGrid.surface_over

The top of the water over `point`, to within four units.

## NavGrid.swims

Up and down through the water from `spot` (a body in water swims
where it likes): the heights reached, 32 units each way, staying in it.

Out of the water before the next step up: the surface,
where a swimmer climbs out.

## NavGrid.jump

Where a running jump from `spot` along (`across`, `along`) lands
`cells` columns away, if it clears everything on the way: the origin's
height there, or None.

As high as the jump rises, and no lower than it may fall to. A
tunnel's mouth whose roof is under the jump's top is let down into
from the takeoff's own height.

The time the arc takes to come down to the landing's height.

With room to spare: a jump taken a little slow still makes it.

Along the arc as run at full speed, then straight down to land;
failing that, run slower (lower over the far side: into a tunnel's
mouth the full-speed arc passes over), while it still comes down
there and not short of it.

## NavGrid.jump_span

How far a running jump from a floor at `takeoff` carries a body
before it comes down to `landing`, with room to spare.

## NavGrid.arc_clear

Whether the arc of a jump from `a` across `gap`, taking `run` seconds
to cross it, is clear of the level (straight down to `landing` once it
is below it).

## StitchSpots

Join spots already found that the flood left apart (a spot added after
its neighbours were expanded, as a lift's top is): each way the posed level
allows from a spot to an existing one beside it that it has no step to
yet. No spots are added.

## FloodFloors

Flood out from the spots it is sent to: every column beside a spot that
a body there can move into gets its spot, linked by the way it is reached,
and is visited in turn.

## FloodFloors.expand

Movers at rest only add ways to the places that exist then:
between two places found with them posed, the posed ways
stand (a drop through a bridge now out is no way).

## FindJumps

Gap jumps from the spots at ledges: along each axis, the nearest column a
running jump lands in that the walk and the drop beside it did not reach;
and across a pit (the nearest landing far below the ledge, on the pit's
floor), each landing beyond it higher than any before it: the far side (a
ledge, a step, a tunnel's mouth over it), which a drop into the pit does
not reach.

## FindJumps.leap

Only where the way on is not walked: off a ledge or at a gap.

The highest landing yet once the nearest is far below the
ledge (a pit's floor): a landing beyond must be higher still.

Down to a pit's floor a jump flies longer: the far
side may be further than a level jump goes.

## NavBuild

What the compiler made of a level.

## NavBuild.rest_areas

The areas found with the movers at rest (see NavSpot.pose).

## nav_secret_doors

The secret doors (two-stage movers on a track of four points) and the
motion of each fully open (secret_open_motion).

## NAV_MOVER_REACH_BELOW

How far round a mover's brush a body is within its reach (below and
beside, and above), and how far the player's box reaches round a point
(its origin): a brush grown by it is where an origin touches it.

## nav_mover_reach

The boxes within reach of each door and plat, open and shut.

## nav_in_any

Whether `point` lies in any of `boxes`.

## nav_open_shift

Where a door's brush is moved to when open, and when shut, from where
the map draws it: travelled and at rest, or the other way about for one
that starts open.

## nav_posed_collision

The level's collision with every mover where a traveller needs it: doors
open, plats up, rotating doors out of the way. The live map is left as it
is.

Open: travelled, except a door that starts open (Q1/Q2
START_OPEN), which is open at rest and closes as it moves.

Secret doors open: stepped aside and slid back.

## nav_shut_collision

The level's collision with every door shut: as the level starts them,
except a door that starts open, which is closed.

## nav_seed_height

Where a body put at `point` comes to stand: the point raised clear of
the floor it is on, then let down to it, at most `depth` below. None when
there is no room.

## nav_seed

Add the spot a seed point stands at, unless one is there; returns it.
`depth` is how far below the point the floor may be: a teleporter's exit
hung high in a room drops the body that arrives to the floor under it (as
far as a drop the navigation takes).

## nav_seed_points

Every point the map says a body can stand at: player starts and arena
spawns, teleporter exits, items and monsters.

## nav_nearest_spot

The spot nearest `point`, within `within` units; None when none is.

## nav_teleports

Each spot inside a teleporter's trigger leads to the spot at its exit.

An exit by a wall puts its column's middle in the wall: the
nearest spot found there instead.

A teleporter hung over a hole or a pit is touched falling
through it: a drop or a jump off a ledge that passes it (out
over the landing at the ledge's height, then straight down)
is a teleport.

## nav_ladders

The ladders of the level's collision (each climbable brush tall enough to
climb), with the spots at their tops: where a body climbing to the top
steps off, beside the ladder at its top on each side that has a floor.
A brush's box in the collision map is grown by the body's (the origins a
body touching it has), so its top is the highest origin still on it.

## nav_ladder_steps

Climbs both ways between the floors along each ladder: from each spot
touching it to each beside it higher up (a ladder runs on below the floor
at its foot often enough, into a pit or a pool).

## nav_push_landings

Where each jump pad throws a body: from the middle of its trigger, at its
floor, along the arc of its launch (swept a twentieth of a second at a
time, sliding off walls) to the floor it comes down on. The pads that land
somewhere, with their landing.

A trigger's bounds are its brush grown by a standing body's box (-24 to
+32 up), so the brush itself runs from 32 over their bottom to 24 under
their top; the body starts where it would stand in the brush, dropped
from the brush's top to the floor under it.

## nav_pushes

Each spot in a jump pad's trigger is thrown to where the pad lands.

## nav_lifts

Lifts: plats, and doors that move up or down (a floor lowered as a lift).
Each is compiled at one end of its travel (a plat up, a door open): the spot
on its top there is flooded from, and joined both ways to the nearest spot
by the shaft at the other end: beside the top for a mover compiled down,
under it for one compiled up. Returns how many were joined, the spots on
the movers (to flood from), and a line on each that was not.

Beside its top where the other end of its travel leaves it;
failing that, for one compiled up, at the foot of its shaft.

## nav_mark_movers

Mark the spots each door closes over (its shut box grown by the
player's), so the areas there are the door's, and the spots in damaging
volumes as places not to go.

A secret door's doorway is the door's, as a door's is.

## nav_walk_beside

The spot beside `spot` along (`across`, `along`) that is walked to and
from it, or None.

## nav_alike

Whether `other` may join the area begun at `first`.

## nav_group

Merge the spots into areas: from each spot not yet in one, a rectangle
grown along its row and then row by row, while every spot in it is walked
to from its neighbours and lies near the first's height. Returns each
area's spots (area n is entry n - 1).

The new row must also be walked along, spot to spot.

## NavTree

The tree that locates areas, built over their boxes: each node an
axis-aligned plane; a box alone is carved out by its six faces.

## NavTree.carve

Area `area` alone: inside its box it is that area, outside nowhere.

Above the low face (front) goes on; above the high face is out.

## NavTree.build

No sampled face divides them: try every face.

Overlapping boxes: the first wins.

## nav_step_time

How long a step takes, in hundredths of a second as the router counts.

## nav_rest_flood

Flood again round each mover with the movers shut: where the level
starts them, and a door that starts open where it closes to. A floor that
drops or a bridge that moves away is walked on until it does, and a bridge
drawn out by a button once it is. Only places within reach of a mover are
added (posed `0`); the spots already found there are expanded again in this
pose. Returns how many were added.

## compile_navigation

Compile the navigation of the level loaded in `world`.

The level's own gravity (e1m8's is an eighth of the others'): a
jump clears barriers higher by as much.

Quake's falls hurt five points at most (a long drop into e4m1's
sewer is the way on from its start): a drop taken from as far up as
a thousand units; Quake II's and III's, whose falls hurt more, from
320.

A body put at a seed point in the air (a teleporter's exit) falls to
the floor under it: what is flooded from.

Jump pads throw a body to places perhaps reached no other way: where
each lands is flooded from too.

Plats and gap jumps open more floors; flood those too, until no more.

Ladders (Quake II's climbable brushes) lead up to floors perhaps
reached no other way: the floor at each one's top is flooded from too,
and joined both ways to the floor at its foot.

The far end of a lift that starts at the other end of its travel (one
waiting at the foot of its shaft) is only found with the movers at
rest: join those lifts now, and flood from their tops.

Round the movers, join what the stages left apart.

Secret doors are ways a player does not know of: a route takes one only
when there is no other (thirty seconds more to go through).

One reachability per pair of areas and travel type: of the steps
between them, the one nearest the middle of them all.

Under water a swimmer runs out of air: dry ways first.

The tree: node 0 is solid, node 1 the root, which sends every point on.
