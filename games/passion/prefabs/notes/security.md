# security

Prefabs drawn from Quake II's security, Grid Control: a short, tall run of
rooms riding lifts through the security grid, its lasers sweeping on fast
carriers and pulsing in waves; a lift tower climbed platform by platform,
a maze of laser fences under a catwalk, the grid's control room whose
units are to be destroyed, the key in a monitor room over it. Raised in
security's own palette.

- `GridEntry`: the start. A hall, a raised walk along one wall up a stair
  (or a lift), lasers sweeping across the floor from emitters whose
  generators break, a fence of beams pulsing before the far ways; the help
  computer gives the objective.
- `LiftTower`: a tower of lifts, each up from a platform to the next on the
  wall across, beams sweeping across the shaft, a teleporter back down from
  the top; the way on from the top.
- `LaserMaze`: a hall of laser fences, each with a gap and pulsing in a
  wave, live plates in some gaps, generators that break; a catwalk over it
  all up a lift, its far end to drop from.
- `GridControl`: a tall control room round the grid's control: its units
  break, and with all of them gone the grid goes down in charges; beams
  sweep the floor; a balcony up a lift whose lever opens the ways below
  (a hub).
- `MonitorRoom`: the key room. The key in a monitor room up a lift; taking
  it opens the closets below and switches on lasers.
- `GridExit`: the end. A door (a key's, as a gate), a ledge and a stair
  down into a pit swept by lasers, the way out at its bottom.

## SECURITY_FOES

security's foes: berserkers and tanks, gunners and gladiators beside.

## swept

A sweeping laser from an emitter in the wall at the cell line y = 1 (at
x `lx`), aimed at a carrier riding along y = `ty` from `x0` to `x1`; its
generator beside the emitter breaks, shutting the beam off.

## pulsing_fence

A fence of beams across a floor at x `x` from the wall at y = 1 to the
far wall, at three heights, pulsing in a wave every `period` seconds.

## GridEntry

The start: a hall, a raised walk along one wall, lasers sweeping the
floor.

## GridEntry.rise

The walk along the north wall, up a stair or a lift.

Lasers sweeping the floor, each from an emitter in the south wall
at a carrier riding along under the walk's front.

A fence of beams before the far ways, pulsing.

A grid lever on the walk shuts the fence.

Halfway, guards appear on the walk.

## LiftTower

A tower of lifts, each up from a platform to the next on the wall
across, beams sweeping across the shaft.

## LiftTower.rise

Platforms: the first and third along the north wall, the second
along the south; lifts between, each beside the platform it leaves.

Beams sweeping across the shaft, from emitters on the east wall at
carriers riding up and down the west wall.

A grid lever on each platform shuts the beam over it.

A teleporter on the top platform's far corner, back down to the
foot of the tower.

Riding up, guards appear on the platforms above.

## LaserMaze

A hall of laser fences pulsing in waves, a catwalk over it all.

## LaserMaze.rise

The catwalk along the north wall over the whole hall, up a lift at
the near end; its far end's edge to drop from.

The fences: walls across the floor up to the catwalk's height,
each with a gap at one end or the other, beams across the gap
pulsing; a generator by each that breaks and shuts its beams off.

(The walls run on under the catwalk, so the gap is the only way
by below.)

A lever on the catwalk's wall over each fence shuts it.

A teleporter at the far end back to the near end.

On the catwalk, guards appear at its far end.

## GridControl

A tall control room round the grid's control, a balcony up a lift.

## GridControl.rise

The balcony on two walls, up a lift.

Consoles round the floor's walls.

The grid's control: a block in the middle, its four units on its
top that break; with all four gone the grid goes down in charges.

Beams sweeping the floor round it, and live plates by the block;
all go off when the grid does.

The ways below, worked from the balcony's lever (or open as a body
nears).

Coming in, guards appear on the balcony; the tank waits by the
control late in a run.

## MonitorRoom

The key room: the key in a monitor room up a lift; taking it opens the
closets below and switches on lasers.

## MonitorRoom.rise

The key by the monitors; taking it opens the closets, switches on
lasers across the floor and a sweep along it.

## GridExit

The end: a door, a ledge and a stair down into a pit swept by lasers,
the way out at its bottom.

## GridExit.rise

Lasers sweep the pit; a fence pulses before the way out.

On the ledge, guards appear in the pit.

## SECURITY_STRETCHES

security's stretches: [name, role].

## make_security

One of security's stretches by its name.
