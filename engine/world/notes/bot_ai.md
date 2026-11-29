# bot_ai

Q3 bot AI after ai_dmnet.c and ai_dmq3.c BotDeathmatchAI. The AI's
states are nodes of a graph, `AINode`s under the world's `BotBrain`, linked by
`Leads` edges wherever ai_dmnet.c switches from one to another: seek a long
term goal, seek a nearby goal, go and activate what opens a door in the way,
battle (fight, chase, retreat, nearby goal), stand (while typing a chat line)
and respawn. Every think (10 Hz,
bot_thinktime) a `BotThink` walker enters the bot's current node and runs it;
a node that switches walks on to the next and runs it at once, as AINode_*
returning qfalse does, up to MAX_NODESWITCHES. At the match's end every bot
goes to the intermission node, saying how the match went.

Before the nodes run, the think updates the bot's inventory for its fuzzy
weights (BotUpdateInventory) and reads the obituaries every client hears
(BotCheckSnapshot). The nodes pick goals (be_ai_goal.c), weapons, aim and
attack moves, and chat (ai_chat.c). What they decide is handed to the body:
the goal to move to (the combat tick routes to it over the AAS), whether to
fight in place, where to look and when to fire (BotTactics).

## BOT_THINK_TIME

ai_main.c bot_thinktime and ai_dmnet.c MAX_NODESWITCHES.

## AINode

A state of the bot AI (an ai_dmnet.c AINode_*).

## Leads

A switch ai_dmnet.c makes from one node to another.

## BotBrain

The AI's state graph, one per world, shared by every bot.

## build_bot_brain

The ai_dmnet.c state graph: its nodes and the switches between them.

A dead bot goes to respawn from any node (AIEnter_Respawn), and
the seek and battle nodes to the intermission when the match ends
(AIEnter_Intermission).

## BotThink

One think of one bot (BotDeathmatchAI's node loop): enters the bot's
current node and follows its switches.

---- node switching -------------------------------------------------

---- what the nodes ask about --------------------------------------

---- obstacles (ai_dmq3.c) -------------------------------------------

---- chat (ai_chat.c) -----------------------------------------------

---- the nodes (ai_dmnet.c AINode_*) --------------------------------

## BotThink.enter

Switch to the node `name` (its AIEnter_* bookkeeping) and return it to
visit when it runs this think too (`run`, AINode_* returning qfalse).

AIEnter_Battle_Fight: BotResetLastAvoidReach.

A dead bot, or one at the intermission, lets its activate goals go
(BotClearActivateGoalStack).

## BotThink.enter_respawn

AIEnter_Respawn: the goals are forgotten and the bot may say something
about its death, respawning once it has (or in 1-2 seconds).

The game lets a player respawn 1.7 s after death at the soonest; the
bot respawns once it is done (EA_Respawn in AINode_Respawn).

## BotThink.enter_intermission

AIEnter_Intermission: the bot's goals and enemy are forgotten
(BotResetState) and it may say how the match went, at once (BotChat_EndLevel,
then BotEnterChat without typing).

## BotThink.sees

BotEntityVisible from the bot's eye to another player (all round).

## BotThink.enemy_visible

The enemy still in sight: checked once a think.

## BotThink.find_enemy

ai_dmq3.c BotFindEnemy: the enemy the combat tick's look found (in the
bot's view, within its alertness' reach, only closer than `current`)
becomes the bot's, with its reaction time running from now (or two
seconds ago when it replaces a living enemy).

## BotThink.note_enemy_spot

Remember where the enemy is when its spot is in an AAS area with
reachabilities (lastenemyorigin, lastenemyareanum).

## BotThink.battle_inventory

BotUpdateBattleInventory.

## BotThink.choose_weapon

BotChooseWeapon.

## BotThink.aim

BotAimAtEnemy: the aim point, and the view toward it.

The enemy's motion is remembered every half second.

## BotThink.travel_flags

The travel flags of this think (bs->tfl).

## BotThink.origin

The bot's origin (its feet).

## BotThink.reached

ai_dmnet.c BotReachedGoal.

## BotThink.liquid_at

The liquid at a point (AAS_PointContents' water, slime and lava), none
without a level to sample.

## BotThink.choose_item

BotChooseLTGItem / BotChooseNBGItem through the level items.

## BotThink.wants_to_camp

ai_dmq3.c BotWantsToCamp (the free for all's part; the team goals
that rule camping out are not played). A camper (CHARACTERISTIC_CAMPER
of 0.1 or more) not camping already, and not within 60 seconds of the
last time (300 seconds less for each whole point short of a perfect
camper, so only the keenest wait at all), goes to camp as often as its
character likes when it is keen to fight (BotAggression of 50), holds a
rocket launcher, or a railgun or BFG with 10 shots, and a camp spot is
within 150 hundredths of a second (TFL_DEFAULT). BotGoCamp then has it
camp for 120 to 315 seconds by its character, a perfect camper for good.
The rocket test is the original's, which never looks at the rockets
("inventory[INVENTORY_ROCKETS < 10]").

## BotThink.roam_goal

ai_dmq3.c BotRoamGoal: somewhere to look, up to 900 units off along x
and y and 96 up or down, at least 200 units away with nothing in
between, over a floor that is not lava or slime; the tenth try whatever
it is.

## BotThink.camp_goal

ai_dmnet.c BotGetLongTermGoal's LTG_CAMP while the bot is not
retreating: the camp spot is its goal until the camping time is up.
Within 60 units of it the bot has no goal to move to (False): it stands
there, looks round for enemies now and then (BotRoamGoal), crouches as
its croucher characteristic likes (never within 5 seconds of the last
time, never swimming), and gives the spot up when its eyes are under a
liquid.

## BotThink.long_term_goal

ai_dmnet.c BotLongTermGoal for a free for all: a camping bot's camp
spot unless it retreats (`retreat`), and otherwise
BotGetItemLongTermGoal: the goal on top of the stack, or a new one every
20 seconds, when the current one is reached or when there is none.

"the bot gets sorta stuck with all the avoid timings"

## BotThink.nearby_goal

ai_dmnet.c BotNearbyGoal: air when the bot needs it (BotGoForAir), or
an item worth a detour of `range` hundredths of a second, pushed over the
long-term goal.

## BotThink.go_for_air

ai_dmnet.c BotGoForAir: a bot six seconds without air heads for the
surface above it (BotGetAirGoal), or else for the nearest worthwhile item
out of the liquid, passing over those in it.

## BotThink.move_to

Move toward a goal this think (BotMoveToGoal): the combat tick routes
to it over the AAS.

## BotThink.movement_failed

Whether the bot's movement failed since the last think (no route to
its goal, or a passage timed out): moveresult.failure, taken once.

"reset the avoid reach, otherwise bot is stuck in current area"

## BotThink.attack_move

BotAttackMove.

## BotThink.activate_goal

ai_dmq3.c BotGetActivateGoal for the mover with BSP `model`: what the
bot has to activate to get it out of its way, found by a FindActivator
walk over the level's activation graph; None when there is nothing to
activate. The door's areas, closed to routing while the search ran, are
opened again when it found nothing.

## BotThink.go_for_activate_goal

ai_dmq3.c BotGoForActivateGoal: the goal goes on the activate stack,
with ten seconds to do it in when it has no time of its own, and the bot
is to enter the activate node; False (the door's areas open again) when
the stack is full.

## BotThink.predict_obstacles

ai_dmq3.c BotAIPredictObstacles: when the goal changes, and every six
seconds, follow the route to it for up to 100 passages or 10 seconds
(AAS_PredictRoute). If it runs into a mover that something has to open,
the bot goes for that first; True then, and the bot switches to the
activate node.

## BotThink.random_move

ai_dmq3.c BotRandomMove: a step in a random direction, to get out of
where the bot is stuck.

## BotThink.ai_blocked

ai_dmq3.c BotAIBlocked, from the movement's result since the last
think. A bot stuck in solid steps somewhere at random. A bot stopped by
a mover it may activate (`activate`, the seek nodes) looks for what
opens it and goes for that (BotGetActivateGoal), and that is all unless
it stands on the mover or in an area without reachabilities. Otherwise
it sidesteps: to one side of its move, or when it cannot step there
(BotMoveInDirection) to the same side and backwards, turning to the
other side for the next time (BFL_AVOIDRIGHT). Blocked for over 0.4
seconds, a seeking bot gives its goal up.

CrossProduct(hordir, up).

## BotThink.rivals

The competitors other than this bot, with their names.

## BotThink.name_of

ClientName for a player (the scoreboard name), "" for the world.

## BotThink.others_playing

BotNumActivePlayers > 1.

## BotThink.random_opponent_name

BotRandomOpponentName.

## BotThink.visible_enemies

BotVisibleEnemies: any living opponent in sight.

## BotThink.valid_chat_position

BotValidChatPosition: no powerup running, no lava or slime at the feet
and no liquid over the head, and standing on the world (not a mover or
another player).

## BotThink.may_chat

The ai_chat.c gate every chat shares: not within 25 seconds of the
last line, as likely as the character's `tendency` (scaled by `scale`),
and someone to hear it.

## BotThink.say

BotAI_BotInitialChat, and the chat time noted (lastchat_time).

## BotThink.enter_chat

BotEnterChat: the typed line goes out as `say`, with talk.wav.

Everyone in the match hears it, the other bots too.

## BotThink.hear_chats

BotQueueConsoleMessage for what has been said in the match since the
bot last looked: each line as G_Say sends it, the name, the escape
character, a colon and the text.

## BotThink.bot_count

NumBots: the bots in the match, this one included.

## BotThink.check_console_messages

ai_dmq3.c BotCheckConsoleMessages for chat lines: each takes the bot
1 to 2 seconds to read (none when ten are waiting). What was said has
its white space unified and its synonyms replaced. A line that is a
command or game message (BotMatchMessage: match.c's entered-the-game,
team command and flag templates) gets no answer, nor does a team
message or the bot's own. Otherwise, when the bot is not typing already
and stands somewhere it may chat, it answers as likely as 1.5 over the
number of bots plus one and its CHARACTERISTIC_CHAT_REPLY: BotReplyChat
types the answer (True) and the bot stands to type it. A dead bot does
not answer (in Q3 it may, standing dead while it types).

## BotThink.chat_enter_game

BotChat_EnterGame.

## BotThink.rankings

The competitors' names and scores, the bot's own included, in the
match's order (the clients BotIsFirstInRankings and the rest look at).

## BotThink.score

The bot's score (PERS_SCORE).

## BotThink.ranked_name

BotFirstClientInRankings / BotLastClientInRankings: the first player
with the best (or worst) score, as bots write names.

## BotThink.chat_start_level

BotChat_StartLevel: as likely as the character's start and end level
tendency, with someone to hear it.

## BotThink.chat_end_level

BotChat_EndLevel: victory for the leader (no one scored more), defeat
for the last (no one scored less), and otherwise a word on the match.

## BotThink.chat_random

BotChat_Random (in Seek_LTG).

## BotThink.chat_kill

BotChat_Kill.

## BotThink.chat_enemy_suicide

BotChat_EnemySuicide.

## BotThink.chat_death

BotChat_Death, from how the bot died.

## BotThink.chat_hit_talking

BotChat_HitTalking: hurt while typing.

## BotThink.chat_hit_no_death

BotChat_HitNoDeath: hurt and still standing, the attacker out of sight.

## BotThink.chat_hit_no_kill

BotChat_HitNoKill: a hit on the enemy, which lives on out of sight.

## BotThink.seek_long_term_goal

AINode_Seek_LTG.

A taunt now and then just after a kill (EA_Gesture).

"if the movement failed": a new long-term goal next think.

"check if the bot wants to camp"

## BotThink.seek_nearby_goal

AINode_Seek_NBG.

"check for new nearby items right away"

## BotThink.seek_activate_entity

AINode_Seek_ActivateEntity: on the way to what opens a door in the
bot's way. A goal to shoot is shot once its target is in sight, with
the weapon BotSelectActivateWeapon picks, and is done when the thing shot
moves; a goal to touch is done when the bot touches it; either is given
up when its time runs out. The next goal on the stack gets ten seconds;
with none left the bot is back to its nearby goal. An enemy ends it.

"if the shootable entity is visible from the current position":
act_bot fires once the weapon is up and the aim close.

"if the entity the bot shoots at moved"

"if the activate goal has been activated or the bot takes too long"

## BotThink.battle_fight

AINode_Battle_Fight.

"if there is another better enemy"

An invisible enemy that is not shooting is easily lost.

BotAIBlocked: an attack move's result is never blocked.

## BotThink.battle_chase

AINode_Battle_Chase.

## BotThink.battle_retreat

AINode_Battle_Retreat.

"battle retreat: no way out" (AIEnter_Battle_SuicidalFight)

## BotThink.battle_nearby_goal

AINode_Battle_NBG.

## BotThink.stand

AINode_Stand: typing a chat line, then saying it.

## BotThink.respawn

AINode_Respawn: dead, perhaps saying something, then back in.

The intermission brings the dead back (BeginIntermission).

EA_Respawn: back in once the game allows it.

## BotThink.intermission

AINode_Intermission: waiting out the intermission, then standing a
moment, typing the level's opening line if it has one
(BotChat_StartLevel). As in Q3, a level's start never gets here: a new
level (or map_restart) sets its bots up afresh in Seek_LTG
(BotAISetupClient, BotResetState), so only an intermission that ends
within the level does.

## read_obituaries

ai_dmq3.c BotCheckSnapshot's EV_OBITUARY: what the bot killed, what
killed it, and whether its enemy killed itself.

## BotTactics

Every Q3 bot, every frame (ai_main.c BotAIStartFrame): BotDeathmatchAI
when its think is due, then what it does between thinks (act_bot: its view
and trigger). It also keeps the level items current (BotUpdateEntityItems) on
the level clock the AI runs by. `level` answers what liquid is where (air
goals, chat positions); `intermission` is BotIntermission, the podium after
the match, when bots think but neither move nor act.

## BotTactics.begin

ai_dmq3.c BotCheckForGrenades: every live grenade, where its flight
began or last bounced (pos.trBase).

## BotTactics.think

Bots join at different moments, so their thinks fall on
different frames (each keeps its own bot_thinktime phase).

A fresh state (a new bot or a respawn): what came before is
history.

What was said before the bot joined never reached it.

BotUpdateInventory, BotCheckSnapshot and BotCheckAir.

BotCheckSnapshot: the avoid spots are cleared and every
grenade is one again, 160 units round (AVOID_ALWAYS).

BotCheckConsoleMessages: an answer to what was said is typed
standing (AIEnter_Stand).

"if the bot entered the game less than 8 seconds ago"

ClientIntermissionThink clears the talk balloon (EF_TALK).

## BotTactics.apply

Hand the think's decisions to the body: the goal the combat tick
routes to (at the bot's eye height over the goal, in the goal's AAS
area), the movement weapon, and whether it is on the move at all.

MOVERESULT_MOVEMENTWEAPON: the movement's weapon (a rocket jump's).
