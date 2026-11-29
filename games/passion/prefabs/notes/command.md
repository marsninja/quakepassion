# command

Prefabs drawn from Quake II's command, the Command Center: the lower
concourse under the upper one, the coolant chambers whose valves are shut
one by one, the tank hall under its mezzanine, the pump station, the CPU
core in its coolant moat that dies once its three valves are closed, the
communications room where the key lies, and the way to the launch.
Raised in command's own palette.

- `CommandEntry`: the start. A vestibule and its door, a concourse under
  a mezzanine reached by a great lift (or a stair); the objectives
  ("Destroy the black hole generator. Shut off the coolant to the CPU");
  crates that burst when shot; a ledge high in a corner only a rocket
  jump reaches (command's "You crazy rocket jumper" secret).
- `CoolantChamber`: a coolant tank sunk in the floor round its pump
  column, galleries along both walls and a catwalk across past the
  column; the valve (on the column at the catwalk, or down at the tank's
  foot) shuts the chamber down ("Chamber deactivated"), the floaters come
  and the coolant gate on the floor opens. A pump rides in the tank.
- `TankHall`: a hall under a mezzanine over half its floor, up lifts (or a
  stair), coolant under the mezzanine, a bridge from it to a sniper's nest on
  a pillar; tanks on the floor, crates; ways on from both floors (a hub).
- `PumpStation`: a pump room of two floors, the lower a flooded basin
  under the upper, the pumps rising and falling at the near end, a
  lift up, a partition with its door across the upper floor.
- `CPUCore`: the core CPU in its deep coolant moat, a broad ledge round it,
  bridges over the moat, a gallery round the walls up lifts; three valves (one
  on the core, one on the gallery, one down in the moat) count down to
  the coolant cut, the core burning out ("Core CPU is no longer
  functional") and the doors on opening ("Access now possible").
- `CommsRoom`: the key on a dais in the communications room, coolant in
  a pool before it and a trench behind it, a gallery along two walls up a stair or a lift; taking it opens the closets.
- `LaunchAccess`: the end. A door (a key's, as a gate) into the launch
  bay, a catwalk along its wall, the launch platform up a lift (or a
  stair) with the way out on it.

## COMMAND_FOES

command's foes: gunners and iron maidens, floaters, gladiators and
tanks deeper in.

## CommandEntry

The start: a vestibule, a concourse under a mezzanine up a great lift
or a stair.

## CommandEntry.rise

The vestibule's door into the concourse.

The mezzanine over the concourse's far part, up a great lift or a
stair along the wall.

A flooded sump under the mezzanine's far corner, a stair out.

A ledge high in the corner only a rocket jump reaches.

Crates on the concourse floor, clear of the ways and the lift.

The mezzanine's guards come out as the player arrives up there.

## CoolantChamber

A coolant tank round its pump column, galleries along both walls, a
catwalk past the column; the valve shuts the chamber down.

## CoolantChamber.rise

The tank, a stair up out of it, the pump column in its middle.

The galleries, the stair up to the near one, the catwalk across
past the column.

The valve: on the column at the catwalk, or down at the tank's foot.

The pump riding in the tank beside the column.

## TankHall

A hall under a mezzanine over half its floor, a bridge from it to a
sniper's nest on a pillar; tanks on the floor.

## TankHall.rise

The mezzanine over the far half, up lifts or a stair.

A flooded sump in the near corner, a stair up out of it; coolant
under the mezzanine, its bed shelving up to the floor.

The sniper's nest on a pillar over the near half, a bridge to it.

The tanks on the floor; guards come onto the mezzanine and the nest
as the player comes in.

## PumpStation

A pump room of two floors, a channel of water under the upper floor,
pumps rising and falling, a lift up, a partition across the upper floor.

## PumpStation.choose

Room over the partition's door for the rock it rises into.

## PumpStation.rise

The upper floor over all but the near end, the lift up to it.

The lower floor under the upper a flooded basin, a dry walk along
its far wall and by the way on, a stair up out of it.

The pumps at the near end, rising and falling.

The partition across the upper floor, its door.

Guards come onto the upper floor as the lift brings the player up,
and beyond the partition as its door opens.

## CPUCore

The core CPU in its coolant moat, a ledge round it, a gallery round the
walls; three valves count down to the core burning out.

## CPUCore.rise

The moat, the ledge round the core, the core to the roof; a stair
up out of the moat, footbridges over it.

Piers under the lifts, where the moat's corners reach them.

The gallery round the walls, up lifts at two corners.

The three valves: on the core's face, on the gallery's wall, down
in the moat on the ledge's face. All closed, the coolant is cut,
the core burns out, and the doors open.

## CommsRoom

The key on a dais in the communications room, a gallery along two
walls; taking it opens the closets.

## CommsRoom.rise

The gallery along the near wall and the far end, up a stair or a
lift; the consoles on it.

The dais in the middle, two steps up, the key on it.

Coolant in a pool before the dais (a causeway along its side) and
a trench behind it, a stair up out of each.

## LaunchAccess

The end: a door into the launch bay, a catwalk along its wall, the
launch platform up a lift or a stair, the way out on it.

## LaunchAccess.rise

The launch platform at the far end, up a lift or a stair along
the wall.

Water under the catwalk, a stair up out of it.

The catwalk along the near wall, its guards.

## COMMAND_STRETCHES

command's stretches: [name, role].

## make_command

One of command's stretches by its name.
