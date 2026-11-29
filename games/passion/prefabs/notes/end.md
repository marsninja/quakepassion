# end

Prefabs drawn from `end`, Shub-Niggurath's Pit: the last pit, a flooded
cavern the run begins over, lakes of lava crossed only by teleporter, an
island in a moat of slime with teleporters out to balconies, a shambler
whose death lifts a great door, a shaft climbed by a stair winding twice
round its walls through spike traps, the way out at the pit's bottom.
`end` holds no keys; its key room and gate are drawn from its islands.
Shub-Niggurath herself is left out (she dies only by the original's
telefrag). Raised in end's own palette.

- `PitApproach`: the start. A deep lake across a cavern, fish in it,
  crossed by a causeway or by a teleporter; scrags rise from it as the
  player crosses; a drowned alcove under the far shore (a secret).
- `TeleportIslands`: a lake of lava, one island or two, teleporters from
  the near shore from island to island to the far shore and back, and one
  up to a ledge high over the far shore (a secret, a drop back down); a
  fiend brought in behind the player as the first island is reached.
- `ShubHall`: an island in a broad moat of black water (or lava), teleporters onto it
  or a bridge, teleporters from it to balconies on two walls; the vores
  on the balconies wake as the player reaches the island; ways on from
  the floor and the balconies (a hub).
- `ShamblerGate`: a hall, galleries along its walls, a moat of lava across
  it bridged to a dais before a great door; the shambler (a lesser
  guardian early in a run) on the dais, and only its death lifts the door
  (end's shambler opening its door).
- `SpikeClimb`: a shaft, slime at its foot, a stair winding up its walls
  round and round over itself to a way on high up; spikes shoot across
  the stair at each turn of the climb (end's spike traps up its stair).
- `PitKey`: a lake of lava wall to wall under a high roof, the key on the
  last of a rising line of spires, a teleporter up from each to the next and
  one back; taking the key opens the closets and brings a vore in.
- `ShubPit`: the end. A door (a key's, as a gate), a stair down round a
  pit to its floor and the slipgate there, spikes along the stair, the
  pit's guards waking as the player comes down.

## END_FOES

end's foes: vores and shamblers, scrags and fiends.

## hurt

A hurting volume of the prefab's cells (Quake's trigger_hurt), `damage`
a touch.

## wall_spikes

A spike shooter in the outer wall beside a cell of a stair winding
round a box (`cell` as `ring_path` gives it, the face of the wall it
stands against last), `z` lifts up, shooting across the stair; fired by
`cue`.

## PitApproach

The start: a deep lake across a cavern, a causeway or a teleporter
over it.

## PitApproach.rise

A causeway three cells wide over the water, on piers.

The drowned alcove under the far shore.

Scrags rise from over the lake as the player crosses.

## TeleportIslands

A lake of lava, one island or two, teleporters from shore to island to
shore and back, and one up to a ledge over the far shore.

## TeleportIslands.rise

The islands, a teleporter on each to the next.

The ledge high over the far shore, a teleporter up to it from the
last island's far corner; a drop back down.

Reaching the first island brings a fiend in behind the player and
wakes the scrags over the lava.

## ShubHall

An island in a moat, teleporters (or a bridge) onto it and teleporters
from it to balconies on two walls.

## ShubHall.rise

The balconies: slabs along the side walls over the floor.

And back down from each balcony's end.

The balconies' vores wake as the player reaches the island.

## ShamblerGate

A hall, galleries along its walls, a moat of lava bridged to a dais
before a great door; the guardian on the dais, and only its death lifts
the door.

## ShamblerGate.rise

The great door: eight cells wide, twelve lifts high, lifted when
the guardian dies.

The dais before it, two lifts up, the moat of lava before the dais
and the bridge over it.

The galleries along the side walls over the hall's floor, up a
stair at the near end.

The guardian; its death lifts the door and wakes what waits beyond.

## SpikeClimb

A shaft, slime at its foot, a stair winding up round its walls over
itself to a way on high up, spikes shooting across it as it climbs.

## SpikeClimb.rise

Spikes across the stair at each quarter of the climb, while
anyone is on it.

What waits at the top wakes as the player passes the climb's
middle; scrags fly the shaft.

## PitKey

The key on the last of a rising line of spires in a lake of lava filling
the hall wall to wall, a teleporter up from each to the next; a fall is the
end. A way back down from the key's spire.

## PitKey.rise

The lake from the shore to the far wall, wall to wall.

The spires, one higher than the last, swinging from wall to wall.

The vore brought in at the shore as the key is taken; scrags hang
over the lake.

## ShubPit

The end: a door, a stair down round a pit to its floor, the slipgate
there.

## ShubPit.rise

A landing inside the door, the stair down round the pit's walls
from the landing's north end, east and on round to the floor.

Spikes along the stair down, and the pit's guards waking as the
player comes halfway down.

## END_STRETCHES

end's stretches: [name, role].

## make_end

One of end's stretches by its name.
