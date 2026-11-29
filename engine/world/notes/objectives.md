# objectives

What a player has to make happen to get by a mover: the objectives read
off the level's own activation graph, which the level graph's openers are
made of (`engine/level/extract.jac`).

A mover that is not where a traveller needs it and will not come by itself
(a door that opens by a button, a floor lowered by a switch, a door locked
by a key) wants an objective first:

- a key to pick up (Quake's silver and gold keys, Quake II's keys);
- a door or button to shoot (one with health);
- something that fires the mover: found by the `FindActions` walker, which
  goes backwards over the `Targets` edges into the mover's `Signal` (and the
  `Activates` edges of the triggers that fire it directly), through relays,
  delays and counters, to what a player can do: a button to press, a
  trigger to stand in or shoot, a monster to kill, an item to pick up.

An exit fired by its chain rather than touched is planned the same way.

## Objective

One thing to do: `kind` is "press" (walk into a button), "touch" (stand
in a trigger), "shoot" (a button, door or trigger with health), "kill" (a
monster whose death fires the chain) or "pickup" (an item: a key, or one
whose pickup fires the chain). `point` is where to go; `aim` what to shoot.

## Objective.train

A secret door it is to open (one of the track movers).

## Objective.mover

The mover (BSP model) it is to get by, 0 for none.

## Objective.box

Where a body's origin does it, when that is a volume (a trigger to
stand in, a button to walk into).

## Objective.aim_box

What is shot at, when it is a solid (a door, a secret door, a
button): a shot that ends on it hits it, however thick it is.

## Objective.counter

The counter it is one of the inputs of (a trigger_counter that
fires once enough of them have), when it is.

## objective_item_box

Where a player's origin picks an item up: its box (16 a side, 56 tall
from the item's origin) touching the player's (16 a side, 24 below and 32
above the origin).

## objective_volume_center

The middle of a trigger's volume.

## objective_door_open

Whether a door is where a traveller gets by: open, opening, or, for one
that starts open (START_OPEN: it closes as it moves), still at rest; a plat
once it is going.

A plat waiting where it was drawn until something sets it going (Q1
func_plat with a targetname) is no way by until then.

## objective_mover

The leader of the team the mover with BSP `model` is in, or None.

## objective_owner_actions

What a player can do that fires `source` (the signal of the thing it
belongs to): nothing when it is a relay, a delay or a counter to look
behind.

A trigger that fires once and has: nothing more to get from it.

A button already in (one that stays in, or not yet back out) has
done what it does; a counter it feeds wants the others.

Pressed by the player's box touching it: its origin within the
button's box grown by the player's.

A door that fires its targets as it opens (Quake's func_door with a
target, e4m6's gold door setting a plat going): shot open when it
takes a shot, else opened by a touch, with the keys it wants (a door
fired from elsewhere is looked behind).

## FindActions

Backwards from a signal to what a player can do to fire it: through the
`Targets` edges into it, and the triggers that `Activates` it directly, past
relays, delays and counters and on behind anything that can itself be fired,
up to sixty-four signals deep. Every action found is a choice.

## FindActions.trace

What fires each source is looked at too, not only relays: a
trigger out of reach may also be fired by a button that uses it.

A counter: what fires it directly is one of its inputs.

## objective_key_items

The items that would give the key `key`, on the map now.

## objective_secret

The secret door (a track mover of kind "secret") with BSP `model`, or None.

## objective_secret_open

Whether a secret door stands fully open: at the third point of its track
of four (the pose the navigation is compiled in), not part way there.

## secret_objectives

What opens a secret door that is shut: a shot when it takes one, else
what fires it.

## train_objectives

What sets a train going that waits to be fired (a Quake func_train with a
targetname stands where it was drawn until then): what fires it. Nothing
for one already running.

## mover_objectives

What the player must do before the mover with BSP `model` lets it by:
nothing (an empty list) when it is where it needs to be or comes by itself.
Each choice is an objective; the caller picks the one it reaches.

## mover_objectives_of

Walked on where the door closes to (a bridge drawn out): what
closes it, until it has.

## mover_blocked

Whether the mover with BSP `model` stands in the way of a player: not
where travel needs it and not coming by itself (shut by a key the player
lacks, fired from elsewhere, shot open, a plat held at the top).

## exit_objectives

What fires an exit that is not touched (Quake II's target_changelevel at
the end of a chain).
