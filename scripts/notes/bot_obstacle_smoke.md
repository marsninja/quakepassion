# bot_obstacle_smoke

Bots and the doors something else opens (ai_dmq3.c BotAIPredictObstacles,
BotGetActivateGoal, AINode_Seek_ActivateEntity). For every door of a map
that does not open by itself, one bot alone is set down at a spawn point or
item from where its route to another runs into the shut door, and given
that goal. The script reports what the bot first went to activate (a button
to press, a trigger to stand in, something to shoot), when the door opened
and when the bot, with nothing left to activate, got to its goal; a try
fails when it never does. `QP_MAPS` names the maps (q3dm7 and
q3dm11, the ladder arenas with such doors, by default), `QP_SECONDS` how
long each try may take, and `QP_VERBOSE=1` prints the bot twice a second.

## door_shut

Whether the door with BSP `model` is shut.

## with entry

Where a bot may stand and where it may be sent: spawn points and items.

Where a player stands to have the item: its box set down there.

The doors something else opens: those with a targetname or health.

The shortest way between two spots that runs into this door.

Let every door shut again before the try.
