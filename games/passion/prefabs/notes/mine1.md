# mine1

Prefabs drawn from Quake II's mine1, the Upper Mines: a level that
climbs. The foot of the great shaft by the lower mines' exit, sealed for
the toxic air; a cage riding up the shaft past its galleries; the great
lift a switch sets going; a gallery where charges keep going off until
the blasting is stopped; a cavern of terraces whose valves must all be
opened; a bridge whose barrier a control switch lifts; the ventilation
controls and the way out once the air is clear. Raised in mine1's own
palette.

- `ShaftFoot`: the start. A hall at the foot of the shaft, the sealed
  exit to the lower mines ("Access denied. Toxic conditions"), a cage
  riding up beside a middle gallery and a top gallery, both over the hall
  (and a stair to the middle one, or not); the help computer's objective;
  guards come out onto the galleries as the player boards the cage; a
  panel on a pump breaks open on a stash (the secret). Ways on from the
  floor and both galleries.
- `GreatLift`: a shaft twenty lifts and more deep, a landing over its
  floor at the top, a platform a switch at either end sets riding between
  them (mine1's great lift); entered at the foot or at the top, by the
  seed; guards come at the far end as it starts; a slime sump in a corner.
- `BlastGallery`: a long gallery, a scaffold along its side over the
  floor, a rock fall across it; walking in sets charges going off along
  it again and again until the switch at its far end (on the scaffold or
  the floor) stops them (mine1's timed blasts, killed by a button); a
  panel on a machine breaks open on a stash.
- `ValveCavern`: a cavern of terraces, each higher and the top one a
  gallery over the floor; a valve on each, and all three open the ways on
  (mine1's counter), hovers coming in one after another as they turn; a
  lift up to the gallery and a pool in the floor, or not (a hub).
- `BarrierBridge`: a gorge, a bridge across it barred at its head
  ("Bridge access denied"); the switch that lifts the barrier is on a
  control balcony over the gorge or down on the gorge's floor; guards
  appear on the far side as it lifts.
- `VentControl`: the fan pit, a walk round its rim; the key on a control
  deck on a tower in the pit, a bridge out to it from the rim up a lift or a
  stair; a stair down among the fans, ducts off the pit's floor; taking the key
  opens the closets on the rim.
- `ToxicExit`: the end. A door (a key's, as a gate), a hall, the way out
  behind a door sealed for the toxic air that the ventilation switch on
  a gantry opens ("Ventilation systems active").

## MINE1_FOES

mine1's foes: soldiers and gunners, hovers, gladiators deeper in.

## ShaftFoot

The start: the foot of the great shaft, a cage up past two galleries.

## ShaftFoot.rise

The galleries over the hall, a jetty from each to the cage.

An updraft from a vent in the floor, three cells back from the
middle gallery's edge, throws a body up onto it.

A pump against the north wall by the sealed exit, a stash behind
a panel on it.

The exit to the lower mines, sealed for the toxic air.

Guards come out onto the galleries as the player boards the cage.

Stepping off the cage at the top brings more out of the drift.

## GreatLift

A deep shaft, a landing over its floor at the top, a platform a switch
at either end sets riding between them.

## GreatLift.choose

The ways out along the walls the switches are on keep clear of
them.

## GreatLift.rise

The landing at the top along the north wall, over the floor.

The great lift beside it, set going by a switch at either end.

Guards come at the far end as it starts.

Arriving at the other end brings a second wave.

A slime sump in the floor's corner.

## BlastGallery

A long gallery falling (or climbing) a few lifts partway along where its
roof came down, a scaffold along its side over both floors, where charges
keep going off until the switch at its far end stops them.

## BlastGallery.deck_end

Where the scaffold ends (the cell column past it).

## BlastGallery.rise

Where the roof came down the floor falls (or climbs) a lift a cell.

The scaffold along the south wall over both floors, a stair up at
the near end and (room allowing) at the far end; posts under it.

Its end hangs over the far floor, a drop down kept clear.

Timber props along the north wall.

The rock fall's rubble on the far floor: a bank, a crest a
barrier's jump higher.

A machine against the north wall, a stash behind a panel on it.

Walking in sets charges going off along the gallery, again and
again, until the switch at the far end stops them.

Down (or up) the fall the guards come; the switch brings more.

## ValveCavern

A cavern of terraces, each higher, the top one a gallery over the
floor; a valve on each, and all three open the ways on.

## ValveCavern.choose

Each valve keeps clear of the way out on its terrace.

## ValveCavern.rise

The terraces: the low one along the south wall, the middle one
along the east wall, its north corner raised to the gallery's
height, and the gallery along the north wall over the floor.

An updraft from a vent in the floor, three cells back from the low
terrace's edge, throws a body up onto it.

The valves: all three open the ways on, hovers coming in one after
another as they turn.

Guards on the terraces; a gunner walks the low one.

## BarrierBridge

A gorge, a bridge across it barred at its head; the switch that lifts
the barrier on a balcony over the gorge or down on its floor.

## BarrierBridge.rise

The stair down the gorge's south wall to its floor.

The barrier across the bridge's head.

A control on the far ledge's wall lifts it too, for a body come
round to the far side.

Guards appear on the far side as the barrier lifts.

## VentControl

The key on a control deck on a tower in the fan pit, a bridge out to it
from the walk round the pit's rim, up a lift or a stair; a stair down into
the pit, ducts off its floor.

## VentControl.rise

The walk round the pit's rim.

The tower in the pit, its top the control deck; the bridge out to
it from the rim's south side, up a lift or a stair along the rim.

The fans' controls along the deck's back.

The stair down the pit's north wall; ducts off its floor, a crawl
high enough to walk, into the rock under the rim.

Fan housings on the pit's floor, sparking.

Coming in wakes what is down among the fans; stepping onto the
deck, what walks it.

## ToxicExit

The end: a door, a hall, the way out behind a door sealed for the toxic
air that the ventilation switch on a gantry opens.

## ToxicExit.rise

The exit's chamber beyond a wall, its door sealed.

The gantry along the south wall, the ventilation switch at its end.

A slime sump by the north wall.

Guards on the floor wake as the player comes in; one on the gantry.

## MINE1_STRETCHES

mine1's stretches: [name, role].

## make_mine1

One of mine1's stretches by its name.
