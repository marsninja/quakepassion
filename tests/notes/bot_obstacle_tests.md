# bot_obstacle_tests

Q3 bots and what stands in their way (ai_dmq3.c BotAIPredictObstacles,
BotGetActivateGoal, BotAIBlocked; be_ai_move.c BotCheckBlocked).

## door_strip

Eight areas in a row, walked both ways, with area 5 inside the door with
BSP model 1.

## door_map

The map of the door strip: a door (model 1, named "gate") across area 5
and a button (model 2) in area 2, pressed toward -x, that fires the relay
"relay", which opens the door. `health` makes the button one to shoot.

## door_world

The door and button of door_map as the level loads them: the button's
signal fires the relay's, which fires the door's.

## test a route is predicted up to the mover it runs into, and keeps out of areas closed to routing

AAS_PredictRoute: the route from area 1 to area 8 enters the door's.

AAS_EnableRoutingArea: closed, nothing routes through it.

Open again, the tables built before it shut serve as they were.

## test a bot finds the button behind a relay that opens the door in its way

The button entity, to be walked into from its +x side, in area 2.

The door's areas are closed to routing, and the bot has the travel
time to the button and five seconds more.

A button it has been at for over two seconds is passed over.

An open door needs nothing, nor does one that opens by itself.

## test a button with health is shot from where the bot sees it, a door with health at its middle

The button's face is in sight: the bot shoots from where it stands.

BotFuncDoorActivateGoal.

BotSelectActivateWeapon: the machine gun first, the BFG last.

## test the activate stack keeps what a bot is going for and what it just let go

Popped, its door's areas are routed through again; for two seconds
the bot still counts as going for it.

## mover_ahead

A wall of the mover with BSP model 9 two units ahead of the origin along
+x, on the open floor.

## test BotCheckBlocked: a mover or another player within 3 units along the move blocks it

The world itself never blocks, nor does a mover out of reach.

Another player's box 3 units on.

## test a blocked leg runs out ten times as fast, and a bot on a mover without reachabilities is on top of an obstacle

Standing on a mover: the areas here have reachabilities, so it rides.

With none under it the bot is on top of an obstacle and stands.

On another player's head.

## lone_bot

A bot alone in a match on the door strip's floor.

## detour_of

The move a bot's last think made round an obstacle.

## test BotAIBlocked sidesteps what blocks the bot, to the other side when it cannot, and gives a goal up after 0.4 s

A wall along the bot's right (-y): no step that way.

Not blocked: the time is noted.

Blocked by another player moving along +x: the first side is
CrossProduct(hordir, up), -y, into the wall; so the other way round
from now on, this time to the same side and backwards.

Still blocked 0.4 s after it last was not: the long-term goal goes.

Stuck in solid: any direction (BotRandomMove).

## test a bot whose route runs into a shut door goes and presses its button first

BotAIPredictObstacles in Seek_LTG: on to AINode_Seek_ActivateEntity.

Touching the button's box: done, the door's areas open to routing
again, and back by the nearby-goal node to the long-term goal.

A dead bot lets its activate goals go.

## test a Q3 trigger fires for an arena bot standing in it

A campaign monster does not (only Q2's MONSTER triggers do).
