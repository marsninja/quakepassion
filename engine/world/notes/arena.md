# arena

Local free-for-all matches as a graph.

An `ArenaMatch` node links every competitor through a `Competes` edge that
carries the competitor's name and score. Spawn points are `SpawnPoint` nodes.
Walkers credit frags, announce lead changes and end the match at the frag or
time limit, following Q3's g_combat.c scoring, g_main.c exit rules,
g_client.c spawn selection and cg_event.c announcer rules.

## Obituary

EV_OBITUARY, as every client hears it: who died, who killed them (None
for the world) and how, numbered in order.

## ChatLine

A line of chat as every client gets it (g_cmds.c G_Say): who said it,
under what name, and what, numbered in order.

## ArenaMatch.fraglimit

g_fraglimit and g_timelimit (minutes); 0 is no limit. `time_called`
holds the time warnings given (cg.timelimitWarnings).

## ArenaMatch.say

Say something to everyone in the match (bots read these).

## ArenaMatch.announce_death

Announce a death to everyone listening (bots read these).

## Competes.award

The award sprite over the competitor's head (EF_AWARD_IMPRESSIVE,
_EXCELLENT or _GAUNTLET) and the match time it is taken down.

## REWARD_SPRITE_TIME

g_local.h REWARD_SPRITE_TIME: how long an award floats over a player.

## show_award

g_combat.c and g_weapon.c: a new award replaces the one showing over a
competitor's head and stays REWARD_SPRITE_TIME from match time `now`.

## ScoreRow

One line of the scoreboard (CG_DrawClientScore): a competitor, its score
and awards, and its rank counting from 0, `tied` when it shares it
(RANK_TIED_FLAG).

## RankScores

g_main.c CalculateRanks for a free-for-all: every competitor by score,
highest first, ranked by how many score higher, with ties marked.

## place_string

cg_event.c CG_PlaceString: "1st", "Tied for 2nd"... (the scoreboard
colours the place itself).

## credit_impressive

Count an Impressive for a competitor on its Competes edge.

## obituary

cg_event.c CG_Obituary's line for one competitor killing another.

## MatchTick

Advance the match: frag credit on each fresh death, Q3's local sounds,
then the exit rules. `prints` are the lines the server prints to everyone
("Timelimit hit.").

## MatchTick.tally

g_active.c ClientEndFrame: the award sprite comes down in time.

Suicides and world deaths cost the victim a frag.

g_combat.c rewards: two frags within CARNAGE_REWARD_TIME is
Excellent; a gauntlet frag is Humiliation.

player_die raises the gauntlet's sprite first, then Excellent
over it when both are earned.

cg_event.c CG_Obituary: the frag and the new standing.

## MatchTick.score_tied

g_main.c ScoreIsTied for a free for all: the two highest scores are
the same (never with fewer than two playing).

## MatchTick.exit_rules

g_main.c CheckExitRules (the free for all's part). A tied score always
waits for sudden death: neither limit ends the match until someone
leads. Then the time limit, counted from the warmup's end, and with two
or more playing the frag limit.

## MatchTick.end_match

The match is over (LogExit): the highest score wins it.

A win without a single death is Perfect.

## MatchTick.time_warnings

cg_playerstate.c CG_CheckLocalSounds' time limit warnings, each given
once: five minutes left (limits over five minutes), one minute left, and
sudden death two seconds past the limit.

## MatchTick.announce

cg_event.c CG_CheckLocalSounds: lead changes and the last three frags.

## ChooseSpawn

g_client.c SelectRandomFurthestSpawnPoint: rank spawns by distance to the
nearest other competitor and pick randomly among the furthest half.

## ChooseSpawn.rank

SpotWouldTelefrag: skip spots whose box another body overlaps.

## ChooseSpawn.pick

Never land on another competitor when a clear spot exists.

## join_match

Enter the human player into the world's match with Q3's 125 spawn health.
