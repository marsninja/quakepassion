# fact2

Prefabs drawn from Quake II's fact2, the Processing Plant, where the
Strogg process their captives: hooks riding their tracks overhead,
steam and sparks from every pipe, presses and grinders over pits of
slime, door after door. An entrance hall of plant doors each opened by
its own switch, a grinder pit walked round on ledges under a gantry, a
hall round a control tower, a hook line of presses over a trench that
three switches stop, the key in a vault, a corridor of doors to the way
out. Raised in fact2's own palette.

- `PlantGate`: the start. An entrance hall, an office on stilts over its
  floor up a stair or a lift, a row of plant doors across its far end,
  each opened by the switch beside it (fact2's doors fired each by its own
  button); hooks riding overhead, steam from the pipes; the objective;
  guards come out of the office as the player comes up; a panel on a
  machine breaks open on a stash (the secret).
- `GrinderPit`: a pit of slime under grinders, walked round on ledges and
  across on a walkway ("Emulsifying flesh"), a gantry along its wall up a
  stair or steps a switch raises; hooks overhead.
- `ControlTower`: a hall round a control tower, a stair, an elevator or
  steps a switch raises up its side, bridges from its top to ways on high
  in two walls; a switch on the tower's top and one on the floor together
  open a locker; ways on below too (a hub).
- `HookLine`: the processing line: presses slamming into a trench of
  slime, hooks riding overhead, a catwalk along the wall; the way on is
  shut until all three of the line's switches are thrown (fact2's
  counters).
- `PlantVault`: the key in a vault behind a door its switch opens; taking
  it opens the closets.
- `DoorCorridor`: the end. A door (a key's, as a gate), a corridor of
  doors (each a key's too, when it is a gate's), grinders in pits beside
  it, the way out at its end.

## FACT2_FOES

fact2's foes: light and shotgun guards, gunners, infantry, parasites,
gladiators and tanks deeper in.

## hooks

Hooks riding a track under the roof from x0 to x1 along the line y on
lift z and back, `count` of them spaced along it (each a train of its
own).

## steam

Steam and sparks from pipes along a wall: a timer each at `points`
([x, y, z] in the prefab's cells), out the way `direction` goes.

## PlantGate

The start: an entrance hall, an office on stilts over its floor, a row
of plant doors across its far end, each opened by its own switch.

## PlantGate.rise

The office on stilts over the near end of the floor.

Up by a cargo lift at its far end, and (or not) a stair at its near
end.

The floor's low half a step down.

A channel of slime before the plant doors, a raised crossing.

A machine by the south wall, a stash behind a panel on it.

The plant doors: each way on through the far wall shut, opened by
the switch beside it.

Coming up into the office brings its guards out.

## GrinderPit

A pit of slime under grinders, walked round on ledges and across on a
walkway, a gantry along its wall.

## GrinderPit.rise

The grinders slamming down into the slime either side.

The gantry along the south wall over the ledge, up a stair or
steps a switch raises.

Halfway over, guards come at the far end and on the gantry.

## ControlTower

A hall round a control tower, a way up its side, bridges from its top
to ways on high in two walls; a locker two switches open.

## ControlTower.choose

High enough that the ways out on the floor pass under the
galleries.

## ControlTower.rise

The floor round the tower falls a step on its north and east.

Galleries along the north and east walls the bridges come to.

And a gallery along the south wall, bridged to from the tower's
south face; a cargo lift up to the east gallery.

The locker in the south-west corner, opened by a switch on a post
of the tower's top and one on the floor together.

Up on the tower its guard wakes; one walks round its foot.

## HookLine

The processing line: presses slamming into a trench of slime, hooks
overhead, a catwalk along the wall; three switches stop the line and open
the way on.

## HookLine.rise

The catwalk along the north wall, a stair up at each end.

The line's three switches: on the floor's south wall, on the
catwalk and under it; all three stop it and open the way on.

## PlantVault

The key in a vault behind a door its switch opens.

## DoorCorridor

The end: a door, a corridor of doors, grinders in pits beside it, the
way out at its end.

## DoorCorridor.rise

The corridor's doors, each a key's when it is a gate's, each
opened by walking up to it otherwise; guards behind each come as it
is passed.

Grinders in pits of slime beside the corridor between the doors.

## FACT2_STRETCHES

fact2's stretches: [name, role].

## make_fact2

One of fact2's stretches by its name.
