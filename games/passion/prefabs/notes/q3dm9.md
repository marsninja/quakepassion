# q3dm9

Prefabs drawn from Quake III's q3dm9, Hero's Keep: a gothic keep over an
abyss. Its main floors run round pits whose hurting floors lie far below,
where wind pads throw a fallen body back up by way of ledges in the pit
walls (the original's pushes at -512, -93 and 11), a trench cut down
through a plaza to a lower hall with lava in its floor, a court round a
tower with a gallery bridged from its top, and jump pads up to every
high place. Quake III's arenas hold no foes of their own; q3dm9's are
knights and ogres, hell knights as a run goes deeper.

- `KeepGatehouse`: the start. A hall open to the sky under one or two
  galleries over arcades, its floor climbing in three bays from the gate,
  the galleries climbed by a stair or a jump pad; a bridge across between
  them when there are two. The gallery's guards wake as the player comes
  up.
- `KeepPit`: the abyss (a flow, or a hub). A rim round (or across) a deep
  pit under the sky, its far side stood higher than its near, crossed by
  a bridge or by jump pads to an island and on; the pit's
  floor hurts, its fall wakes what waits on the far rim, and a wind pad
  (or two, by a ledge in the pit wall, a way out leaving from that ledge)
  throws a body back up.
- `KeepTrench`: a plaza under the sky, each bank of it at heights of its
  own, a trench cut down through it to a lower hall, reached by a grand
  stair or by a narrow stair beside a lift; lava down
  one side of its floor, bridges over it at the plaza's height, a pad back
  up out of it; ways on above and below.
- `KeepCourt`: the hub. A court under the sky going up round a tower in
  terraces, the tower climbed by a stair or a jump pad, a bridge from its
  top to a gallery along the far wall (a pad up to that too), a hurting
  wind pit beside the tower; ways on from the court and the gallery.
- `KeepReliquary`: the key room. The key on a spire, thrown up to by a pad
  from a gallery; or at the bottom of a crypt, a wind pad back out. Taking
  it brings foes in by teleporter and wakes the ones lying in wait.
- `KeepBattlements`: the end (or a gate). Past the door, battlements along
  the far wall over an arcade, climbed by stairs up both side walls or by
  a jump pad; the way out on the battlements, its guards woken by the
  door.

## KEEP_FOES

A foe for Hero's Keep.

## KeepGatehouse

The start: a hall under one or two galleries over arcades.

## KeepGatehouse.choose

The bridge stands clear of the stair up to the gallery, off its top.

## KeepGatehouse.rise

The hall's floor climbs in three bays from the gate, a step between
each, as the keep's floors stand at heights of their own.

The south gallery over its arcade (and the north one).

The bridge across between them, a step up from either.

Up to the south gallery: a stair along its edge, or a jump pad.

The well at the hall's far end: its floor burns, a wind pad in it
throws a body up onto the south gallery.

The gallery's guards wake as the player comes up to it.

A knight walks the middle bay's length.

## KeepPit

The abyss: a rim round (or across) a deep pit, a bridge or pads over
it, a hurting floor and wind pads back up.

## KeepPit.rise

The far rim stands two lifts over the near (the rim's sides between
them a lift up, when it runs right round), so no floor runs on.

What waits on the far rim wakes when the pit is fallen into or
crossed.

The way back up: a wind pad, or two by a ledge in the pit's far
wall (a way out leaving from that ledge).

Where a body may step off into the pit.

A high ledge along the north wall over the pit, thrown up to from
the near rim, dropped off at its far end.

The crossing: a bridge a lift up from the near rim and a lift down
from the far, or pads to an island and on.

Out along one lane and back along the other, so a body that went
over can come back.

## KeepTrench

A plaza, a trench cut down through it to a lower hall, lava down one
side of its floor, bridges over it, a pad back up.

## KeepTrench.rise

The plaza breaks as the trench cuts it: past the way in its head is
a lift up; the south bank goes on and up another at a step halfway
along it, the north bank a lift and two more, by steps of its own.

Down into the trench: a grand stair its whole width, or a narrow
one beside a lift.

Lava down the north side of the trench's floor (and the south).

Bridges over it, level with the south bank where they meet it and a
step under the north; each as high as the banks it joins allow.

A pad near the trench's far end throws a body back up onto the
south bank; a stretch of that bank's lip may be stepped off.

Down at the stair's foot, what waits on the banks wakes.

## KeepCourt

The hub: a court round a tower, a bridge from its top to a gallery, a
hurting wind pit beside it.

## KeepCourt.rise

The court goes up round its tower in terraces, each a step over the
last: from the gate a lift, each side of the tower two, behind it
three.

The tower, and the gallery along the far wall over its arcade.

The bridge from the tower's top to the gallery.

Up the tower: a stair along its south face, or a pad.

A pad up to the gallery from the court's floor; a stretch of the
gallery's lip to drop from.

The wind pit north of the tower.

With the tower padded, its south side is clear for a second pit.

On the tower's top, the gallery's guards wake.

## KeepReliquary

The key room: the key on a spire thrown up to from a gallery, or at the
bottom of a crypt with a wind pad out; taking it brings foes in.

## KeepReliquary.rise

The crypt: its floor ten lifts down, the key at its far end, a
wind pad back up onto the rim.

A gallery along the south wall over its arcade, up a stair; from
it a pad throws a body onto the spire, the key on its top.

Lava in a channel behind the spire.

Taken, the key brings foes in by teleporter and wakes the rest.

## KeepBattlements

An end (or a gate): battlements along the far wall over an arcade, the
way out on them.

## KeepBattlements.rise

Stairs up both side walls to the battlements' ends.

The moat across the court, the ground a step higher past it: the
moat's floor burns, its wind throws a body up onto the battlements'
north end.

Through the door, the battlements' guards wake.

## Q3DM9_STRETCHES

q3dm9's stretches: [name, role].

## make_q3dm9

One of q3dm9's stretches by its name.
