# bot_travel_tests

Q3 bots route with botlib's travel flags and travel rocket jumps and
movers as be_ai_move.c does.

## strip_aas

A strip of areas 64 units wide along x (area i centred at x = 64 i), found
by a chain of split planes; `links` are (from, to, travel type) and
`lava` areas hold lava.

Node k splits at x = 64 k + 32: in front, the next node; behind, area k.

## test travel tables keep to the travel flags: rocket jumps and lava only when allowed

1 <-> 2 <-> 3 on foot, 3 -> 4 only by rocket jump from 1, and back.

Area 3 holds lava: no way in by default, even walking.

A rocket jump waypoint carries its passage; walking ones only a point.

While a table with other flags is built, the default one routes.

## test a rocket jump walks to its start looking down, then jumps and fires

Away from the start: walk there, slowing within 80 units, looking down.

At the start but still looking ahead: wait for the view.

Looking down: jump, fire and run for the far end at full speed.

In the air it steers for its landing (BotAirControl).

The route follower hands the travel over while the jump leg lasts.

A leg taking longer than BotReachabilityTime is given up: the route is
emptied, to be planned again.

## test bobbing platforms are waited for, boarded, ridden and left

be_aas_reach.c packs the ends into the edge number: 100 and -300.

A platform 64 units square, 16 thick, centred on x=128 at rest.

Its broad phase covers its whole bob, as load_rotators makes it.

Up at 100 (not at its near end): wait at the passage's start.

Down at its near end: step onto its middle.

On it: stand on its middle until it has carried the bot to the far end.

## test a swimming bot swims straight for its waypoint and water jumps out

A water jump is a passage of its own to follow, not a launch.

Waist deep (MFL_SWIMMING): straight at the point, up too, looking there.

Out of the water the same leg is walked on the level.

BotTravel_WaterJump: forward for the far end looking above it, and up
as well once within 40 units of it.

The view is 15 units over the far end, give or take 40 by crandom().

EA_MoveForward: it swims the way it looks now, whatever it wants.

BotFinishTravel_WaterJump: clear of the surface with its feet still
wet, on for the far end aiming 70 units over it; dry, no move at all.

The route follower hands the leg to the water jump until area 3.

## test a passage taken five times running is avoided for six seconds, and a timed-out leg is planned again

Two ways from 1 to 3: straight (quick) and round by 2.

BotAddToAvoidReach: each use within six seconds of the last is a try.

Another passage does not take the single slot while its time runs.

BotGetReachabilityToGoal: the bot's way out of its area passes it over.

BotResetLastAvoidReach forgets a try; BotResetAvoidReach all of it.

Following a route: the leg set out on is added once; past its
BotReachabilityTime the route is emptied to be planned again, without
a failure.

## test a bot slows into its goal and onto a teleporter

BotMoveInGoalArea: 4 a unit over the last 100 units, nothing within 2.5.

BotTravel_Teleport: full speed to within 30 units of the reach's
start (x = 80 here), then half.

The last leg, in the goal's area, at BotMoveInGoalArea's speed.

## test a route never turns straight back into the area it just left

From 2 the quick way to 4 is back through 1 (a short cut 1 -> 4); the
route that came from 1 takes the long way by 3 instead.

Make the short cut dear from area 1 itself, so a route from 1 sets
out by 2, where going back to 1 would then look best.

## test a bot walks off a ledge at the speed that lands it, and steers for the landing in the air

AAS_HorizontalVelocityForJump for a fall of 100 units: half a second.

Far from the ledge: for its start at full speed. Within 48 units: for
the far end, at the speed that carries the fall.

A drop straight down: slowing over the last 64 units, then 100.

In the air: BotAirControl for 16 units past the far end.

The route follower hands a ledge leg to them.

## test a bot slows up to a barrier and jumps it within 9 units

40 units from the reach's start (x = 80): 6 a unit.

10 units off: not yet (a waypoint's usual 12 units do not count).

Within 9: the jump, launched to land from where the bot is.

## test a bot ducks into an area only the crouching box fits, along a crouch reachability, and under a low ceiling

BotTravel_Walk: not yet 60 units from the reach (x = 80), ducking
within 20.

BotTravel_Crouch: all along the crouch reachability.

PM_CheckDuck: a ducked bot under a ceiling 40 units up stays ducked;
one standing in the open does not start to.

## Flooded

Water wherever it is asked.

## test a walking bot slows up to a gap ahead, but not to water

A floor that ends at x = 50, with nothing beyond.

A pool under the edge is no gap; no floor under the bot at all is 1.

BotTravel_Walk: 400 - (360 - 2 * dist) on a walk leg.

## test a bot's way keeps clear of live grenades

Two ways from 1 to 3: straight, and round by 2.

The round way leaves to the side, clear of the straight one.

DistanceFromLineSquared: to the stretch, or to its nearer end.

A grenade on the straight passage: BotAvoidSpots finds the walk runs
within its 160 units; the side way does not.

A grenade far behind the bot's back is none of its way's business.

BotGetReachabilityToGoal passes the straight passage over.

## test a walk goes by the reachability's start, then on to its end

From the side of area 1 the far end (x = 128) lies ahead and to the
right; the bot makes for the start (x = 80, y = 0) first.

Within 10 units of the start: on for the far end, and no turning back.

## test a bot thrown by a jump pad steers for where the pad lands it, not back for the pad

On the ground: for the pad (BotTravel_JumpPad).

In the air past the pad, still on its leg: on for the landing.

BotAirControl by itself, and the straight line when it has no answer
(too high to come down to the landing within its five seconds).

## test a bot falling toward a jump pad steers for the pad until it has been through the pad's area

The pad throws from area 2 to a landing off to the side of area 3.

Dropping in from over area 1, not yet through the pad's area: for the
pad's start (x = 144), not the landing.

Thrown from inside the pad's area: on for the landing.

Down again somewhere else than the landing's area: its way is chosen again.

## test a bot with the map's AAS and no route to its goal makes no move of its own

Two areas with no way between them: it stays where it is, where a
straight line for the goal would have carried it across.

With a walk between them it goes by its route.
