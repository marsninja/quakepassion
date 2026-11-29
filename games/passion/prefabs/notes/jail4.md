# jail4

Prefabs drawn from Quake II's jail4, the Torture Chambers: chambers sunk
far below the prison, reached by a great elevator and a well wound down
round its walls; cell blocks of three tiers; a grinder pit whose pistons
pound beside a catwalk; the data CD (the key) on a rack. Raised in
jail4's own palette.

- `TortureEntry`: the start. A gallery over a vault of barred cells, a
  broad stair (or two) down from it into the chamber below; the help
  computer gives the objective; guards appear below as the player reaches
  the stair; the cells' bars open by buttons on their walls.
- `TortureWell`: a well entered at its top, a stair winding down round its
  walls past cages hung in it to its floor; pipes drip; guards appear at
  the bottom as the player starts down.
- `ElevatorShaft`: jail4's great elevator: a platform filling a deep shaft,
  stepping onto it at the top sends it down; a stair winds round the
  shaft's walls for the way back. Guards wake at the bottom as it goes.
- `CellTiers`: a cell block of three tiers round an atrium, a flooded drain
  down its floor, walkways on both sides at each tier, stairs and bridges between; barred cells below
  opened by buttons, cells on the second tier that open as the player
  crosses its bridge. Ways on at all three tiers (a hub).
- `Grinder`: a flooded pit where pistons pound beside a catwalk across it,
  steps out of it for whoever falls, an operator's booth over the far end whose
  switch opens the ways on (or they open as a body nears).
- `RackChamber`: the key room. The data CD on a rack on a gallery up a
  stair; taking it opens the cells along the near wall and switches on
  lasers across the chamber.
- `TortureExit`: the end. A door (a key's, as a gate), a stair down into a
  drowned cellar, a causeway over the water past pounding pistons to the way
  out on an island at the far end; guards appear on the island.

## JAIL4_FOES

jail4's foes: soldiers and gunners, a tank deeper in.

## barred_cells

Barred cells along a wall: each three cells wide between walls at `xs`
(its west wall at each x) from the wall at y = 1 three cells deep on lift
`z`, its bars across its front, a button on its east wall's end opening
them; a stash in the first, a prisoner turned loose from the others.

## TortureEntry

The start: a gallery over a vault of barred cells, a broad stair down
into the chamber below.

## TortureEntry.rise

The gallery over the near end's vault, a slab on the cells' walls.

The broad stair down from it: in the middle, or two along the side
walls.

The vault's barred cells along the south wall under the gallery.

Pillars down the chamber below.

At the stair's head, guards appear below.

## TortureWell

A well entered at its top, a stair winding down round its walls past
cages hung in it.

## TortureWell.rise

Cages hung in the well's middle, on chains from the roof.

Starting down, guards appear at the bottom; pipes drip.

## ElevatorShaft

Jail4's great elevator: a platform filling a deep shaft that goes down
when stepped onto at the top; a stair winding round the shaft for the
way back.

## ElevatorShaft.choose

The stair winds up the ring round the shaft's walls (the box x 8 to
the far wall) to a landing on its west side, by the upper room.

The ways out below where the stair does not climb.

## ElevatorShaft.rise

The stair winding up round the shaft's walls to its landing.

The platform filling the shaft's middle up to the landing's height;
stepping onto it, it goes down a moment later.

A button on a post in the upper room; three seconds to step
aboard.

As it goes, guards at the bottom wake.

## CellTiers

A cell block of three tiers round an atrium, walkways at each tier,
stairs and bridges between.

## CellTiers.rise

The walkways at the second and third tiers, slabs over the cells
and the aisles below; cell walls on all three tiers.

Stairs at the near end: up from the floor to the south walkway,
and from the north walkway up to the north walkway over it.

Bridges across the atrium: on the second tier in the middle, on
the third near the far end.

The drain down the atrium's floor, deep and flooded, past the stair.

Barred cells on the floor, opened by buttons on their walls.

And on the top tier, more barred cells along the south walkway.

Crossing the second tier's bridge opens cells on the south walkway:
their guards come out; more appear on the third tier.

## Grinder

A pit where pistons pound beside a catwalk across it, an operator's
booth over the far end.

## Grinder.rise

The pit, steps up out of it to the near side; the catwalk across.

The pistons pounding up and down beside the catwalk.

The pit's sump, flooded up to two lifts under the floor.

The operator's booth over the far end's north half, up a stair
along the far wall; its switch opens the ways on below.

Halfway over, guards appear in the booth.

## RackChamber

The key room: the data CD on a rack on a gallery up a stair; taking it
opens the cells and switches on lasers.

## RackChamber.rise

The gallery across the far end, a stair up to it; the rack on it.

The rack shut behind a gate of bars a button on the gallery raises.

## TortureExit

The end: a door, a stair down into a drowned cellar, a causeway over the
water to the way out on an island at the far end.

## TortureExit.rise

A ledge inside the door, a stair down from it to the causeway's
height; the rest of the cellar water, up to the causeway's underside.

The island, the causeway from the stair's foot to it, and steps up
out of the water onto the causeway's near end for whoever falls.

The pistons pounding beside the causeway.

On the ledge, guards appear on the island.

## JAIL4_STRETCHES

jail4's stretches: [name, role].

## make_jail4

One of jail4's stretches by its name.
