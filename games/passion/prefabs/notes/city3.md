# city3

Prefabs drawn from Quake II's city3, the Upper Palace: a gate whose
grand stair rises step after step at a button, stairways climbing in
flights over one another, the gun gallery whose blasters fire down it,
a rotunda round a sunken pool under its galleries, the security hall
held by its force field, the royal chamber where the pass lies, and the
summit balcony over the city. Raised in city3's own palette.

- `UpperGate`: the start. A hall, the gate's gallery high at its far end,
  aisles behind the walls of the stair hall;
  the button at the stair's foot raises its steps one after another
  (city3's rising stair); a stash behind a panel; "Find the security
  pass".
- `PalaceStairs`: a stairway climbing in three flights along a tall hall's
  walls, each landing over what is below it, urns that burst; guards come
  out on each landing as it is reached, charges go off as the top is.
- `GunGallery`: a long gallery, gun ports in its wall that fire blasters
  down it one after another while a body walks it (city3's trap guns), a
  blast shield over the way on that a shot button lifts; a balcony over
  it.
- `Rotunda`: a round hall, its sunken middle a pool, a gallery round it
  up stairs and a higher one over half of it up a lift; the ambush of
  five soldiers as the player crosses. A hub.
- `SecurityHall`: a hall cut by a force field (the pass's), its lever on
  a gallery behind a laser fence; a slow lift down to a sunken floor and
  its way on.
- `RoyalChamber`: the security pass (the key) on a dais whose steps rise
  one after another at a button; taking it opens the closets.
- `SummitBalcony`: the end. A door (a key's, as a gate), a balcony over
  the city up a stair, the way out at its end; charges go off below.

## CITY3_FOES

city3's foes: soldiers and gunners, iron maidens and floaters, tank
commanders deeper in.

## stair_in_turn

Steps rising out of a floor one after another when `cue` fires, `gap`
seconds apart (city3's stair): `count` steps from the cell (x, y) on lift
`z` the way `direction` goes, `width` cells across, each its own door on
a chain of relays.

## gun_ports

Gun ports in a wall firing blasters one after another, `gap` seconds
apart, each time `cue` fires: a blaster at each of `ports` ([x, y, z]
each, z in lifts) firing the way `direction` goes.

## UpperGate

The start: a hall, the gate's gallery high at its far end, the grand
stair whose steps rise one after another.

## UpperGate.rise

The gate's gallery across the far end, a balcony back along the
far wall from it.

The grand stair up to the gallery, its steps rising at the button
by its foot one after another.

The stair stands in a hall of its own, walled from the aisles either
side of it; a wall with an arch on a sill shuts each aisle off.

Guards on the gallery come forward as the stair rises; a gunner
walks the floor; a stash in an outcrop by the way in.

## PalaceStairs

A stairway climbing in flights along a tall hall's walls, a landing
over a landing; guards come out on each landing.

## PalaceStairs.rise

Flight one along the near wall to the first landing at the far
end, which turns along the far end; flight two back along the far
wall over the floor to the second landing over the near end; flight
three along the near wall again to the top landing over the first.

A wall across the floor under the flights, an arch on a sill.

Guards come out on each landing as the player reaches the one before.

Charges go off down the stairwell as the top is reached.

## GunGallery

A long gallery, gun ports in its wall firing down it while a body walks
it, a blast shield over the way on lifted by a shot button.

## GunGallery.rise

The balcony along the near wall over the gallery, up a stair.

Walls across the gallery, arches on sills in line down its middle.

The gun ports along the far wall: walking the gallery sets them off
one after another.

The blast shield over the way on, lifted by a shot button.

## Rotunda

A round hall, its sunken middle a pool, a gallery round it and a higher
one over half of it; five soldiers lie in wait.

## Rotunda.rise

The corners filled to round the hall.

The sunken pool in the middle, a stair up out of it.

The gallery round the walls up stairs at two sides, the higher one
over the far half up a lift.

Walls with arches on sills under the gallery, behind the stairs.

The five soldiers come on as the player crosses the floor.

## SecurityHall

A hall cut by a force field, its lever on a gallery behind a laser
fence; a slow lift down to a sunken floor and its way on.

## SecurityHall.rise

The force field across the hall, held until the lever is thrown.

The gallery along the near wall up a stair, the lever at its end
behind a laser fence.

Beyond the field, the sunken floor down a slow lift (or by a drop
from its edge), its way on.

## RoyalChamber

The security pass on a dais whose steps rise one after another at a
button; taking it opens the closets.

## RoyalChamber.rise

The dais at the far end, its steps rising one after another at the
button on the wall; a gallery over the near end.

## SummitBalcony

The end: a door, a balcony over the city up a stair, the way out at its
end; charges go off below.

## SummitBalcony.rise

The city below: the court's far part sunk, the balcony along the
near wall over it, up a stair, the way out at its end.

Charges go off in the city below as the player climbs; guards on
the balcony.

## CITY3_STRETCHES

city3's stretches: [name, role].

## make_city3

One of city3's stretches by its name.
