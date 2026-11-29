# q3tourney1

Prefabs drawn from Quake III's q3tourney1, Power Station 0218: a power
station's tall halls on one floor and the works under and over it: a core
ringed by a walk, conduits charged with power in trenches crossed by
catwalks, turbine halls with gantries overhead, consoles sparking, and
the charged fields that burn whoever walks into them (the original's
three hurts). Quake III's arenas hold no foes of their own; q3tourney1's
are army, enforcer, ogre. Raised in q3tourney1's own palette.

- `ControlRoom`: the start. A control room, consoles along one wall (and
  by the seed a desk in its middle), a mezzanine along the other up a
  stair (or a lift), a panel sparking. A few steps in, the mezzanine's
  guard comes to the rail.
- `PowerCore`: the core, a column floor to roof, its foot ringed by a
  charged field, a walk round it high up reached by a stair (from one
  side or up the wall) and a bridge from the walk to the way on (across
  the far end or the side, by the seed); its panels spark.
- `ConduitTrench`: a hall split by a trench of charged conduits, steps
  down into it at both ends, catwalks across it (two or three), and by
  the seed a gantry high across the hall, up a stair along the far wall.
- `TurbineHall`: the hub. Turbine housings down the middle, gantries
  high along both long walls and one crossing between the housings, a
  stair up at one corner and a lift at the other (which corners by the
  seed); the housings' blades burn who comes too close.
- `TransformerVault`: the key room. The key on a dais at the far end up a
  stair (or a lift), charged coils either side of the way up, a catwalk
  from the dais back along the wall over the floor to a drop; taking the
  key opens the closets.
- `ReactorGate`: the end (or a gate, the door a key's). A hall, the
  reactor room: the way out on a dais ringed by a charged channel, a
  bridge (or two) over it; a gallery over the far end.

## STATION_FOES

A foe for q3tourney1's stretches.

## ControlRoom

The start: a control room, consoles, a mezzanine up a stair.

## ControlRoom.rise

The mezzanine along one wall, and the way up to it along its lip.

Consoles along the other wall, a desk in the middle by the seed.

A few steps in, the mezzanine's guard comes to the rail.

## PowerCore

The core: a column floor to roof, a charged field round its foot, a
walk round it high up, a stair up and a bridge on.

## PowerCore.rise

The walk round the core, the core through it, the charged field
round the core's foot under the walk.

The way up: a stair straight at the walk's near side, or up the
-y wall and a landing out to it.

The bridge from the walk to the way on high.

A guard walks the far side of the hall.

Up on the walk, what waits by the ways on comes for the climber.

## ConduitTrench

A hall split by a trench of charged conduits, catwalks across it, a
gantry high across the hall by the seed.

## ConduitTrench.rise

The trench, its steps down at both ends, the charge in its floor.

Catwalks across it.

The gantry high across the hall, wall to wall, and its stair
up along the far wall.

At the first catwalk, what waits at the far end comes on.

## TurbineHall

The hub: turbine housings down the middle, gantries high along both
long walls and one crossing, a stair and a lift up.

## TurbineHall.rise

The gantries along both walls and the one crossing between them.

The turbine housings either side of the crossing; their blades
burn who comes too close.

A stair up at one corner, a lift at the other.

On the crossing, the far gantries' guards come on.

## TransformerVault

The key room: the key on a dais up a stair, charged coils either side
of the way up, a catwalk from the dais back along the wall.

## TransformerVault.rise

The coils either side of the way up, the charge between them and
the walls.

The catwalk from the dais back along the -y wall to a drop.

## ReactorGate

The end (or a gate): a hall, the reactor room, the way out on a dais
ringed by a charged channel, a bridge over it.

## ReactorGate.rise

The reactor: a dais ringed by a charged channel, steps out of the
channel at its far side, a bridge (or two) over it.

The gallery over the far end, up a stair along the wall.

## Q3TOURNEY1_STRETCHES

q3tourney1's stretches: [name, role].

## make_q3tourney1

One of q3tourney1's stretches by its name.
