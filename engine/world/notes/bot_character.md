# bot_character

A Q3 bot's personality: the botlib characteristics (botfiles/bots/*_c.c)
that drive its aim, reactions and tactics, resolved for the match's skill
level, with the fuzzy item and weapon weights (*_i.c, *_w.c) it chooses
goals and weapons by and the chats (*_t.c) it says.

## CampState

A bot's camping (ai_main.h's ltgtype LTG_CAMP with its teamgoal,
teamgoal_time and camp_time): whether it is camping, the camp spot it goes
to and stays at, until when, when it last began to (or decided not to), and
until when it crouches there (attackcrouch_time). All on the level clock.

## BotCharacter.item_weights

The fuzzy weights and, for each item classname and weapon number, the
weight that rates it (be_ai_goal.c ItemWeightIndex, be_ai_weap.c
WeaponWeightIndex; -1 when the character has none).

## BotCharacter.chats

Chatting (ai_chat.c): the character's initial chats by type, rnd.c's
random strings and its tendencies to chat (CHARACTERISTIC_CHAT_*).

## BotCharacter.reply_chats

Answering what is said: rchat.c's reply chats, syn.c's synonyms and
match.c's match templates. Botlib has one list of each for every bot.

## BotCharacter.camp

Where and until when the bot camps. Like the chat state it lasts the
match: a bot that dies goes back to its spot.

## BotCharacter.accuracy_for

Per-weapon accuracy, falling back to the general characteristic.

## BotCharacter.skill_for

Per-weapon aim skill (projectile leading), falling back to the general one.

## Q3_SKILL_NAMES

ui_spskill.c's names for g_spSkill 1-5.

## bot_skill

Q3's five skill levels from the game's settings (0-4): Easy is I Can Win,
Normal is Bring It On (g_spSkill's default of 2), Hard is Hurt Me Plenty,
Nightmare is Hardcore, and the fifth setting, which Q1 and Q2 play as
Nightmare, is Nightmare!. Bots take the botlib character of that skill.

## bot_handicap

g_bot.c G_AddBot's handicap by skill: 50, 70 and 90 for skills 1-3 and
none above. It becomes the bot's maximum health (ClientSpawn) and scales the
damage it deals (G_Damage).

## MAX_ACTIVATESTACK

ai_main.h MAX_ACTIVATESTACK and MAX_ACTIVATEAREAS.

## ActivateGoal

ai_main.h bot_activategoal_t: something a bot goes to activate to get an
obstacle out of its way. `goal` is where it goes (a button to walk into, a
trigger to stand in, or the spot it shoots from) and `entity` the BSP model
of the button, trigger or door it activates there; `shoot` with `target`
and `weapon` when that takes a shot. `time` is when the bot gives up,
`start_time` when it set out, `origin` where the entity stood then (it has
been hit once it moves), and `areas` the AAS areas of the blocking door,
closed to routing while `areas_disabled`.

## ActivateGoal.enable_areas

ai_dmq3.c BotEnableActivateGoalAreas: open or close the door's areas
to routing.

## ActivateState

A bot's activate goals (ai_main.h activatestack over activategoalheap):
the stack, its top last, and when each entity's goal was last let go
(`used`, the heap's justused_time).

## ActivateState.pop

ai_dmq3.c BotPopFromActivateGoalStack: the top goal is done with and
its door's areas routed through again.

## ActivateState.push

BotPushOntoActivateGoalStack: False when all eight slots are in use.

## ActivateState.clear

BotClearActivateGoalStack.

## ActivateState.going_to

BotIsGoingToActivateEntity: a goal for it is on the stack and has
time left, or one was let go within the last two seconds.

## BotState

What a Q3 bot is doing moment to moment beyond its character (the
bot_state_t of ai_main.h). Its view as BotChangeViewAngles turns it (Quake
degrees, stepped every 50 ms server frame and drawn between frames);
BotAttackMove's strafe, jump and crouch timers; and its AI: the ai_dmnet.c
node it is in (`ainode`), that node's timers on the level clock, its enemy
(`enemy`, bs->enemy) and what it remembers of it, its goals, what it last
killed and what killed it, and the route and travel it moves by. A bot gets a
fresh state each time it respawns, as botlib resets its move and goal
states.

## BotState.ainode

ai_dmnet.c: the node, and the battle node's name ("fight", "chase",
"retreat", "nbg", or "" in the other nodes) for what reads it.

## BotState.last_air_time

The last think the bot had air (lastair_time, BotCheckAir).

## BotState.enemy

The enemy (bs->enemy) and what the bot keeps of it.

## BotState.obituary_serial

BotCheckSnapshot's obituaries: the last seen, and what they said.

## BotState.move_goal

What the AI asks of the body this think: a goal to move to (and its
AAS area), whether to fight in place (BotAttackMove), and where to
look ("movement", "enemy" or "chase").

## BotState.avoid_spots

The spots the bot keeps its way clear of, from its last look at
the world (BotCheckSnapshot's BotCheckForGrenades).

## BotState.obstacles

ai_dmq3.c obstacle handling: the activate goals, the goal area and time
of the last obstacle prediction, when the bot was last not blocked,
which side it walks round things (BFL_AVOIDRIGHT), the move its think
makes round an obstacle (BotAIBlocked's EA_Move, for the frames until
the next think), and what it shoots at to activate something.

## BotState.crouch

What a camping bot asks of its body: to crouch, and where it looks
round for enemies (BotRoamGoal).

## entity_visible

ai_dmq3.c BotEntityVisible for a player's box: the bot's eye sees the
middle of the box (4 units over the origin), or else its bottom or top.

## enemy_view

The field of view BotFindEnemy looks for a new enemy in, in degrees: all
round when the bot was just hurt or the enemy is shooting, otherwise from 90
degrees up close widening to 180 at 810 units.

## bot_aggression

ai_dmq3.c BotAggression: how keen the bot is to fight, from its inventory
(with the enemy's height and distance, BotUpdateBattleInventory) and the
weapon it holds (`weapon`, a weapon number).

## wants_to_retreat

ai_dmq3.c BotWantsToRetreat (free for all): when not keen to fight.

## wants_to_chase

ai_dmq3.c BotWantsToChase (free for all): when keen to fight.

## can_rocket_jump

ai_dmq3.c BotCanAndWantsToRocketJump: a rocket launcher with three
rockets, no quad, 60 health (90, or 40 armor with less) and a character that
likes weapon jumping (at least 0.5).

## bot_travel_flags

The travel flags a bot routes with this think (ai_dmnet.c's bs->tfl):
TFL_DEFAULT, lava and slime while in them (BotInLavaOrSlime) and rocket
jumps when it can and wants to.
