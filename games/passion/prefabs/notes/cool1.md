# cool1

Prefabs drawn from Quake II's cool1, the Cooling Facility: an intake
cavern over a coolant basin, a hall whose great pistons carry the player
up to its catwalk, the pump room whose two valves drain the coolant, a
cooling tower climbed round its walls or ridden up its middle, the valve
tank, the drained outfall. Raised in cool1's own palette.

- `CoolingIntake`: the start. A perch high over an intake basin that cuts
  the floor in two, a raised walk past it, a stair
  (or only a lift) down to its floor, a catwalk along the far wall from
  the perch to a gantry over the far end; a barge riding across the basin
  (cool1's trains). The help computer gives the mission; hovers and
  technicians patrol; guards appear as the player comes down; a stash
  under the perch behind a panel.
- `PistonHall`: a hall walled into three bays, coolant channels deep in two
  of them, a catwalk along one wall, great pistons rising and
  falling beside it that carry the player up (cool1's train lifts), and a
  stair or a lift at the end. Guards appear on the catwalk as the player
  passes the hall's middle; technicians come in over the catwalk.
- `PumpRoom`: a hub. The pump's great housing in the middle in a moat of
  coolant, a gantry
  along two walls up a stair, a slime sump in a corner. Its two valves,
  one on the housing and one on the gantry (cool1's counter), drain the
  coolant: the objective moves on, the room shakes, guards teleport in
  and the ways on open.
- `CoolingTower`: a tower over a deep well, climbed by a stair winding round
  its walls, or ridden up its middle on a freight platform, entered at the foot or at
  the top. What waits at the top wakes as the player passes halfway.
- `ValveTank`: the key room. A tank in a hall, the key on its top up a
  lift (or a freight platform); taking it brings guards through
  teleporters and opens the closets; a panel in the tank's foot hides a
  stash.
- `DrainOutfall`: the end. A door (a key's, as a gate), then the drained
  outfall: terraces stepping down to the old channel, a bridge drawn out
  over the water left in it by shooting a switch, the way out beyond.

## COOL1_FOES

cool1's foes: gunners and iron maidens, berserkers, gladiators deeper
in; hovers and technicians in the air.

## CoolingIntake

The start: a perch high over an intake basin, a catwalk round to a
gantry over the far end.

## CoolingIntake.rise

The perch, the gantry over the far end, the catwalk between them
along the high wall: slabs over the floor below.

Down from the perch: a lift always, a stair along the low wall.

The intake basin, a barge riding across it.

The only dry way past it, a walk a lift over the floor.

A block under the perch, a stash behind a panel in it.

Guards appear on the floor as the player comes down.

## PistonHall

A hall, a catwalk along one wall, great pistons beside it that carry
the player up.

## PistonHall.rise

The catwalk along the low wall, and a stair down its far end or a
lift at its near end.

The pistons beside the catwalk, rising and falling.

Cooling pipes along the high wall, overhead.

Walls across the hall make its three bays, arches on sills beside
the pistons, under the catwalk and along the high wall; deep
channels of coolant in the two nearer bays.

A store at the far corner, its shutter rising on what waits in it
as the player comes to the hall's end.

Past the hall's middle, guards appear on the catwalk; technicians
come in over it.

## PumpRoom

The pump's housing in the middle of a room, a gantry along two walls,
two valves that drain the coolant and open the ways on.

## PumpRoom.rise

The pump's housing, floor to roof, its intakes round its foot.

The moat of coolant before and behind the housing, deep, a stair up
out of each; causeways to its other faces.

Walls from the moat to the side walls halve the floor.

The gantry along the far wall and the high wall, its stair up the
low wall.

The slime sump in the near high corner.

The two valves: one on the housing's face, one on the gantry's
wall. Together they drain the coolant.

Guards teleport in as the coolant drains.

## CoolingTower

A tower climbed by a stair winding round its walls, or ridden up its
middle on a freight platform.

## CoolingTower.rise

The freight platform up the middle, by the landing's inner edge.

The well in the middle, all the floor inside the stair's ring:
coolant, gone foul where no platform rides over it.

What waits up top wakes as the player passes the stair's middle.

## ValveTank

The key room: a tank in a hall, the key on its top up a lift.

## ValveTank.rise

Coolant spilt deep beside the tank.

The tank's foot hides a stash behind a panel.

On the tank's top, guards come through teleporters.

## DrainOutfall

The end: a door, terraces stepping down the drained outfall, a bridge
drawn out over the water left in its channel, the way out beyond.

## DrainOutfall.rise

The terraces, three lifts apart, stairs down each.

The old channel, water left in it, a bridge drawn out over it
when the switch on the far wall is shot.

Coming down the terraces, guards appear by the way out.

## COOL1_STRETCHES

cool1's stretches: [name, role].

## make_cool1

One of cool1's stretches by its name.
