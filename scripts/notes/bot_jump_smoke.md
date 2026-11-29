# bot_jump_smoke

Bots and jump reachabilities (be_ai_move.c BotTravel_Jump). On each map a
lone bot is set down, standing still, at the run start of a sample of the
AAS's jump passages (those a route from there to the passage's far end takes
first) and sent across. A jump counts when the bot stands in the passage's
target area within six seconds, alive; however it got there. For each jump
missed the line gives the areas, the jump's length and rise, how far from
the passage's start and how fast (horizontally/upward) the bot first left
the ground, and where it first came down. `QP_MAPS` names the maps,
`QP_JUMPS` how many jumps to try on each (12 by default), and `QP_TRACE`
one passage ("from>to" areas) to print the bot's position, velocity and
travel for, twenty times a second.

## with entry

Every jump passage a bot can be stood at the run start of, whose
own far end it is routed to by that jump.

No greeting on the way.

Where the bot first left the ground and where it first came
down again, for the jumps it misses.
