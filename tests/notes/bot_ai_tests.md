# bot_ai_tests

Q3 bot AI: goals by fuzzy item weights (be_ai_goal.c), the ai_dmnet.c node
graph, and chats (ai_chat.c).

## test bots choose goals by fuzzy item weight over travel time and avoid them after

300 for the armor, far off, beats 50 for health close by.

The chosen item is avoided for its respawn time: the health is next.

Healthy, with both avoided, nothing is worth going for.

A nearby goal must be within its travel time.

## arena_pair

A bot and a rival on an open floor, in a match that names them.

## test an outgunned bot with nowhere to retreat fights it out; an armed one fights

Only a machine gun: BotWantsToRetreat, but with no goal to retreat to
(AIEnter_Battle_SuicidalFight) it fights in place.

With a rocket launcher it picks the launcher by its weapon weights.

With rockets and health to spare it may rocket jump.

## test a bot that killed its enemy says so, standing while it types

Past the game-enter chat window.

A second on: kill_praise or kill_insult, typed for two seconds.

## test a dead bot may say what killed it, and respawns once it has

Two seconds of typing, then the line and the respawn (the game's 1.7 s
have passed).

## strip_world

A strip of eight AAS areas along x in `world`, walkable both ways, with
a heavy armor at its far end (a goal to retreat to).

## test a retreating bot heads for its goal and aims back only when skilled enough

AINode_Battle_Retreat aims above 0.3 attack skill, else looks ahead.

## test at the match's end each bot says how it went, the leader its victory

BotIntermission: the next think enters the intermission and the
end-level line goes out at once (BotChat_EndLevel, BotEnterChat).

It stays there, silent, while the intermission lasts.

## test a match begun after its warmup has its bots seek at once, as Q3's fresh bots do

BotAISetupClient: no ai node, so AIEnter_Seek_LTG; no level_start line
and no standing about when the fight starts.

## test an intermission that ends within the level stands its bots to type the level's opening line

AINode_Intermission once it is over: BotChat_StartLevel (the 25 s
since the end-level line cleared here), typed while standing with the
talk balloon up.

## pool_level

A pool of water over the whole strip, its surface at z = -40 and its
floor at -400.

## test a bot six seconds under water heads for the surface above it

No chatting with liquid over the head (BotValidChatPosition).

BotGoForAir: after six seconds without air, the surface is the goal.

Its head out of the water, it has air: back to the long-term goal.

## test a camper with a rocket launcher goes to a camp spot nearby, stays and looks round, and moves on when its time is up

A perfect camper waits 60 seconds from the last time (or the start).

BotInitInfoEntities: the map's info_camp entities, by AAS area.

Only a machine gun: no camping (BotWantsToCamp's weapons).

The camp spot is the long-term goal now, not the item.

At the spot the bot stands, looking round, and crouches as its
character likes; it stays for all its thinks.

A respawn keeps it camping (the state lasts the match); its time up,
it goes for items again.

Not a camper: never.

## answering

A bot that answers "weird" and "odd", with match.c's chat line template.

## test a bot answers what a player says, after reading it, standing while it types

The console's `say` reaches every bot through the match. A bot answers
three times in four when it is the only bot (1.5 / (NumBots + 1)).

Not read yet: a chat line takes one to two seconds.

Its own line reached the match too, and it does not answer itself.
