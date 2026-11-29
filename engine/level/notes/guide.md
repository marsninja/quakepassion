# guide

The breadcrumb trail: where a player goes next, read off the level's
graph.

From the place the player stands in and the tokens held now (keys carried,
gates open), the solver's plan (`solve.jac`) to the way out. Its first leg, up to the first token it takes (a key, a switch, a
plate, a foe whose death opens something) or else to the way out, is laid
as a trail along the moves' ends, and a wave of motes runs along it
toward that goal, in the goal's colour, each time the player asks (the
`guide` command, bound to G): the plan is made afresh then, from where the
player stands with what is held.

## GUIDE_LOOK_EVERY

How often where the player is, and what is held, is looked at (the plan
is made again when either has changed); how many of a search's states a
step may look at, so a plan never holds up a frame, and how many times that
when the player has asked and waits for the wave; how long a wave's
fountain at the goal lasts; the spacing of the motes and how far along the
trail they are laid; the grid places are found by.

## GUIDE_EXIT_COLOR

The goal's colours (0xRRGGBB): the way out, a foe to kill, a switch, plate
or other thing to do, and keys by the colour in their names.

## Guide

A level's breadcrumb trail: its graph's solver, the places by grid
cell, and the trail as last planned.

## Guide.bridges

The gates that are bridges (doors that start open and shut to make
a floor), by model.

## Guide.carried

The keys carried at some time this level: a key the door it opened
used up (Quake's) is still had, as the graph counts it.

## Guide.route

Each place the trail goes on to, by its point along the trail: the
player walking on along it needs no new plan.

## Guide.job

The search under way, and a new one wanted from `plan_from`.

## Guide.asked

Asked for (the `guide` command): one wave once a plan from where
the player stood is made.

## Guide.prepare

The graph's solver and the grid of places, made on first use.

## Guide.place_at

The place a body at `origin` stands in: the one whose box holds the
point, or a point under it (in the air over a floor, at most `deepest`
down), else 0.

## Guide.held_now

The tokens held now, as the search's mask: keys carried (or carried
before and used up on their door), gates the player would pass (open, or
opening for what is carried), bridges drawn out (shut all the way, where
a body walks on them).

One input of a counter: had once its button has been seen
pressed (the counter keeps the count).

A trigger input, named by where it is: had once it has
fired.

## Guide.search

Run the search under way a step's worth, or begin the one wanted.

The player went on while it was made.

## Guide.lay

The trail from `origin` along `made`: up to its first token taken (or
all the way to the way out).

## Guide.walk_on

The player at `origin` has come to `area` further along the trail:
the trail from there on.

## Guide.aim

The goal from now on: a point, what is done there, its colour.

## Guide.next_text

What to do next, for the HUD: the goal in words and how far along
the trail it is (32 units a metre), or "" with no plan.

## Guide.follow

One step of the guide: the plan made again when the player has come
somewhere it does not lead or what is held has changed (for the HUD's line
on what to do next), and when asked, one wave of motes along it.

In the air, the plan stands from the last floor.

Each mote shows at full strength for most of its life (its alpha
starts over one and is held to one), then fades.

A little fountain at the goal, over the wave's time.

## hit_trigger_fired

Whether the trigger at `where` ("x_y_z", its middle) has fired.

## FollowGuide

Each step of the world, the guide (when there is one) lays its trail
if the player has asked for it.

## guide_level

Give `world` a breadcrumb trail over `atlas`, in place of any it had (a
level with no graph, or an arena, which has no way out to lead to: none).

## guide_crumbs

The motes of a trail: points every GUIDE_SPACING along it from a little
past the player, as far as GUIDE_REACH, a little under the body's middle
(nearer the floor).

## guide_key_words

A key's name in words: "gold key" for key_gold, "blue key" for Quake
II's key_blue_key, "data cd" for key_data_cd.

## guide_color

The colour of a goal by what is done there.
