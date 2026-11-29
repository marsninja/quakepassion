# extract

Reading a level graph off a loaded level: its navigation compiled
(`engine/nav/compile.jac`), each area a place sounded against the level
(its floor, the air over it, sky, liquid), its jumps run through the
engine's own player movement (sure only if they land), the falls and leaps
off its ledges run to see where they might land, its movers as gates with
what opens each (the level's own activation graph, as the player bot reads
it), its monsters and supplies as things.

A level read as it is played needs its monsters, items and triggers
spawned, as the game spawns them: openers that are a monster's death or an
item's pickup are found from those.

## EXTRACT_JUMP_REACH

How far over a standing body's top a jump takes it (Quake's 270 units a
second up against 800 of gravity lifts it about 45).

## EXTRACT_TRAIN_REACH

How far beside a train a body gets on or off it: the body's half width
and a short jump.

## ReadOptions

How a level is read: `sims` runs jumps and falls through the player's
movement (what a proof needs; a bot routing a level does not).

## ReadOptions.entities

Things read from the level's entities (for an original not yet
spawned) as well as spawned openers.

## run_body

Run a body through the engine's own player movement from a standing
`origin`, running along `direction` from `run_up` units behind it, jumping
as it passes `takeoff` (none: never), holding the run until it stands again.
Answers where it came to stand, or None (it fell away, or never landed).

## profile_jump

How fast a jump leaves the ground in a game's movement.

## arc_landing

Where a body thrown from `origin` at `velocity` comes down: swept along
its arc a twentieth of a second at a time, sliding along walls it meets,
until it lands on floor it can stand on (or has fallen 1024 units, or two
seconds pass). What might happen off a ledge, not what surely does.

Off a wall: on along it.

## walks_into

Whether area `into` walks straight into area `target`.

## read_level_graph

Read the level graph off a level as loaded.

A long run-up first, then shorter ones (slower at the
takeoff): a full-speed jump carries a body some 200 units
and overshoots a shorter gap a player clears by running
less.

Off every ledge, a run and a running leap each way it is not
walked, wherever they land: what might happen.

Landed well over the place found under it: on what the
navigation, compiled with the movers open, does not
have (a hatch shut over a pool). The fall goes to a
place at that height beside it, else is no way.

## place_at_height

The place a body standing at `point` (its middle) is in or beside: one
whose box reaches it within 32 units across and 4 up or down, the nearest,
of the places that are there with the movers shut (not a mover's own);
0 for none.

## hand_missing_keys

A key a gate wants that nothing in the level gives (Quake II's units
carry keys from map to map): handed over at the start, so the map stands
alone; a level made from it moves the key somewhere of its own.

## sound_places

Sound the level over each place: the air over its middle, whether the
ceiling there is sky, and the top of the liquid it stands in.

A place to swim: its floor is the bottom under it.

## level_sky

Whether the ceiling over a point is sky: a face of the leaf it is in,
drawn with a sky texture and facing down over it (Quake's sky is solid to
every hull, so only its faces say where it is).

## segment_meets

Whether the segment from `a` to `b` passes through a box (its inside,
not only its faces): slab by slab.

## shut_box

Where a mover stands shut (a door), at its top (a lift) or at rest (a
secret door), as the navigation compiler poses it; None when not known.

## body_inside

Whether a body standing anywhere in a place would be inside a box: what
a shut door bars. A body standing on the box (a lift's top, a lowered
bridge) is not inside it.

## body_in_mover

Whether a body standing in a place is in a mover's own brushes as the
level starts it (`hulls`, its parts in the collision): in a doorway, not in
a car's hollow (an elevator whose box takes in its walls and roof). With no
parts known (a secret door), its box has already said so.

A body standing on the place's floor (its middle 24 over it), just
clear of it.

## opener_places_of

The places an opener is done from: the place its point is in, every
place its volume meets (a trigger to stand in, a button to walk into), and
for a shot or a kill every place that sees it within 1024 units.

The area under its point, when a body there reaches the point: a
trigger hung higher over a floor than a jump takes the body is not
touched from that floor.

A trigger no area's box meets (hung over a floor, or across a doorway),
or one known only by its point: the places a body standing in reaches
it from, as a way out's volume is met.

Seen when the line ends at it, or on the solid shot at (a
door thicker than the line's last stretch).

## objective_what

What an objective is done to: a button, a trigger, a key's or another
item's classname, a monster's.

## read_gates

Gates: every mover in the level (door, secret door, lift), the places it
bars when shut, and, for one that bars a player holding nothing (locked,
opened from elsewhere, shot open, a lift held up), its openers.

A door that starts open (Quake's START_OPEN) bars nothing until
something shuts it, unless it is a bridge drawn out when it shuts
(e1m2's to the silver key): read below.

A plat waiting to be fired (Quake's func_plat with a targetname)
waits at the top of its shaft, the shaft under it open.

The places a body would be inside it shut: its doorway. (A mover
stood on, a lift or a floor that lowers, bars nothing.)

A way that passes through it shut (into or out of a place it does
not bar) wants it open too.

A teleporter, a lift or a jump pad does not carry a body
along the line between its ends.
A lift is no way through a secret door shut over its shaft
(e3m1's plat under a slab that slides aside), though it
carries a body past any other gate's box.

Boarding the mover or stepping off it (an elevator car
whose box takes in its walls) is no way through it shut;
dropping down through it (a trapdoor stood on) or rising
up through it is.

A counter's inputs (Quake's trigger_counter, fired once all its
buttons are): each gives a token of its own, and the gate's token
comes with the last of them.

## read_bridges

Bridges: doors that start open and shut into a floor (Quake's START_OPEN
func_door drawn out across a gap). The places standing on one shut are
there only once it has shut: they want what shuts it, the objectives the
bot plans by for a bridge.

One the navigation already rides as a lift (Quake II's doors that
start open and carry a body up a shaft) is a lift, not a bridge.

A body where it shuts to is carried up on it to its top (e3m7's
pit floor that rises when its trigger is touched): a ride, as a
lift's, wanting what shuts it.

## shot_through_gates

A switch shot from places whose every line to it passes through a shut
gate (a cover that slides off it when something else opens it) is shot only
once that gate is open: the opener wants the gate's tokens too.

The gate's own box, a little in from its faces: a line that
ends on the switch behind it passes through.

## TrainLeg

One stretch of a train's route: the box its brushes sweep from one path
corner to the next, and the heights of its top at the two ends.

## train_legs

The legs of a train's route, each corner to the one after it (a corner
the train jumps to, Quake II's teleporting path corner, is a stop of its
own, not swept to).

## train_rider

Whether a body in `place` gets on or off a train along `leg`: standing
over its top somewhere along the leg (on it, or where it rises through: a
floor it lifts a body off), or beside it within a step or a short jump (a
step across, a jump up a barrier's height or down a drop's) with nothing
of the level between.

Across from the place's edge nearest the train to the train's edge,
at the height of the higher of the place's floor and the train's top.

## read_trains

Trains (Quake's func_train): floors that carry a body along their route
from corner to corner. A body that gets on one anywhere along its route
(`train_rider`) is carried to everywhere else along it it gets off, and on
to another train whose route runs beside it at the same height (e3m6's two
platforms passing over a pit); a ride, as a lift's. A train that waits to
be fired is a gate whose openers are what fires it.

Trains whose routes run side by side at one height ride as one.

## add_counter_input

An input of a counter (`hits` maps each to all its counter's inputs):
its own opener, giving its own token, done where it is; answers the tokens
the counter's mover then wants (none when it is no counter's input).

## standing_on

Whether a place is on top of a box: a body standing there has its feet
on the box's top (within a step), over it.

## share_openers

Gates fired by one name open together (Quake's secret doors and doors
sharing a targetname): a gate whose own search found nothing to open it
takes the openers of another fired by the same name.

## opened_with

The keys an objective is done only with: a locked door touched to open
it (one that fires something as it opens).

## objective_hit

The token of one input of a counter: the button's model, else where it
is done.

## counter_hits

For each input of a counter fed by two or more that it needs all of, its
token, mapped to the tokens of all that counter's inputs.

## exit_place_to

Note on `place` that it is a way out to the level `portal` leads to.

## within_reach

Whether a body standing in `place` reaches what `objective` is done at:
its box (or its point), against the body's (24 under and 32 over its
middle) and a jump's height over that.

A body's box spans 24 under its middle and 32 over it: some height
stood at in the place, or jumped to from it, meets the box.

## read_exits

The ways out: the places their volumes meet, and what fires one that is
fired rather than touched. A level with none is an arena.

Fired, not touched (Quake II's target_changelevel): the level
is left from where what fires it is done (touched, pressed,
shot, a foe killed in sight).

A trigger no floor reaches, where a mover carries a body to
it (Quake II base1's lift down into the way out): the
mover's places, a way out once what sets the mover going
is done (the button in the car).

## ridden_places

The places on a gate's mover from which its motion carries a standing
body into `box` (each place's box is where a body's middle can be: the body
reaches 16 across, 24 under and 32 over it).

## read_things

The start, and the monsters and supplies, each in the place it stands
in: from the level's entities as the game would spawn them (the skill the
level was loaded at).

The start a level is entered at without a name (Quake II's
units name the others), else the first.
