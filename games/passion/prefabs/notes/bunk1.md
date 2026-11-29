# bunk1

Prefabs drawn from Quake II's bunk1, the Ammo Depot: a depot of loading
docks and crate stacks under cranes, a warehouse climbed crate by crate to
a high way out, a hall with cargo lifts up to its mezzanine, a flooded
basement under a grated hall, doors opened from elsewhere by their
buttons, the key in an armory opened by a button, the transports at the
way out. Raised in bunk1's own palette.

- `LoadingDock`: the start. A yard, a dock raised along its far end up a
  ramp, a gantry over the yard up a stair from the dock, a crane riding
  overhead, crates about (some break when shot); the help computer says to
  find the supply station's entrance; the dock's door is opened by a
  button down in the yard; guards appear on the dock as the player climbs.
- `CrateStacks`: a warehouse, crates stacked in a climb from the floor to a
  deck at the far end, a catwalk back along the far wall from the deck to
  the button that opens the high door; guards appear on the catwalk.
- `CargoLifts`: a hall, a mezzanine across its far half, cargo lifts up to
  it and a cargo car riding up and down beside them; a button on the
  mezzanine opens the doors below (a hub).
- `SubBasement`: a hall of storerooms over a flooded basement, its chambers
  joined by culverts, wells down into the water through the hall's floor; the
  hall's way on is opened by a button deep in the basement (or on its far
  wall in some seeds); guards appear in the hall as it opens.
- `ArmoryVault`: the key room. The key in an armory behind a door a button
  on the wall opens; taking it opens the closets and brings guards in.
- `DepotExit`: the end. A door (a key's, as a gate), a ramp up to a dock,
  the Strogg transports parked by it; the button on the dock sets charges
  off under them and opens the way out a moment later.

## BUNK1_FOES

bunk1's foes: soldiers and berserkers, enforcers deeper in.

## crates

Crates: boxes of one to three lifts at the given cells ([x, y] each,
a crate two cells square).

## ammo_crates

Ammunition crates a cell square and two lifts high at `spots` ([x, y]
each) on lift `z`, broken apart when shot.

## locker

A locker in a block of solid: its door three cells wide at x..x+3 on
the cell line y (facing +y, `face` 1, the locker behind at y-2..y; or -y,
`face` 3, the locker at y+1..y+3), on lift `z`, opened by the button set
in the block's face beside it; `item` in it.

## LoadingDock

The start: a yard, a dock raised along its far end up a ramp, a gantry
over the yard, a crane overhead.

## LoadingDock.rise

The gantry along the +y wall over the yard, up a stair on the dock.

The crane riding over the yard.

The dock's door, opened by a button down in the yard.

Climbing the ramp, guards appear on the dock and the gantry.

## CrateStacks

A warehouse, crates stacked in a climb from the floor to a deck at its
far end, a catwalk back along the far wall to the high door's button.

## CrateStacks.rise

The climb: crates two cells square along the +y wall, each a lift
higher than the last, to a deck of crates at the far end.

The catwalk: a bridge from the deck across to the -y wall, and on
back along it over the floor.

Reaching the deck, guards appear on the catwalk.

## CargoLifts

A hall, a mezzanine across its far half, cargo lifts up to it and a car
riding up and down beside them.

## CargoLifts.rise

The cargo car riding up and down between the lifts.

The upper deck over the mezzanine's far end, a lift up to it.

Under the mezzanine a store of its own behind a wall, stepped into;
guards' closets in a block along its -y wall, side rooms along its
far wall.

The button on the mezzanine opens the doors below.

Riding up, guards appear on the mezzanine.

## SubBasement

A hall over a flooded basement, wells down into the water through its
floor; the hall's way on opened by a button in the basement.

## SubBasement.rise

The basement under the hall's floor, flooded to the floor's
underside: three chambers, a culvert through each wall between them
over a sill, pillars holding the floor up.

The wells: three cells square down through the floor into the
water, a swimmer climbing out of each.

The hall broken by a wall across its floor, storerooms along its far
side stepped up into.

The button that opens the ways on: deep in the basement, or on the
hall's far wall.

## ArmoryVault

The key in an armory behind a door a button on the wall opens; taking it
opens the closets and brings guards in.

## ArmoryVault.rise

The armory: the far end walled off, a door through its wall that
the button by it opens a moment after it is pressed.

## DepotExit

The end: a door, a ramp up to a dock, the transports by it; the button
on the dock blows them and opens the way out.

## DepotExit.rise

The way out in a bay behind the dock's back wall, opened a moment
after the dock's button.

The transports: two hulks on the yard floor by the dock, blown to
pieces when the button is pressed.

## BUNK1_STRETCHES

bunk1's stretches: [name, role].

## make_bunk1

One of bunk1's stretches by its name.
