# jail5

Prefabs drawn from Quake II's jail5, the Guard House: a courtyard under
the sky round a fountain, cells along it and a wall-walk over it; a
battlement walked over a passage inside the wall; the barracks of bunks
under a gallery; a trench of live water the guard booth shuts off; an
armory whose cases break; the pyramid key at the top of the captain's
tower. Raised in jail5's own palette.

- `GuardCourtyard`: the start. A courtyard round a fountain, the guard
  house's porch up steps, cells along one side barred by bars their
  buttons open, a wall-walk along the other up a lift called down. The help
  computer gives the objective; guards appear on the wall-walk as the
  player reaches the fountain.
- `Battlement`: a wall under the sky between two towers, its top walked
  from one tower's stair to the other's, a passage through the wall's
  inside below it (a loop); a ditch of spikes at its foot hurts; snipers
  appear on the far tower.
- `Barracks`: a hall of bunks under a gallery up a stair (or a lift),
  lockers that break open, guards asleep in their bunks woken as the
  player comes in. Ways on from the floor and the gallery (a hub).
- `PowerTrench`: a trench of water across the room, live with current,
  under a bridge (fixed, or drawn out from the booth); the booth over the
  near end, up a stair, shuts the current off; wires spark along it.
- `Armory`: a hall with a gallery round three sides, weapon cases along
  its walls behind glass that breaks; breaking one raises the alarm:
  charges go off and guards come. A panel by a broken console is live.
- `CaptainQuarters`: the key room. The pyramid key on top of the captain's
  tower up a stair winding round it; taking it blows open the closets
  along the near wall, charges going off.
- `GuardExit`: the end. A door (a key's, as a gate) out to a yard, the
  way out on a dais up steps; a fire pit beside it; guards appear as the
  player comes out.

## JAIL5_FOES

jail5's foes: soldiers and flyers, mutants and a tank deeper in.

## crate_heaps

Crates heaped about a floor (the box x0..x1, y0..y1 on lift `z`): `count`
stacks two cells square, one to three lifts high, clear of `clear`.

## GuardCourtyard

The start: a courtyard round a fountain, the porch, cells, a wall-walk.

## GuardCourtyard.rise

The guard house's porch across the far end, steps up its middle.

The fountain in the yard: a basin a lift high, water in it, a
statue in the middle.

Cells along the south wall, barred; each a button on its wall.

The cells' roof, so nothing drops into one.

The wall-walk along the north wall, a slab over the yard, up a lift
called down at its near end.

A watchtower on the walk's far end, up a stair along the wall.

At the fountain, guards appear on the wall-walk.

## Battlement

A wall under the sky between two towers, its top walked, a passage
through its inside below.

## Battlement.choose

The yard deep enough that the stairs up start clear of the ditch.

## Battlement.rise

The wall along the north side, its top walked, merlons on its outer
edge; a passage through its inside, three cells wide, open to the
yard at both ends.

Towers at both ends, a stair up each one's face to the walk.

A tower on the wall's far end, up a stair along the walk.

A ditch of spikes along the yard's far side, two lifts deep, a step
out at each end.

Up on the walk, snipers appear on the far tower; more in the
passage.

## Barracks

A hall of bunks under a gallery round it, lockers that break.

## Barracks.rise

The gallery round three walls, a slab over the floor.

Bunks in rows across the floor; a guard asleep in some, woken as
the player comes in.

Lockers along the floor's south wall under the gallery, each behind
a door that breaks; a stash in one.

## PowerTrench

A trench of water live with current across the room under a bridge,
the booth over the near end that shuts it off.

## PowerTrench.rise

The trench across the room, water in it live with current, steps
up out of it at both ends.

The bridge over it: fixed, or drawn out from the booth.

The booth over the near end, up a stair along its side; its console
shuts the current off (and draws the bridge).

Live wires spark along the trench.

Coming in, a guard appears in the booth; crossing, guards appear
on the far side.

## Armory

A hall with a gallery round three sides, weapon cases behind glass
that breaks.

## Armory.rise

The gallery round the north, south and far walls.

Weapon cases along the gallery's back walls, behind glass that
breaks; breaking the first raises the alarm.

A live panel by a broken console on the floor.

## CaptainQuarters

The key room: the pyramid key on top of the captain's tower up a stair
winding round it; taking it blows open the closets.

## CaptainQuarters.rise

The tower, a stair winding round it from its near corner.

The key on its top; taking it blows open the closets along the near
wall, and charges go off about the tower.

## GuardExit

The end: a door out to a yard, the way out on a dais up steps.

## GuardExit.rise

The dais at the far end, steps up its front, the way out on it.

A fire pit by the dais, two lifts deep, that hurts.

Coming out, guards appear by the dais.

## JAIL5_STRETCHES

jail5's stretches: [name, role].

## make_jail5

One of jail5's stretches by its name.
