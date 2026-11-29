# trains

Authored path graphs and translating train movers shared by the Quake games.

## Elevator

Q2 trigger_elevator: a use from a caller with a `pathtarget` sends the idle
train straight to that path corner (trigger_elevator_use, train_resume).

## voice_train

Give a train its start, moving and stop sounds at its brush centre.

## load_trains

Q2 point_combat chains share the graph; monsters hold at them.

Authored duplicate names select the first path corner deterministically.

Q1 train_next / Q2 train_resume put the train's mins (SetModel's
spread bounds) at each corner; Q3 its origin.

## load_elevators

g_func.c trigger_elevator_init: the elevator's target must name a func_train.

## attach_train

The collision broad phase must cover the entire authored route.

The hull's own reach, relative to its offset, for rider checks.

## move_train

Step a train to `motion`, taking along or pushing everyone in its way
(SV_PushMove, SV_Push, G_MoverPush), or not moving at all. A blocked train
waits; Q1 and Q2 trains and secret doors hurt what blocks them at most every
half second (train_blocked, secret_blocked, door_secret_blocked), and Q2's
clear an item out of the way instead.

The hull's own reach over this step, not its whole route's.

## TrainTick.pushables

Everything a train could push this tick, gathered once when needed.

## TrainTick.voice

Q1 train_next/train_wait and Q2 train_next/train_wait: the moving loop
runs while the train travels and the stop sound marks each pause. Secret
doors add their start sound when they leave their closed position.

## TrainTick.touch_note

A secret door's message to the player touching it: Q1 secret_touch
every two seconds with the talk sound, until the door is first used; Q2
door_touch every five with its own.

## TrainTick.call

An idle train answers the latest call whose path corner exists; a busy
(moving or waiting) one ignores it, as trigger_elevator_use does.

## TrainTick.advance

fd_secret_use: no more message once the door is used, and
its targets fire as it sets off. Q2 door_secret_use does
neither.

## BlastMover

Splash damage to shootable movers: campaign doors, buttons and secret doors.

## BlastMover.train

T_RadiusDamage reaches a shootable secret door like any shot does, and
fd_secret_use opens it on the first point of damage it takes.

CanDamage: a pusher is hit when the line to its middle is clear.

## BlastMover.hit

G_RadiusDamage measures from the nearest point of the
linked box (absmin/absmax, a unit wider all round).

Q3 G_Damage uses a mover before it looks at the amount.

## secret_open_motion

A secret door's motion fully open: the third point of its track of four,
counted from its rest (the point it sits at unmoved), wherever it is now.
