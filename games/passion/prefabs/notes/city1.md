# city1

Prefabs drawn from Quake II's city1, the Outer Courts of the Strogg city:
courts under the sky between arcades whose roofs are terraces, the wind
shafts whose updrafts carry a body up the towers, canals under arched
bridges, the court where the hovers come in wave after wave, rooftops
crossed by bridges and updrafts, the vault of the data spinner, and the
gate of the leader's palace. Raised in city1's own palette.

- `OuterCourts`: the start. A court open high to the sky, a flooded arcade
  along one side whose roof is a terrace up a stair (or an updraft), a
  walkway along the other, a wall across on an arch; a
  heap of debris in a gateway that bursts when shot (a secret); the
  hovers come in after the player; "Neutralize the Strogg leader's
  command center".
- `WindShaft`: a tower shaft, an updraft from its floor to a ledge and
  another from the ledge across to the gallery at the top (or a lift to
  the ledge).
- `CanalQuarter`: a broad deep canal down the quarter's middle, quays along it,
  arched bridges over it up steps (the far one drawn out by a button), balconies over the quays on arcades;
  guards come onto the balconies as the player crosses.
- `HoverCourt`: a plaza round a deep basin under its fountain, terraces along two sides over
  arcades (a catwalk across the plaza from one) and a higher one over
  them up an updraft, a teleporter to the
  high terrace; the hovers come in three waves. A hub.
- `Rooftops`: the street and its canal under three roofs at rising heights, steps to
  the first raised by a button on the wall, steps on to the second, an
  updraft to the third and a bridge from it back over the street.
- `DataVault`: the data spinner (the key) on a pedestal up a lift in a
  vault under its gallery; taking it opens the closets.
- `PalaceGate`: the end. A door (a key's, as a gate) out to the palace's
  forecourt, a grand stair between pylons up to the terrace and the way
  out at the palace door; the guards come down, charges go off.

## CITY1_FOES

city1's foes: elite guards and gladiators, hovers in the air, a tank
commander deeper in.

## hover_waves

Hovers coming in wave after wave once `cue` fires: each wave `gap`
seconds after the last, its hovers at `spots` ([x, y, z] each, in turn).

## OuterCourts

The start: a court, an arcade whose roof is a terrace, a walkway along
the other side, debris in a gateway.

## OuterCourts.rise

The arcade along the near side, its roof a terrace; pillars along
its front.

The arcade's floor a flooded channel, steps up out of it at its
near end; a flipper in it.

A wall across the court, the way through on a sill.

A bridge from the arcade's roof out over the court to look down on
the walkway.

The walkway along the far side over the court, up a stair.

Debris in a gateway in the far wall, bursting when shot on a stash.

The hovers come in after the player; guards on the terrace and the
walkway, one walking the arcade.

## WindShaft

A tower shaft, an updraft to a ledge and another across to the gallery
at the top.

## WindShaft.rise

The ledge along the far wall, the gallery along the near one at the
top.

The shaft's foot flooded along its high side, deep, steps up out.

A guard room under the walk along the low wall.

Up to the ledge: an updraft from the floor, or a lift.

From the ledge, an updraft back across the shaft to the gallery.

Hovers in the shaft, guards waiting at the top as the player lands.

## CanalQuarter

A canal down the quarter's middle, quays along it, arched bridges over
it, balconies over the quays on arcades.

## CanalQuarter.rise

The canal, a stair up out of it onto each quay.

The arched bridges over it, steps up from each quay.

The far bridge drawn out over the canal by the button on its
landing.

The balconies over both quays on their arcades, a stair up to each.

Boat houses in the arcades' far ends, under the balconies.

Guards come onto the balconies as the player starts over a bridge;
hovers over the canal; one walking the quay.

## HoverCourt

A plaza round a fountain, terraces along two sides over arcades and a
higher one over them; the hovers come in three waves.

## HoverCourt.rise

The fountain in the plaza's middle, its basin and its column.

The far terrace's arcade walled off from the plaza, arches on sills
on either side of the basin.

The terraces along the near side and the far end over arcades, the
stair up to them; the high terrace over the near one.

A catwalk from the near terrace across the plaza to the far wall.

A teleporter in the far corner to the high terrace.

Stalls under the near terrace, off the plaza's near and far ends.

The hovers come in three waves once the player is in the plaza.

## Rooftops

The street under three roofs at rising heights: a stair to the first, a
bridge to the second, an updraft to the third.

## Rooftops.rise

Three buildings along the near side, their roofs rising; the street
along the far side under them.

A stair from the street up to the first roof, a bridge from it up
steps to the second, over the street.

From the second roof an updraft to the third.

The street's far side a canal, deep, the quay along the buildings;
a flipper in it.

A high bridge from the third roof back over the street to a ledge.

Guards on the roofs wake as the player comes up; hovers come in
over the street.

## DataVault

The data spinner on a pedestal up a lift in a vault under its gallery;
taking it opens the closets.

## DataVault.rise

The gallery along the near wall and the far end, up a stair; the
pedestal in the middle at the gallery's height, a lift up to it.

## PalaceGate

The end: a door out to the palace's forecourt, a grand stair between
pylons up to the terrace, the way out at the palace door.

## PalaceGate.rise

The terrace at the far end before the palace door, the grand stair
up to it between pylons.

The guards come down from the terrace as the player comes out; the
charges go off on the stair.

## CITY1_STRETCHES

city1's stretches: [name, role].

## make_city1

One of city1's stretches by its name.
