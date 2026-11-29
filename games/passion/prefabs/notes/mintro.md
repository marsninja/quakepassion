# mintro

Prefabs drawn from Quake II's mintro, the Mine Entrance: a road along a
cliff over a ravine to the barred factory gate, a yard of pipes and a
loading dock, a quarry pit with a stair down its walls, a chasm crossed
by a bridge that slides out when its switch is shot, a tall cavern the
hovers come out of, the foreman's shack, the mine's lift. Raised in
mintro's own palette.

- `CliffRoad`: the start. A road along a cliff, a ravine under it, a
  shelf high along the far wall and a rock arch from the shelf back over
  the road; ways on from the ravine's floor, the arch's end and the
  shelf. The help computer gives the objective; the factory's gate is
  barred ("Main factory door impassable"), and flyers come over the
  ravine as the player reaches it; berserkers wake as the player comes
  down into the ravine; a panel in the cliff under the road breaks open on
  a stash (the secret). Down by a stair or a lift; the arch west of the
  ramp or over its foot.
- `PipeYard`: a works yard under the sky, a flooded sump in its floor: a
  loading dock over a bay at its far end, a
  catwalk along its side over the floor, a pump house under the catwalk
  whose broken pipe sparks, and a panel on it that breaks open on a stash
  (mintro's sparking pipe, its secret). Up by a stair before the dock or
  at the yard's near end, and a steam vent that throws a body up; the
  berserkers in the bay come out as the player walks in, a guard walks
  the catwalk. Ways on from the floor, the dock and the catwalk (a hub).
- `QuarryPit`: a pit under the sky, a rim round it, a bridge of rock
  across it at the rim, a stair down its wall (or a lift and a stair);
  guards walk round its floor, more come up out of it as the player
  crosses the bridge, and a charge-filled wall at its foot blows open on
  a store. Ways on from the rim and from a tunnel at its floor (a hub).
- `SlideBridge`: a chasm over lava (or slime), a
  switch on its far wall that, shot, slides a bridge out a span at a time
  (mintro's bridge of four doors fired by a shot button), a gallery along
  its side over the drop.
- `HoverCavern`: a tall cavern entered high: a ledge, a stair down along
  its wall to a middle ledge over the floor and a stair on down to the
  floor; hovers come out of the dark as the player steps in, and a mutant
  is sent in when the player reaches the floor (a teleported ambush).
  A bridge of rock across at the top (or not); ways on from each height.
- `ForemanShack`: the key in a shack on a ledge, up a stair, a lift, or
  steps that rise when a switch is pressed; a catwalk along the wall over
  the floor; taking the key opens the closets below.
- `MineElevator`: the end. A door (a key's, as a gate), a room before the
  mine's shaft, the way out at its foot: down a lift cage, or a stair
  round the shaft's walls; charges go off as the player starts down.

## mintro_foe

mintro's foes: soldiers and berserkers, flyers and hovers, a mutant
deeper in.

## CliffRoad

The start: a road along a cliff over a ravine to the barred factory
gate, a shelf along the far wall, an arch from it back over the road.

## CliffRoad.choose

The arch: west of the ramp up to the shelf, or over the ramp's
foot (high enough over it to walk under).

## CliffRoad.rise

The road on the cliff, the shelf along the far wall, the arch from
the shelf back over the ravine and the road.

The factory's gate across the road's far end, barred.

Down into the ravine at the gate's end: a stair along the cliff,
or a lift.

The ramp up the shelf's face from the ravine's floor.

The stream down the ravine's middle, sunk in its floor, steps out
along its near side.

The stash under the road, behind a panel in the cliff.

The barred gate: flyers come over the ravine as the player reaches
it; its broken lamp sparks.

Berserkers wake as the player comes down into the ravine.

A guard walks the shelf; another watches the road.

## PipeYard

A works yard: a loading dock over a bay, a catwalk along its side, a
pump house under the catwalk whose broken pipe sparks.

## PipeYard.choose

Clear of the west stair (when there) along the near wall.

## PipeYard.rise

A flooded sump across the yard's floor, walked round.

The dock over its bay, pillars along its front; the catwalk along
the side wall at the dock's height.

Up: a stair before the dock, or at the near end to the catwalk.

The pump house under the catwalk, a stash behind a panel on it.

Its pipe sparks; the panel's breaking throws more.

The steam vent: a jump pad three cells back from the catwalk's
brink_y, throwing a body up onto it.

The berserkers in the bay come out as the player walks in.

## QuarryPit

A pit under the sky, a rim round it, a bridge of rock across it, a
stair down its wall; a tunnel out of its floor.

## QuarryPit.choose

The stair's first step along the pit's south wall, so it lands on
that wall short of the corner.

## QuarryPit.rise

The rim round the pit.

The bridge of rock across at the rim.

Down: a stair along the south wall, or a lift in its corner and a
stair along the west wall.

A pond in the pit's floor under the bridge, steps out of it.

The tunnel out of the pit's floor, under the east rim.

A store in the north wall at the floor, behind a wall packed with
charges that blows open when shot.

Guards walk round the pit's floor; more come up out of it as the
player crosses the bridge.

## SlideBridge

A chasm, a switch on its far wall that, shot, slides a bridge out a
span at a time; a gallery along its side.

## SlideBridge.rise

The gallery along the side over the drop, a stair up to it on the
near ledge.

The switch on the far wall: shot, the bridge slides out a span at
a time.

Crates of charges in the near ledge's corner, that blow when shot.

At the ledge's brink_y, guards appear on the far side and the gallery.

## HoverCavern

A tall cavern entered high: a stair down its wall to a middle ledge,
a stair on down to its floor; a bridge of rock across at the top.

## HoverCavern.rise

The entry ledge, the stair down the south wall to the middle
ledge, the stair on down the east wall to the floor.

A pool in the floor's south half.

A rock pillar under the entry ledge, a foe sealed in it.

The drop off the entry ledge, kept clear of railings.

Hovers come out of the dark as the player steps in.

At the foot of the stair a mutant is sent in.

## ForemanShack

The key in a shack on a ledge, up a stair, a lift or steps a switch
raises; a catwalk along the wall over the floor.

## ForemanShack.rise

The catwalk along the south wall, over the floor, to the ledge.

Steps that rise out of the floor when the switch by the way in
is pressed, up to the catwalk's near end.

The shack: walls round the ledge's far half, a doorway in front.

Stepping up onto the ledge wakes the foreman's guards.

## MineElevator

The end: a door, a room before the mine's shaft, the way out at its
foot, down a lift cage or a stair round its walls.

## MineElevator.rise

The floor before the shaft, the shaft down to the way out.

A perch over the shaft's far end, its guard.

Guards appear on the floor as the player comes through the door;
charges go off as the player reaches the shaft's foot.

## MINTRO_STRETCHES

mintro's stretches: [name, role].

## make_mintro

One of mintro's stretches by its name.
