# arena_ladder_walkthrough_tests

Walk Q3's single-player ladder through the real game loop.

Each arena is loaded as the menu loads it and played for QP_SECONDS (default
20) of frames with the player idle in god mode, so the bots fight each
other. Then the player is given the frag limit: the match must end, the
podium and postgame must start, and leaving the postgame must load the next
arena along the ladder. Frame times, bot frags and how far the bots moved
are printed per arena, with any problems at the end.

It is a test, run where the acceptance runs are asked for (support.jac); the
test fails with the problems it found:

    QP_ACCEPTANCE=1 neojac test tests/acceptance/arena_ladder_walkthrough_tests.jac   # QP_LADDER_ONLY=q3dm7,q3dm12 limits it

Frames are a sixtieth of a second of game time each (QP_WALK_DT sets another
step; 0 uses the renderer's frame time).

## mover_note

Where the mover of a bot's leg is and whether the bot is on it: the
mover's place along its axis between the leg's near and far ends.

## idle_items

Why a bot has no item to go for (BotChooseLTGItem): the ways out of its
area by travel type, and how many of the level's items are placed in an
area, weigh anything to it, can be reached from where it stands with its
travel flags, are both, and of those are not still avoided.

## level_items

How many of the map's pickups the bots know as level items with a goal
area (BotInitLevelItems).

## idle_area

The AAS area a bot stands in and how many reachabilities lead out of it
(a bot in an area with none has nowhere to go).

## ladder_names

Arena names in ladder order.

## bot_frags

Total frags scored by bots so far.

## walk_ladder

Each frame is a sixtieth of a second of game time, so QP_SECONDS are
seconds of play whatever pace the display sets (a hidden window is not
held to the refresh rate). QP_WALK_DT=0 plays at the renderer's own
frame time.

Skip the warmup countdown: the bots fight from the first frame.

What each bot dies of and what it spends its time on (the AI node
it is in, frame by frame), for the deaths and idle bots reported.

Where each bot last stood and what it was doing there: the travel
type of its leg (0 with none), or -1 for a fight's own moves.

How it left the ground after that: its velocity on the first frame
in the air (270 up is a jump, a few units down a step off an edge,
anything else a push) and the health it had lost by then.

What moved it there: its AI node, its steering, the travel's own
direction and speed, a sidestep round an obstacle, and whether its
route was being followed (the three lists agree).

A bot on a mover's leg: its last second there, six times a second.

The player has the frag limit: the exit rules, checked every tick
(CheckExitRules), end the match into the podium. Should that not
happen in time, the podium is started directly and reported as
forced.

## next_arena_name

The arena after `name` in `names`, or "" at the end of the ladder.
