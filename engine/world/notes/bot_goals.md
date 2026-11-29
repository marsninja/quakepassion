# bot_goals

Q3 bot goals after be_ai_goal.c. Every item on the map a bot knows from
items.c is a `LevelItem` node under the world's `BotItems`, with the AAS area
a bot goes to for it (for an item floating in the air, the jump pad that
throws a bot through it). Items thrown by dying players join as level items
that time out after 30 seconds.

A bot picks items with its fuzzy item weights: BotChooseLTGItem rates every
level item it has seen by weight over travel time, skipping those it still
avoids (its last goals, until they respawn), and BotChooseNBGItem does the
same for items within a short detour. Both are `ChooseItemGoal` walks over the
level items. Goals are kept on the bot's goal stack (GoalState).

## AVOID_MINIMUM_TIME

be_ai_goal.c.

## GFL_ITEM

be_ai_goal.h goal flags, and ai_dmnet.c's own for air.

## AREACONTENTS_JUMPPAD_AREA

aasfile.h AREACONTENTS_JUMPPAD: dropped items there are never goals.

## LevelItem

levelitem_t: an item bots know of. `linked` once its entity has been seen
(a powerup is no goal before it first appears); a dropped item's `timeout` is
the clock it is forgotten at.

## BotItems

The level items and the clock their timeouts run on (AAS_Time).

## CampSpot

be_ai_goal.c campspot_t: a spot the map marks for camping (an info_camp
entity), in the AAS area its origin lies in.

## init_camp_spots

be_ai_goal.c BotInitInfoEntities' camp spots: one for every info_camp of
the map whose origin lies in an AAS area (a spot in solid is left out).
Returns how many there are.

## NearestCampSpot

ai_dmq3.c BotWantsToCamp's "find the closest camp spot": the camp spot
soonest reached from the bot's `area` and `origin` with TFL_DEFAULT
(BotGetNextCampSpotGoal over them all), and its travel time in hundredths of
a second.

## BotGoal

bot_goal_t: where a bot is going, with the box it touches the goal in.

## GoalState

bot_goalstate_t: the goal stack and the goals to avoid, by level item
number, until a clock time.

## GoalState.second

BotGetSecondGoal.

## GoalState.avoid_time

BotAvoidGoalTime: seconds the goal is still avoided.

## GoalState.add_avoid

BotAddToAvoidGoals.

## GoalState.reset_avoid

BotResetAvoidGoals.

## item_avoid_time

How long a bot avoids an item it has gone for: the item's respawn time
(at least 10 s, 30 s when it has none), or 10 s for a dropped item.

## item_goal

A goal for a level item.

## resting_goal_area

AAS_BestReachableArea for a resting item: the area of a player's box
dropped from the item's origin to the floor (AAS areas hold player origins).

## floating_item

Whether an item floats clear of the ground: its box traced 32 units down
meets nothing (BotInitLevelItems' test for suspended items).

## add_level_item

be_ai_goal.c BotInitLevelItems: a level item for every item on the map
that items.c knows. A floating item's goal is the jump pad area that throws
a bot through it (`pad_areas`, from AAS_BestReachableFromJumpPadArea); one
no pad reaches is no goal.

## UpdateLevelItems

be_ai_goal.c BotUpdateEntityItems, run as items come and go: a map item is
linked to its entity once that is present; a newly thrown item that has come
to rest becomes a level item for 30 seconds (unless it lies on a jump pad),
and timed-out ones are dropped.

## UpdateLevelItems.update

"if the entity is still moving"

"never go for items dropped into jumppads"

## ChooseItemGoal

BotChooseLTGItem and BotChooseNBGItem. Each level item the bot has seen
is rated by its character's fuzzy weight over the bot's inventory (drawn
within its balance ranges, FuzzyWeightUndecided; a dropped item gets 1000
more), divided by the travel time to it in hundredths of a second times
TRAVELTIME_SCALE. `weights` are the character's item weights and `numbers`
the weight for each item classname. Items the bot still avoids longer than it takes to get
there are passed over. A nearby-goal choice (`max_time` above zero) only
takes items within that travel time from which the long-term goal (`ltg`)
is no further than from here.

## ChooseItemGoal.rate

"if this item won't respawn before we get there"

## choose_item_goal

BotChooseLTGItem / BotChooseNBGItem: push the best item goal, avoided from
now on for its respawn time; False when there is none.

"use the last valid area the bot was in"

## touching_goal

BotTouchingGoal: the bot's box (its origin, -15..15 by -24..32) overlaps
the goal's box.

## reached_goal

ai_dmnet.c BotReachedGoal. An item goal: touching it (then avoided until
it respawns), its spot in sight with the item gone
(BotItemGoalInVisButNotVisible), or standing within its box's width in its
area when not swimming. An air goal: touching it, or air taken within the
last second (`air_time`, lastair_time). Any other goal: touching it.

The middle of the goal's box, as botlib figures it (origin + mins).

## air_goal

ai_dmnet.c BotGetAirGoal for a bot under liquid at `origin`: a box 30
units across and 4 high rises until it meets something solid (at most 1000
units), then drops back until it meets the liquid's surface. The goal is 2
units under the surface, in the AAS area there (BotPointAreaNum: or 10
units up). None when the box starts in liquid up there too (no surface) or
the surface lies in no area.

## jump_pad_area

AAS_BestReachableFromJumpPadArea for a floating item: the jump pad whose
throw carries a player's box through the item's box within three seconds.
Each pad is (`start`, `velocity`, `area`): where its throw starts, botlib's
estimate of the throw (AAS_GetJumpPadInfo, horizontal speed a tenth over the
game's) and the pad's AAS area. Returns the area, or 0.
