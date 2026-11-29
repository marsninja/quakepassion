# plan_player

The player bot: the player's own body played by the level's plan, through
the same `Intent` a keyboard and mouse make (issue #88).

The level graph's solver (`engine/level/solve.jac`) makes the plan: from the
place the bot stands in, with what it holds, every move to the way out and
every token taken on the way (a key picked up, a button pressed, a trigger
touched, a switch shot, a foe killed). The bot walks the plan's chain of
steps: an `Act` walker visits the step under way each frame, and a move is
followed with the Q3 bots' own travel (`FollowRoute`) over the graph's
moves, a token taken by going at its opener's point. What it sees it shoots
with the best weapon held, on its way.

The plan is made again when it no longer stands: the bot is somewhere the
plan did not lead, a token came or went (a door shut again), or a step took
too long. A step that took too long is banned for the rest of the level (the
graph had it wrong there) and printed, so a run of the bot is also a check
of the level's graph: `PLAY failed` for each step that did not work, `PLAY
stuck` when no plan is left, `PLAY finished` on leaving the level.

## PLAY_THINK

ten thinks a second

How fast the bot turns its view, radians a second.

How far it looks for enemies.

How long it may be somewhere the plan did not lead before it plans
again from there.

How long a step may take: a move its time three times over and this
(a lift this much more, for the wait), a token this long once there.

How often one plan may be begun again from the same place and holding
before its first step is banned (a door that shuts before it is
reached, again and again).

## PlanPlayer

The player bot: the level's plan and where it is along it.

## PlanPlayer.begun

How often a plan was begun from each place, holding and first step.

## PlanPlayer.tried

When each step was first set about, since it was last got past:
a step set about again and again (the bot drifting off the plan
and back) is still given only its time.

## PlanPlayer.been

The levels played this run (QP_AUTOPLAY_BEEN adds others): a way
out back to one of them is no way out, unless every one is; and
the places of those ways out in this level.

## PlanPlayer.leap

A running jump under way (0 none, 1 backing up, 2 running, 3 in
the air) and when it began.

## PlanPlayer.menu_notice

The menu message last printed (`App.step` prints each once).

## PlanPlayer.shot_spot

Where a shoot step is shot from (a spot with a clear line), and
the step it was found for.

## PlanPlayer.wants_death

Asked of the game (`App.step`): the `kill` command, for a bot that
lives on (god mode) in a place a body dies in, with no way out.

## PlanPlayer.shot_every

QP_AUTOPLAY_SHOTS=<seconds>: a screenshot that often, into shot_dir.

## PlanPlayer.shot_name

The name of a screenshot due now, or "" (QP_AUTOPLAY_SHOTS).

## PlanPlayer.begin_level

A new level: its graph (the one the breadcrumb trail is laid over)
and the router's mesh over it; the plan made at the first think.

An arena (no way out to make for) or a level with no graph: the
bot hunts over the level's own navigation, if it has one.

## PlanPlayer.area_at

The area the bot stands in: the one at its origin, else one a few
units round it (stood closer to a wall than a floor's area reaches),
else the graph's place under it; 0 when none.

In the air over a floor (a jump's height at most); else, stood on
something that is no place of the graph (a mover's top, a ledge it
left out), the nearest place at or under the body: where the way on
starts from, the travel stepping or dropping down to it.

## PlanPlayer.ways_back

The places of the ways out of this level back to levels already
played (the places their trigger volumes meet); none when every way out
goes back.

The graph says where each way out leads: a place whose every way
out leads back.

## PlanPlayer.replan

Plan from `area` holding `held`, at `origin`.

A body dies here in the game (lava, slime): the level goes
on from that death, as for a player.

The same plan begun again and again from here as a token comes and
goes: its first step is not to be had (a door shut again before it
is reached, each time).

## PlanPlayer.fail

`step` did not work: banned for the rest of the level (for a minute
when a mover was in its way: a door that slid across it may go back),
printed, and a plan made without it.

## PlanPlayer.final_place

The place the plan ends in (its way out).

## PlanPlayer.current

The step under way, or None (the plan done: at the way out).

## PlanPlayer.follow_area

Go on along the plan from where the bot stands: past each move into
`area`, to the step being done from it; off the plan when the plan does
not pass there.

A token is taken round its point, whichever place that is; at
the way out, the plan is done.

Never past a token not yet taken.

## PlanPlayer.go_to

The steps got past are done with.

## PlanPlayer.begin_step

The step under way is set about: its time runs from when it was
first set about.

## PlanPlayer.allowed

How long `step` may take.

## PlanPlayer.route_moves

The route along the plan's moves from the step under way to the next
token taken (or the way out): the travel's waypoints over the mesh's
passages, as `plan_route` lays them. False when a move has no passage
(the step is failed).

## PlanPlayer.saving_shots

Whether to keep the few shots left for a switch the plan shoots
later: a shoot step ahead, and under six shots held for the weapons
that reach.

## PlanPlayer.shooting_spot

Where `target` can be shot from: of the areas within 768 of it, the
nearest to `origin` whose middle at eye height has a line that ends on
what is shot (`solid`, when it is a brush) or a clear one; None when
none near has.

## PlanPlayer.rising_under

The lift, plat or door the bot stands on while it is still going up
or down, or None.

## PlanPlayer.spot_enemy

The nearest living enemy in sight, or None.

## PlanPlayer.leap_over

A running jump over a gap (the route's next passage): back up along
the jump's line to a run-up, run through the takeoff and jump at the
edge, keep on in the air. The command for this frame, or None when no
jump is under way.

Not working out: the route is laid again.

As far back as the floor allows, up to 128 units.

## PlanPlayer.hunt

With no plan (an arena): over the mesh after the nearest living
opponent, the route laid again every second; `intent` takes the move.

## step_words

A step in words, for the log: "move 12->40 jump at 100,200,0", "press
open:5 at 64,320,40".

## travel_words

A travel type's name.

## play_move

A flat world direction `way` as the move asked for with the view at
`yaw`: across and along it, scaled by `share`, with `rise` up or down.

## play_hazard

Whether a stride along `way` from `origin` would take a body over a
drop (no floor within 72 under it) or onto lava or slime.

## play_inside

Whether `point` is within `room` of `box`.

## play_turn

The shortest turn from angle `a` to `b`, radians.

## play_weapon

The best weapon held for something `distance` away: the most damage a
second, without splash up close or in water where it would hurt; 0 when
nothing held reaches.

## exit_boxes

Where an exit is touched: its trigger volume, or (fired, Quake II's) the
boxes of what fires it.

## shot_target

What a shoot step shoots: of the objectives that open its mover, the
shot one nearest the step's point, as its box and whether it is a brush (1;
0 for a trigger with health); None when there is none.

## ammo_near

The nearest pickup that would give ammunition for a weapon held (its
ammunition, or a weapon of that kind carrying some), or None.

## kill_target

The monster whose death a kill step wants: of those whose death fires
what opens the step's mover, the nearest; else the nearest living one to
the step's point.

## Act

This frame's doing of the step under way: a move is followed along the
route, a token taken by going at its opener. It sets the bot's travel (the
heading, a jump) and, for a step that aims (a switch shot), where to look.

## Act.prey

A foe the step wants dead.

## Act.move

Out of every area (closer to a wall than the floor's area
reaches, or on a mover compiled elsewhere): the travel would
call that stuck in solid and stop. Straight for the next
waypoint instead, back into the areas.

The travel has nothing to do (its waypoint counted reached)
while the move is not done: straight for the move's end.

In water at all, a waypoint well below or above is swum to
straight down or up; a floor above the water close by is climbed
onto (swum up against its edge, jumping).

## Act.take

What is shot (a button, a door, a secret door, a trigger with
health: the objective's box).

Nothing held that reaches it with ammunition: fetch some first.

At its middle: a line that ends on a brush model inside what is
shot (a button's own face), or a clear one (a trigger with
health, which a line passes through).

No clear line from here: to the nearest spot that has one (an
area's middle at eye height), found once for the step.

Out of sight or far: after it over the mesh.

Press, pick up, touch: straight at its point, jumping now and
then when it is above or does not come (a plate's trigger hung
over the floor, a button over a step).

Not where gravity is low (a jump there floats for seconds), unless
it is above.

## Act.chase

Over the mesh to `point` (off the plan's moves: after a foe, to a spot
to shoot from, to ammunition), the route laid again every half second.

## Act.head

Head along the flat world direction `heading` at `share` of a run.

## Act.walk_to

Walk straight at `point`.

## PlanPlayer.drive

Fire brings the dead back (respawn, or the level begun again).

The plan, looked at ten times a second: made again when what it
stood on has changed, the step under way followed on from where the
bot is, and a step that has taken too long failed.

No plan to follow (an arena): after the nearest opponent.

The plan done, in its way out: into the level's exit by that place
(onward), else onto the place itself (a car that carries a body to
the exit, a trigger fired by standing there) and held there.

A way back is walked into only when every way out is one
(a side level's).

Walking by a drop or a pool that kills (a walkway over lava): where
the way would take the body over one in a stride, it slows to half and
makes straight for the next waypoint (no corner cut over the edge).

On a lift still going up or down: held still on it, at its middle,
until it stops (stepping off part way drops it back down the shaft).

Stuck on something underfoot or ahead (asking to run, going
nowhere): a jump.

On foot a jump (not where gravity is low: a jump there floats
the body for seconds, off the way); in water up out of it,
against the edge.

Out of breath under water: up for air first.

The view: on the enemy, else on what the step shoots, else where the
travel looks or along the way.

Near enough on it: a body's half width at its distance.

A switch to shoot still ahead and few shots left: kept for it
(unless this foe is what the plan wants dead).

What is shot is small (a button): within ten units of the aim at
its distance, and only with a weapon that reaches it.

Small changes are let be.

A turned view leaves the move pointing where the body faced: keep the
heading in the world, measured against the view after the turn.
