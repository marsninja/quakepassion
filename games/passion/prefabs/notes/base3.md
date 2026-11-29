# base3

Prefabs drawn from Quake II's base3, the Comm Center: a dish on the
surface, the base sunk far below it down a long lift shaft, a hall half
drowned with catwalks over the water, a control room round a sunken pit
of consoles whose main console sets off the unit's alarms, the key in a
vault opened from a booth up a lift. Raised in base3's own palette.

- `DishYard`: the start. A yard under the sky, a comm dish on a pedestal
  up a stair, a walkway from the pedestal high along the yard's wall; the
  help computer says to locate the communication center; guards appear on
  the walkway as the player climbs; a stash behind a panel shot open.
- `DescentShaft`: a shaft sunk far down, the long lift from a landing at
  its top to its floor, a gallery round it halfway down up a stair from
  the floor in some seeds; the floor dry or flooded shallow; a laser fence
  across a niche turned off by a button (a secret behind it); guards
  appear below as the lift goes down.
- `FloodedLevel`: a hall flooded below, a catwalk along its wall over the
  water broken in its middle (swum across, or bridged by a shot button),
  another along the far wall in some seeds; stairs up out of the water;
  sharks in it, guards appearing on the far side.
- `ControlCenter`: a control room, a pit of consoles sunk in its middle,
  galleries along two walls up stairs (a hub). Pressing the main console
  sets the alarms off: charges one after another, guards appearing, the
  doors on opening (base3's long chain of relays).
- `DishBooth`: the key room. A landing over a deep tank, a walk along one
  wall of it, a booth over the landing up a lift. The key in a drowned vault
  under the landing, its door under the water opened a moment after the
  booth's console is pressed, or lying in the booth; taking it opens the
  closets on the landing and the walk.
- `CommExit`: the end. A door (a key's, as a gate), a landing over a hall
  below, a stair (or a lift) down to the way out; the help computer says
  to locate the unit's exit, guards appear and charges go off below.

## base3_foe

base3's foes: soldiers and infantry, parasites and gunners deeper in.

## laser_fence

A laser fence: Quake II's target_laser at (x, y), `z` lifts up, beaming
the way `direction` goes, and a hurting volume x0..x1, y0..y1, z0..z1 along
the beam; both switched off when `off` fires.

## crates

Crates at `spots` ([x, y] each) on lift `z`, broken open when shot.

## DishYard

The start: a yard, a comm dish on a pedestal up a stair, a walkway from
the pedestal along the yard's wall.

## DishYard.rise

The pedestal against the +y wall, a stair up its west side, the
dish on it: a mast and a broad plate tilted on top.

The walkway: up a short stair from the pedestal's east end, along
the +y wall over the yard to the far wall.

Climbing the pedestal, guards appear along the walkway (or on the
pedestal's far side).

## DescentShaft

A shaft sunk far down, the long lift from a landing at its top to its
floor, a gallery round it halfway down in some seeds.

## DescentShaft.rise

The landing at the top, and the long lift beside it.

The gallery halfway down along the walls, up a stair along the -y
wall from the floor.

The floor: shallow water over it in some seeds.

A niche in the landing's foot, a laser fence across it switched off
by the button beside it; a stash in it (a secret).

Going down, guards appear on the floor and charges go off.

A teleporter on the floor back up to the landing.

## FloodedLevel

A hall flooded below, a catwalk along its wall over the water broken in
its middle (swum across, or bridged by a shot button), another along the
far wall in some seeds.

## FloodedLevel.rise

The water over the hall's floor, the catwalk a slab along the +y
wall over it but for the gap in its middle, a stair up out of the
water onto it either side of the gap.

The second catwalk along the -y wall, its own stair out of the water.

Crossing the gap, guards appear on the far side.

## ControlCenter

A control room, a pit of consoles sunk in its middle, galleries along
two walls up stairs; the main console sets the alarms off and opens the
ways on.

## ControlCenter.rise

The pit, steps down at its west and east ends, consoles in it.

The galleries along the +y and -y walls, slabs over pillars, a stair
up to each at the far end.

The main console in the pit: pressed, the alarms go off, a chain of
relays: charges, the objective, the doors on, guards.

## DishBooth

The key room: a landing over a deep tank, a booth over the landing up a
lift; the key in a drowned vault under the landing, opened from the booth's
console, or lying in the booth.

## DishBooth.rise

The tank past the landing, a walk along its +y side; steps up out of
it onto the landing.

The booth: a slab over the landing's near end, a parapet along its
lip but for the lift's head.

The vault under the landing, drowned, its door in the tank's
wall under the water, opened a moment after the console is
pressed; the key in it.

## CommExit

The end: a door, a landing over a hall below, a stair (or a lift) down
to the way out.

## CommExit.rise

The landing inside the door, a gantry on from it along the +y wall
over the hall below.

## BASE3_STRETCHES

base3's stretches: [name, role].

## make_base3

One of base3's stretches by its name.
