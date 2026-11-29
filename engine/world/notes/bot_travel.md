# bot_travel

How a Q3 bot travels its AAS route, travel type by travel type, after
be_ai_move.c. Most passages only need the bot to head for the next waypoint
(a jump's launch is applied at its takeoff point), and a swimming bot swims
straight for it; rocket and BFG jumps, ladders, water jumps, elevators and
bobbing platforms each have their own BotTravel_* and BotFinishTravel_*
rules, followed here every frame. The result is botlib's
bot_moveresult_t: the direction and speed to move (EA_Move), a jump, an
attack and the weapon it needs, a view the movement sets, and whether the bot
is waiting for a mover.

## TRAVEL_JUMP_SPEED

bg_public.h DEFAULT_GRAVITY and JUMP_VELOCITY; be_ai_move.c's sv_maxbarrier
for walking off a mover and sv_maxstep (bg_pmove.c's STEPSIZE).

## TravelPhysics

The gravity bots predict their jumps and falls by: DEFAULT_GRAVITY,
or the level's own (Quake's e1m8), set as a bot reads a level.

## TravelResult

be_ai_move.c bot_moveresult_t for one frame. `direction` and `speed` are
EA_Move's (400 is full speed); `view_set` asks for the ideal view `yaw` and
`pitch` (Quake degrees, pitch down positive; MOVERESULT_MOVEMENTVIEWSET);
`weapon` is the weapon the movement needs (MOVERESULT_MOVEMENTWEAPON);
`waiting` that the bot waits for a mover (MOVERESULT_WAITING); `air_control`
that the bot steers through the air to its landing; `crouch` that it ducks
(EA_Crouch); `failure` that the leg
timed out and the route has to be planned again. `blocked` says something
other than the world stands in the bot's way (BotCheckBlocked): the mover
with BSP model `block_model`, or another player when that is 0; `on_top`
that the bot stands on it (MOVERESULT_ONTOPOFOBSTACLE); `in_solid` that the
bot is in no AAS area at all (RESULTTYPE_INSOLIDAREA).

## TravelResult.speed_scale

The share of full running speed EA_Move's speed asks for
(BotInputToUserCommand scales 400 to a full 127 move).

## reachability_time

be_ai_move.c BotReachabilityTime: seconds a bot may spend on a passage
before giving it up.

## special_travel

Passages that need more than heading for their waypoint.

## flat_toward

Horizontal unit direction and distance from `origin` to `point`.

## angle_gap

q_math.c AngleDifference folded to [-180, 180).

## yaw_of

Vector2Angles' yaw of a horizontal direction, in degrees.

## pitch_of

Vector2Angles' pitch of a direction, in Quake degrees (down positive).

## bodies_overlap

Whether a player's box at `origin` overlaps another player's at `other`
(bg_public.h's 30 by 30 by 56 box about each origin).

## check_blocked

be_ai_move.c BotCheckBlocked: whether something other than the world
stands within 3 units of the bot along `direction`. The bot's box is traced
with its bottom raised a step and its top lowered 10 units when the
direction is not steep, against the map's movers and the boxes of the other
players at `bodies` (their origins). Sets `result.blocked` and what blocks:
the mover's BSP model, or 0 for a player.

## gap_distance

be_ai_move.c BotGapDistance: how far ahead along `direction` the floor
falls away, 0 when it does not within 100 units. The crouching player's box
is dropped onto the floor every 8 units; a landing more than a step and 8
units under the last is a gap, unless water lies 20 units under it (bots
walk into pools). With no floor within 60 units under the bot itself the
answer is 1.

## JumpLanding

Where a predicted jump ends (be_aas_move.c aas_clientmove_t): the point,
the velocity there, the tenths of a second it took, and what stopped it:
the ground, a landing hard enough to hurt, or a liquid at the feet (1
water, 2 slime, 3 lava). `frames` is 30 when nothing did.

## predict_jump

be_aas_move.c AAS_PredictClientMovement as BotWalkInDirection asks it
about a jump from the ground along `direction`: tenths of a second, three
seconds at most (PREDICTIONTIME_JUMP). The first frame takes the ground's
friction off the bot's `velocity`, jumps (270, less the frame's gravity,
plus 5 a frame "for safety") and accelerates toward the direction as in the
air (phys_airaccelerate 1, to 320); the rest fly under gravity. Each frame
sweeps the player's box, clips the velocity off what it hits and steps up
19 units onto what a wall carries (not within two frames of the jump). It
ends on the ground (AAS_OnGround, 10 units under the box), on a hit that
takes more than 632 units a second off the fall (SE_HITGROUNDDAMAGE), or
with a liquid 22 units under the origin once the bot rises at no more than
100 units a second.

BotWalkInDirection lifts the origin 0.5, the prediction 0.25 more.

The velocity a frame, as the original keeps it.

"delta = delta * 10; delta = delta * delta * 0.0001".

## goal_area_speed

be_ai_move.c BotMoveInGoalArea's speed: in its goal's area a bot slows
over the last 100 units (4 a unit) and stops within 2.5.

## travel_swim

Swimming toward `point` (BotTravel_Swim, and walking or moving in the
goal area with MFL_SWIMMING): straight at it, up or down, looking along the
way (MOVERESULT_SWIMVIEW).

## view_forward

The forward vector of a view of `yaw` and `pitch` (Quake degrees, pitch
down positive).

## travel_water_jump

BotTravel_WaterJump: look 15 units above the far end, give or take up to
40 at random (`roll`, a crandom() in -1..1), and swim forward
(EA_MoveForward): along the view the bot has now (`view`), which turns
toward the one it wants; without one, along the wanted view. Within 40 units
of the far end it moves up too (EA_MoveUp), so the pmove's water jump
(PM_CheckWaterJump) lifts the bot out once it faces the ledge at waist
depth.

## finish_water_jump

BotFinishTravel_WaterJump, for a bot that has left the water's surface
with its feet still in it (`wet`): on for the far end, aiming 70 units above
it with up to 10 units of random error each way (`rolls`, three crandom()s),
looking where it goes. Out of the water altogether it makes no move.

## air_control

be_ai_move.c BotAirControl: predict the fall in tenths of a second; once
it would drop below `goal`, steer for the goal from that landing point, at a
speed of 13 a unit up to 32 units off. None when the bot will not come down
to the goal's height within five seconds.

## fall_speed

be_aas_move.c AAS_HorizontalVelocityForJump for a fall (no jump): the
horizontal speed that carries a body dropping from `start` to `finish`, or
None when `finish` is higher or the speed would be over phys_maxvelocity
(320).

## travel_walk_off_ledge

BotTravel_WalkOffLedge on the ground. Further than 48 units from the
ledge the bot walks for the passage's start, at full speed, or slowing over
the last 64 units when the drop is straight down (its two ends within 20
units of each other level). Within 48 units it heads for the far end: at
100 when the drop is straight down, otherwise at the speed that carries the
fall there (full speed when there is none).

## finish_walk_off_ledge

BotFinishTravel_WalkOffLedge in the air: steer for a point 16 units past
the far end along the bot's way there (BotAirControl), or straight for the
far end when the fall will not bring it down to that height.

## finish_jump_pad

BotFinishTravel_JumpPad: thrown by the pad, the bot steers for the
passage's far end (BotAirControl), or straight for it when its fall will not
bring it down to that height.

## approach_jump_pad

A bot in the air on its way down to a jump pad it has not touched: in
BotMoveToGoal's air half it is still on the way it came, which ends at the
pad, so it steers for the pad's start (BotAirControl).

## came_through

BotMoveToGoal's "special handling of jump pads" for a bot in the air:
whether it has been in `area` over its last two think times, by the areas
on the line back along its velocity (AAS_TraceAreas).

## mover_box

The world box of the mover with BSP `model` right now: its model bounds
moved by the offset its collision hulls carry (AAS_BSPModelMinsMaxsOrigin
and AAS_OriginOfMoverWithModelNum). None when the map has no such mover.

## on_mover

be_ai_move.c BotOnMover: whether the bot at `origin` stands on the mover
with BSP `model`: within its bounds (16 units of slack) and with that model
the first thing under its feet.

## mover_bottom_center

be_ai_move.c MoverBottomCenter: the middle of the mover's top at the
height of the passage's start.

## bob_position

The centre of a bobbing platform along its bobbing axis right now.

## approach

Step toward a point, slowing within reach of it: EA_Move's speed is
`rate` a unit of distance up to `cap` units away (the "400 - (400 - n *
dist)" of be_ai_move.c).

## travel_weapon_jump

BotTravel_RocketJump / BotTravel_BFGJump on the ground: walk to the
passage's start looking straight down, and once there with the view down
(within 5 degrees) jump, fire and run for the far end.

## finish_weapon_jump

BotFinishTravel_WeaponJump: through the air, steer for the landing.

## travel_ladder

BotTravel_Ladder: face up (or down) the ladder toward the far end and
move forward.

## BODY_REACH_BELOW

How far a brush grown by the player's box (and a unit more) reaches round
it: an origin inside the grown box touches the brush. Below and beside,
and above.

## compass

`count` flat directions evenly round, the first along x.

## over_footprint

Whether `origin` is over the flat footprint `lo`..`hi`.

## soonest_out

Of `ways` (flat directions), the one that leaves the flat box `lo`..`hi`
soonest by a clear way (room traced out to at most `cap`), else the one with
the most room; None when there are no ways.

## out_of_footprint

The way out from under a mover's footprint (grown by the player's box):
of eight ways, the one that leaves it soonest with clear room to do so,
else the one with the most room; straight away from its middle when
there is no collision to ask.

## board_mover

The approach to a mover shared by BotTravel_Elevator and
BotTravel_FuncBobbing while the bot is not on it. Near the far end, walk
there; while the mover is away (`ready` false), wait at the passage's
start; otherwise step onto the middle of the mover, or first to the start
when that is nearer.

Waiting, clear of where it comes down: a body under its edge
stops it and sends it back up (plat_crush).

A margin past that, held still: stepping back in turns it back.

## ride_mover

On the mover, BotTravel_Elevator and BotTravel_FuncBobbing: once it has
carried the bot to the far end (`arrived`) walk off toward the passage's
end; until then stand on its middle.

On its middle, waiting to be carried there.

## travel_elevator

BotTravel_Elevator on the ground and BotFinishTravel_Elevator in the air.
A plat is ready to board when its top is below the passage's start
(MoverDown); a bot on it waits until it is within a step of the far end.

## travel_funcbob

BotTravel_FuncBobbing on the ground and BotFinishTravel_FuncBobbing in
the air. The platform is at this passage's near end when its centre is
within 16 units of it, and has carried the bot across within 24 units of the
far end (BotFuncBobStartEnd).

## FollowRoute

One frame of BotMoveToGoal along an AAS route for a bot at eye `bot.pos`.
Waypoints are done on reaching them or on entering their target area; a
special passage is done on entering its target area and runs its own travel
until then. A jump's launch is applied from the ground at its takeoff (the
returned `launch`). Each passage set out on goes on the bot's avoid list
(`avoid`). A passage the bot has spent longer on than BotReachabilityTime
allows is given up and the route emptied, to be planned again from where the
bot is; it fails only when no way is found then.

## FollowRoute.on_obstacle

BotMoveToGoal's first test, for a bot on the ground on top of
something that is not the world (BotOnTopOfEntity, 3 units under it). A
plat or bobbing platform with reachabilities carries it. On another
mover with no reachability area under the bot, or on another player, the
bot is blocked on top of an obstacle and makes no move of its own.

## FollowRoute.ducks

Whether the bot ducks on this leg. BotTravel_Crouch ducks all along
a crouch reachability; BotTravel_Walk within 20 units of a walk into an
area only the crouching box fits (no PRESENCE_NORMAL). A ducked player
also stays ducked while there is no room to stand (bg_pmove.c
PM_CheckDuck), which `ducked` and the standing box at `origin` tell.

## FollowRoute.heading

A leg's own move with BotCheckBlocked along it: a blocked leg runs
out ten times as fast ("ms->reachability_time -= 10 * ms->thinktime"),
and a bot standing in an area without reachabilities also checks what
is under it (checkbottom).

## FollowRoute.crandom

be_ai_move.c's crandom(), from the bot's own dice (0 without them).

## FollowRoute.at_takeoff

Whether the waypoint ahead is a jump's takeoff.

## FollowRoute.jump_due

A jump's takeoff counts as reached within 24 units of the jump's
start (BotTravel_Jump's "if (dist1 < 24) EA_Jump"), a barrier jump's
within 9 (BotTravel_BarrierJump's "if (dist < 9)").

## FollowRoute.travel

"if ( !ms->areanum )": stuck in solid.

A teleporter's way is done when the bot comes out of it, not on
coming near its edge: short of the trigger, nothing carries it.

BotTravel_Jump jumps up to 24 units short of the start:
the launch is the one that lands from where the bot is.

"set a timeout for this reachability" and "add the reachability to
the reachabilities to avoid for a while".

"if the goal area changed or the reachability timed out": the bot
needs a new reachability, so its way is chosen again from here.

On the ground or swimming the water jump itself; in the air
its finish (BotMoveToGoal's two halves).

A bot riding the mover keeps its passage (the special elevator
case of BotMoveToGoal gives it five more seconds).

MFL_SWIMMING: the bot swims (AAS_Swimming, its waist in liquid).

Thrown and down short of the far end: "the area changed",
so its way is chosen again.

BotTravel_JumpPad: "first walk straight to the
reachability start".

The pad's passage is the one a bot in the air finishes once it
has come through the pad's own area.

BotTravel_Walk: "first walk straight to the reachability start",
and on to its end from within 10 units of that. The straight line
from anywhere in an area to the far end can leave both areas (off
a walkway's corner); by the start it cannot.

The last leg is in the goal's own area (BotMoveInGoalArea).

BotTravel_Teleport: half speed for the last 30 units.

BotTravel_Walk: slower up to a gap ahead (looked for at the
bots' think rate).

BotTravel_BarrierJump: slowing up to the barrier.
