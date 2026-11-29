# ware2

Prefabs drawn from Quake II's ware2, the Warehouse's back end, where the
power to the key warehouses is to be restored: a truck bay below the
loading floor, two storeys of offices, a hall where crates ride a belt
up an incline once the power is on, storage racks reached by a stair that
rises out of the floor, a freight platform that sinks a storey (ware2's
great lowering door), the foreman's office over a storeroom, the freight
bay out. Raised in ware2's own palette.

- `TruckBay`: the start. A bay under the sky, trucks backed up to the loading floor
  along its far end (one or two), up a ramp or a lift called down; the
  help computer gives the objective. A trailer's back breaks open on a
  stash (a secret); explosive crates; guards appear on the loading floor
  as the player passes the cabs; one walks between the trucks.
- `OfficeRow`: a corridor of offices, and over it a second storey of them
  (or not), both opening on a hall at the far end whose stair climbs to a
  gallery; an office's window breaks on a stash; a button in an upper
  office opens the hall's ways below (or they open as a body comes near);
  guards appear upstairs as the player tops the stair.
- `CrateIncline`: a hall, a deck over its far half, crates riding a belt
  up an incline from the floor to the deck; up by a stair or a lift. Two
  power switches (one on the deck, one under it) restore the power: the
  belt starts, the shutters open, guards come to look. Ways out on both
  floors (a hub).
- `StorageRacks`: racks walked along their tops, planks across between;
  a stair to them rises out of the floor when its button is pressed
  (ware2's stair of doors), and guards appear on the racks as it rises; a
  fixed stair at the far end now and then. Ways out below and from the
  racks' tops (a hub).
- `FreightDrop`: an upper room on a freight platform that sinks a storey
  into the hall below when its button is pressed, waking what waits
  there; a stair (or a lift) back up; ways out on both storeys.
- `ForemanOffice`: the key room. A loading floor and, through a wall, a low
  store of racks; the foreman's office over the store, up a stair hall (or a
  lift) walled off the loading floor, a window looking down from it; the key
  on his desk; taking it opens the closets below and brings guards into the
  store.
- `FreightBay`: the end. Big bay doors (a key's, as a gate) out to a yard
  under the sky, containers stood along its walls, crates riding a belt, the
  way out on a platform in the yard's middle up a lift called down or a
  stair; calling it sets off charges about the yard one after another.

## WARE2_FOES

ware2's foes: infantry and parasites, berserkers and gunners, a tank
deeper in.

## blast_crate

An explosive crate two cells square standing on lift `z` at (x, y):
it blows apart when shot.

## TruckBay

The start: a bay, trucks backed up to the loading floor.

## TruckBay.rise

Up to the loading floor: a ramp along the far side wall, or a lift
called down by the button beside it.

The trucks, backed up to the loading floor: a trailer four cells
wide, hollow, its back two cells short of the floor; a cab before.

A belt along the loading floor's near side, crates riding it.

Passing the cabs, guards appear on the loading floor.

## OfficeRow

A corridor of offices, a second storey over it, a hall at its far end
whose stair climbs to a gallery.

## OfficeRow.rise

The far hall, full height, and a stair up its side wall to a
gallery along its near wall, at the upper storey's floor.

Offices off both sides, each open to the corridor (and, over them,
the upper storey's); one whose way in is a window that breaks.

The first office on the far side is a lift shaft between
the storeys.

A desk against its back wall.

A button in an upper office opens the hall's ways below; else they
open as a body comes near.

Topping the stair, guards appear on the gallery and upstairs.

## CrateIncline

A hall, a deck over its far half, crates riding a belt up an incline
from the floor to the deck; power switches that start it.

## CrateIncline.rise

The deck over the far part of the floor, on pillars.

The incline: a belt two cells wide up the near side wall from the
floor to the deck, crates riding up it (once the power is on).

A flat belt under the deck along the far side wall, crates riding
it.

Up to the deck: a stair along the far side wall, or a lift called
down by the button beside it.

The power: a switch on the deck and one on the wall under it,
both wanted; then the belt starts, the ways below open, panels
spark, and guards come up to look.

## StorageRacks

A storeroom of racks walked along their tops, planks across between; a
stair to them that rises out of the floor.

## StorageRacks.rise

Racks along x, three cells deep, the outer two against the walls;
planks across their tops between them at both ends; a stair at
each end climbing to them.

The near stair: one that rises out of the floor when the button on
the near wall is pressed, or one that stands.

Guards appear on the racks as it rises.

Crates riding a belt along the middle rack's top; crates on the
others, a blasting crate among them.

## FreightDrop

An upper room on a freight platform that sinks a storey into the hall
below; a stair or a lift back up.

## FreightDrop.rise

The upper room, and the hall a storey under it and beyond.

The freight platform: a block six cells square filling its shaft
from the upper floor down to the hall's, sinking to the hall when
its button is pressed.

Back up: a stair along the hall's side wall rising into a well up
to the upper room, or a lift called down.

What waits in the hall wakes as the platform goes down; charges go
off as it lands.

## ForemanOffice

The key room: a loading floor, a low store of racks through a wall, the
foreman's office over the store up a stair hall, the key on his desk.

## ForemanOffice.rise

The loading floor; through the wall at `ox` the low store, stepped
up into, and the office over it.

The office's window over the loading floor, and its door at the
head of the way up.

Up to it: a stair hall walled off the floor, or a lift called down
in a bay of its own.

The store's racks, floor to roof, a way round alternate ends.

The desk, the key beside it; taking it opens the closets in the
floor's near wall and brings guards into the store.

A belt along the floor's far wall, crates riding it.

Crates on the floor.

## FreightBay

The end: big bay doors out to a yard under the sky, containers along its
walls, the way out on a platform in its middle.

## FreightBay.rise

The platform in the yard's middle.

Containers stood along the yard's -y wall; a belt with riding crates
along its +y wall.

Up to it: a lift called down by its button (which sets off charges
about the yard one after another), or a stair.

Coming in, guards appear on the platform.

## WARE2_STRETCHES

ware2's stretches: [name, role].

## make_ware2

One of ware2's stretches by its name.
