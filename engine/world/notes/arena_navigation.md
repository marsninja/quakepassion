# arena_navigation

Arena bots' contacts with items and teleporters and jump pads, and the
level's bot navigation set up at load: the jump pads' throws, the level items
bots aim for (bot_goals.jac) and their travel tables. Bots choose their goals
in their AI (bot_ai.jac).

## ArenaContactIndex

Authored contacts are static; bucket membership is built once for each world.
Entries hold live nodes, so pickup respawns and disabled portals remain current.

## ArenaContactIndex.prepare

Dropped items come and go; the index is rebuilt when they do.

Every cell a touching body's origin can be in (touch_reach
spans at most 64 either way across, Q1 health and ammo).

## prepare_arena_links

Set up the level's bot navigation as it loads: where each teleporter and
jump pad is entered (the floor under its trigger), the level items bots aim
for with their goal areas (be_ai_goal.c BotInitLevelItems; a floating item's
is the jump pad that throws a bot through it, AAS_BestReachableFromJumpPadArea)
and the travel tables to them, built now rather than in play.

AAS_GetJumpPadInfo: where each pad's throw starts, the throw as botlib
estimates it (the horizontal speed a tenth over the game's) and the
pad's area.

## ArenaNavigationTick

Contacts use the shared gameplay walkers so teleport cooldowns, launch speeds,
item capacities and pickup availability have one implementation.

## ArenaNavigationTick.begin

Tables for new goals (dropped weapons, chased foes) build a budget
at a time, once per tick.

## ArenaNavigationTick.navigate

Item timers are advanced once by the main world tick. Actor
contacts collect active items without advancing respawns.
