# bot_routes

Map-wide bot navigation over the original AAS data. Every AAS area is a
NavArea node and every reachability a Passage node between two areas
(NavArea -Exits-> Passage -Enters-> NavArea), so routing is graph traversal:
a TravelTimes walker relaxes travel times outward from a goal area, as botlib's
routing cache does, and bots descend those times one passage at a time.

Like botlib's routing caches, each table is for one goal and one set of travel
flags (be_aas.h TFL_*): which travel types a route may use and which area
contents it may enter. Bots route with TFL_DEFAULT, adding rocket jumps when
they can and want to (ai_dmq3.c BotCanAndWantsToRocketJump) and lava and slime
when they are in it (BotInLavaOrSlime).

## AVOIDREACH_TIME

be_ai_move.c: a reachability is avoided for AVOIDREACH_TIME seconds after
use once it has been taken more than AVOIDREACH_TRIES times.

## Passage

One AAS reachability. `flags` are the travel flags it needs: its travel
type's and those of the contents of the area it enters. A mover passage
(elevator or bobbing platform) keeps the mover's BSP `model`; a bobbing
platform also its `axis` and the axis positions of the platform's centre at
this passage's `near` and `far` ends (be_ai_move.c BotFuncBobStartEnd).
`mover` is the BSP model of the door or other mover whose area the passage
enters or passes through (AREACONTENTS_MOVER with its model number), 0 when
there is none.

## AVOID_ALWAYS

be_ai_move.h avoid spot types.

## AvoidSpot

be_ai_move.h bot_avoidspot_t: somewhere a bot keeps its way clear of (a
live grenade), within `radius`.

## line_distance_squared

be_ai_move.c DistanceFromLineSquared: the squared distance from `point`
to the stretch from `a` to `b` (to the nearer end beyond either).

## avoid_spot_type

be_ai_move.c BotAvoidSpots: the type of avoid spot a passage would take
a bot at `origin` into, 0 for none. A spot counts when the way to the
passage's start runs within its radius and toward it; for the travel types
that go straight (walk, crouch, barrier jump, ladder, swim, water jump) also
when the passage itself does; for the others the original tests the first
distance against the passage's start once more.

## AvoidReach

be_ai_move.c's avoid-reachability list of a bot's move state (avoidreach,
avoidreachtimes, avoidreachtries; MAX_AVOIDREACH is 1, so it holds a single
passage). Each passage the bot sets out on is added: the one already held
counts another try while its time is still running, and a different one only
takes the slot once that time is over. A passage tried more than
AVOIDREACH_TRIES times is passed over when the bot next chooses its way
(BotGetReachabilityToGoal), until six seconds after its last use.

## AvoidReach.add

BotAddToAvoidReach.

## AvoidReach.avoids

Whether BotGetReachabilityToGoal passes `passage` over now.

## AvoidReach.reset

BotResetAvoidReach.

## AvoidReach.reset_last

BotResetLastAvoidReach: the latest entry's time is over and one of
its tries forgotten.

## TravelJob

A travel table under construction: the times so far and the areas whose
entering passages still need relaxing (the next round's frontier), for the
travel `flags` and the areas `closed` to routing when it was begun.

## TABLE_BUDGET

Passage relaxations spent per navigation tick on tables built in the
background (a full table on the ladder's arenas is some 15-25 thousand).

## NavMesh.disabled

Areas closed to routing for now (AREA_DISABLED set by
AAS_EnableRoutingArea: a shut door a bot is going to open), and
each set of them that tables have been built for.

## NavMesh.enable_area

be_aas_route.c AAS_EnableRoutingArea: open or close an area to
routing; returns whether it was open before. Botlib drops the routing
caches the area is in (AAS_RemoveRoutingCacheUsingArea); here each set of
closed areas has its own travel tables, so those of a door that shuts and
opens are kept for the next time. Only areas with reachabilities count:
no route runs through the others.

## NavMesh.allows

Whether a route with the travel `flags` may take a passage: its travel
type and the contents of the area it enters are allowed, and that area
is open (be_ai_move.c BotValidTravel, and AREA_DISABLED).

## NavMesh.table_key

The cache key of a goal's table for a set of travel flags and the
areas now closed (or with none closed, `open_doors`): the goal area and
the index of that pair among those seen so far.

More profiles than a key has room for: start the cache over.

## NavMesh.times_to

Travel times (hundredths of a second) from every area to `goal` with
the travel `flags`, cached for the most recently used goals; built now if
not cached.

## NavMesh.times_ready

The travel table to `goal` with `flags` if it is built; otherwise None,
with the table queued to be built a budget at a time by advance_tables
(botlib builds its routing caches on demand; here the work is spread over
ticks instead of stalling one).

## NavMesh.times_for

The best table ready for routing to `goal` with `flags`: its own, or
while that is being built the TFL_DEFAULT one, whose routes every bot can
take (a bot waiting on its rocket-jump table routes without them).

## NavMesh.times_about

A table to estimate travel times to `goal` by: the one times_for
gives, or while tables for the areas now closed are still being built,
the one with every area open.

## NavMesh.advance_tables

Spend up to `budget` passage relaxations on queued tables.

## NavMesh.relax

One pass of the relaxation over the head of the job's frontier,
stopping near `budget` relaxations; returns how many it made.

## NavMesh.locate

The area holding an origin. AAS space is expanded by the player box, so
points nearer the floor than a standing origin (items rest 15 units up) are
probed a little higher; airborne bots are probed lower, as
BotReachabilityArea traces down to the ground. An origin standing exactly
on the floor lies on the plane where the grounded area begins (q3dm10's
spawn spots do), which the tree sends to the solid below: a quarter unit
higher finds the ground area.

Prefer a grounded area with ways out over the air above it.

## run_time

Hundredths of a second to run a distance at the bots' 320 units/s.

## TravelTimes

Backward relaxation, a frontier at a time: from each area in `chunk`,
look at the passages entering it; a passage that shortens its source area's
time puts that area on the next frontier (`reached`).

## TravelTimes.relax

AAS_UpdateAreaRoutingCache: "if there is used an undesired travel
type", the next area is disabled or its contents are not allowed.

## bob_ends

A bobbing platform's two ends along its axis from be_aas_reach.c's
packing: `face >> 16` the spawnflags (1 bobs along x, 2 along y, else z) and
`packed` the platform centre's axis position at the passage's start (high 16
bits) and end (low 16 bits), each a signed 16-bit value.

## passage_mover

The mover a reachability runs into: the first mover area among those it
passes through and the one it enters (be_aas_route.c AAS_PredictRoute's
RSE_ENTERCONTENTS test). Barrier jumps, water jumps and walks off ledges
pass through the areas along their vertical leg (AAS_InitReachabilityAreas);
the other travel types only count the area they enter.

## build_navmesh

The navigation graph for a map's AAS. `bsp` supplies the bounds of the
movers that elevator and bobbing-platform passages ride
(AAS_BSPModelMinsMaxsOrigin).

## jump_launch

The launch for a jump passage: Q3's 270 units/s jump, with the horizontal
speed that lands on the far point, capped at run speed.

## jump_run_start

be_ai_move.c BotTravel_Jump's run start: up to 80 units back from the
jump's start along the line of the jump, as far as that stays in the area
the jump leaves (sampled every 10 units). The bot goes there first, so that
it runs up to the jump along its line. None when there is no room.

## BotRoute

A planned path: waypoints at bot-origin height, the launch to apply on
reaching each one, the AAS area whose entry completes it (0 when only
reaching the point itself counts, as for a jump's takeoff), and the passage a
waypoint travels when that takes more than heading for it (rocket jumps,
ladders, water jumps, elevators and bobbing platforms; be_ai_move.c
BotTravel_*).

## BotRoute.noted

Whether the leg under way has been added to the avoid list.

## BotRoute.gap

The gap found ahead on a walking leg (BotGapDistance) and when it
was last looked for.

## BotRoute.begun

Whether the bot has come to the start of the walk under way.

## BotRoute.advance

Done with the first waypoint at `clock`: the next leg starts now.

## BotRoute.abandon

Give the route up where the bot stands, so that its way is chosen
again (the lists are emptied in place: the body follows the same ones).

## best_exit

The passage out of `area` that leads soonest to the goal of the travel
table `times` for a bot at `position` (be_aas_route.c
AAS_AreaReachabilityToGoalArea), or None when none does.

"do not go back to the previous area if the goal didn't change"

"if the bot should not use this reachability to avoid bad spots"

"check if it isn't an reachability to avoid"

## predict_mover

be_aas_route.c AAS_PredictRoute stopping at a mover (RSE_ENTERCONTENTS
with AREACONTENTS_MOVER): follow the route from `origin` in `area` toward
`goal_area` for at most `max_areas` passages or `max_time` hundredths of a
second, and return the BSP model of the first mover it runs into, or 0.

## plan_route

Plan from a bot origin to a goal point (in `goal_area` when the goal
knows its area, as an item floating over a jump pad does) with the travel
`flags`: descend
the goal's travel times one passage at a time, up to `limit` passages, then
finish at the goal itself. Like botlib, a passage is done once the bot stands
in its target area; jumps, ledges, pads and teleporters first need their
takeoff point, and the passages that need more than a heading (rocket jumps,
ladders, water jumps and movers) carry their passage for the bot's travel to
follow. `avoid` is the bot's avoid-reachability list at the clock `now`.

The goal's travel table is still being built: ask again shortly.

The area just left: BotGetReachabilityToGoal never takes a passage
straight back into it while the goal is the same.

The way out of the area the bot is in keeps clear of the passage
it avoids; the later ones are chosen as it gets there.

The trigger carries the bot on; planning resumes where it lands.
A teleporter is walked on into, past the edge of its trigger
where the way starts.

## area_travel_time

be_aas_route.c AAS_AreaTravelTimeToGoalArea from a point in `area`:
hundredths of a second to the goal area with the travel `flags` (1 within
it), or 0 when it cannot be reached or its table is still being built.

## exits_travel_time

area_travel_time with the passages out of `area` already gathered (a
goal choice rates many items from one spot).

The table runs from the area's centre; the bot starts at its origin.

## reachable

Whether the AAS connects two points with the travel `flags`, from cached
travel times. A goal whose table is still being built counts as unreachable
until it is.
