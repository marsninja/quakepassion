# pusher

Brush movers pushing what they carry or run into: Q1 SV_PushMove, Q2 SV_Push
and Q3 G_MoverPush. A mover's hulls step from one pose to the next; every body
standing on them, or caught by them in their new place, goes along by the
mover's translation and its turn about the model origin. Bodies are traced in
their own boxes: the player's, each monster's own, and each item's. If one of
them cannot go, everything is put back and that body is handed to the mover,
which crushes, reverses or waits as its game's blocked function does. A Q2
clip brush on a mover carries and pushes only the bodies it stops
(SV_TestEntityPosition tests each with its own clipmask).

## HullStep

How one mover hull moves this step: its offset (the model origin, which
it turns about) from and to, and its turn from and to. `yaw` is the step's
turn about the vertical in degrees (SV_Push's amove[YAW]), which a player
riding the mover turns with.

## HullStep.near

Whether a box at `origin`, `margin` beyond the player's, can touch the
hull in either pose: its tight `bounds` when the mover knows them (a
train's route bounds are far larger), else the collision broad phase.

## HullStep.carry

Where a point held by this hull goes: SV_Push's move plus the change
its amove makes to the point's place about the pusher's origin.

## Pushable

Something a mover may push: the entity, the collision view that traces its
own box, and its `lift`, the entity's position less its box origin.

## Pushable.margin

How much further than the player's box its box reaches, plus a
unit of slack (the hull bounds are the player's).

## Pushable.origin

Where its box is. A monster part-way through a step already stands
where the step ends (SV_movestep moved it at once).

## Pushable.settled

Whether the body is falling or at rest, so it can stand on a mover.

## Pushable.present

Whether it is in the world to be pushed: a monster awake, or its
corpse still lying there; an item neither still carried by a monster
nor in the air.

## Pushable.blocks

Whether it blocks a mover it cannot be pushed out of: the living, and
Q2/Q3 items in the world (which their movers clear away). Q1 items and
corpses (SOLID_TRIGGER, SOLID_NOT) are left where they were pushed.

## hull_contact

One hull of the view against a box at `start` swept to `finish`.

## reach_margin

How much further than the player's box a view's box reaches (the hull
bounds are the player's), plus a unit of slack.

## stands_on

Whether a body's box rests on the hull: a floor within a quarter unit.

## caught_by

Whether a body's box is inside the hull where it now stands.

## clear_at

SV_TestEntityPosition: the body's box is clear of everything solid.

## held_by

The step of the hull a body stands on before the mover moves (Q1
FL_ONGROUND on the pusher, Q2/Q3 groundentity), if any.

## riders_of

The bodies standing on any of these hulls.

## place_steps

Put the hulls in their `to` pose (or back in their `from` pose).

## steps_extent

The bounds of every hull of a move, in either pose.

## push_move

Move the mover's hulls by `steps` and push the bodies. Returns None once
everything has moved, or the body that could not go, with the mover and
every body back where they were.

Only bodies within reach of a moving hull are looked at further: first
against the bounds of the whole move, then hull by hull.

SV_PushEntity: the body travels as far as the world lets it,
with the pusher out of the way.

Q2 SV_Push / Q3 G_TryPushingEntity: a rider that can stay where it
was is left behind (a sliding trapdoor).

Q1 SV_PushMove: a trigger or corpse is squashed where it was pushed.

Carried with the rest of its step still to take.

Q2 delta_angles / Q3 ps.delta_angles: a player's view turns with
the mover that moves it; Q1 turns nobody, and monsters keep facing.

## clear_item

What a Q2/Q3 mover does with an item in its way (door_blocked,
plat_blocked, train_blocked, Q3 Blocked_Door): the item goes, with Q2's
BecomeExplosion1; Q1 items never block.

## PushRoster

Everything movers can push but the player, kept from tick to tick with
each body's view: rebuilt only when monsters or items come or go (their
numbers change, or the world's item_serial moves on as drops and removals
do).

## GatherPushables

Gather everything a mover can push, each with the view that traces its
own box: the player; monsters and their corpses (Q1's and Q2's
MOVETYPE_STEP bodies; bosses and figures that never move stay put); and
items (MOVETYPE_TOSS in Q1/Q2, riding movers by groundEntityNum in Q3).
Whether each is in the world to be pushed is judged as it is pushed.
