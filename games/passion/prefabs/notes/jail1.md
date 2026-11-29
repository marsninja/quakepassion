# jail1

Prefabs drawn from Quake II's jail1, the Main Gate: broken ground
climbing to the prison's outer wall over its moat, a hall barred by the
security grid's lasers, the gatehouse whose portcullis a guard's button
raises, a yard round a guard tower whose top works the main gate, the
flooded tunnels under the moat, the warden's office over the cells, and a
cell block of two tiers. Raised in jail1's own palette.

- `PrisonApproach`: the start. Ground broken into ledges climbs to a
  plateau before the moat; a bridge (or a drawbridge lowered by a post's
  button) over the moat into the gate's tunnel through the wall, snipers on
  the wall's top. Halfway up, guards appear on the plateau and mortar
  charges burst by the moat; a nook under the water by the wall is a
  secret.
- `SecurityGrid`: a hall barred by gates of lasers, a catwalk over them up
  a stair to a control booth over the hall's far end; a button in the booth
  (or a shot one on its front) shuts the grid down: the lasers die, its
  generators blow apart, guards come.
- `Gatehouse`: a guard room, a portcullis across its far end raised by a
  button on a balcony up a stair (or a lift); a second balcony across now
  and then, where guards appear when the player comes up to the
  portcullis.
- `GuardTowerYard`: a yard of rubble round a guard tower, a stair (or a
  lift) up the tower and a bridge (fixed or drawn by a button) to the
  wall-walk over an arcade; the winch on the tower's top opens the main
  gate below (or the gates open as a body nears). Ways on below and from
  the walk (a hub).
- `MoatTunnels`: the channels under the moat: walkways along a flooded
  channel crossed by bridges, a guard post over the far end up a stair or
  a lift; a grate under the water breaks on a stash (a secret); guards
  appear on the post as the player crosses.
- `WardenOffice`: the key room. A flooded hall, a causeway along its near
  wall to the warden's block standing out of the water, his office on a
  balcony up a stair or a lift, the key on his desk; taking it opens the cells
  along the causeway and switches on lasers across it.
- `CellBlock`: the end. A door (a key's, as a gate), a cell block of two
  tiers, galleries along both walls joined by a bridge, the way out at the
  far end on the floor or the far gallery; reaching the bridge opens the
  upper cells.

## JAIL1_FOES

jail1's foes: infantry and gunners, flyers, berserkers and a gladiator
deeper in.

## PrisonApproach

The start: broken ground climbing to a plateau, the moat, the wall.

## PrisonApproach.choose

The ground's heights, a block two cells along by a row three
across: the middle row climbs a lift a block at most; the others
wander up to three lifts over or under it, level with it at both
ends, a block never more than two lifts over the one before it
(so a body can always jump back down the way it came).

## PrisonApproach.rise

The broken ground, block by block.

The plateau, the moat, the wall.

(As deep as its steps out at both ends climb before they reach the
bridge in the middle.)

The way over the moat: a bridge, or a drawbridge lowered by the
button on a post at its head.

A nook under the water at the wall's foot, a secret.

Halfway up, guards appear on the plateau and charges burst by the
moat; snipers on the wall's top.

## SecurityGrid

A hall barred by gates of lasers, a catwalk over them to a control
booth over its far end.

## SecurityGrid.rise

The stair up the north wall, the catwalk on along it to the booth.

The booth over the hall's far end: its floor a slab over the floor
below, a front wall with a window over the hall and a door from the
catwalk.

The gates of lasers across the hall, each by a generator.

The grid's switch: in the booth, or a shot one on its front.

## Gatehouse

A guard room, a portcullis across its far end raised by a button on a
balcony.

## Gatehouse.rise

The portcullis across the opening in the far wall.

The balcony along one side wall up a stair (or a lift), the
button on the far wall at its end.

The stair climbs from the portcullis end; the button on the
near wall at the balcony's far end.

A second balcony across now and then; guards appear on it as the
player comes up to the portcullis.

## GuardTowerYard

A yard of rubble round a guard tower, a bridge from its top to the
wall-walk over an arcade; the winch on its top opens the gates below.

## GuardTowerYard.rise

The wall-walk along the north wall, a slab over an arcade, and on
along the east wall.

The tower, a stair (or a lift called down) up its west face; a
bridge from its top north to the walk, fixed or drawn out by the
button on the tower's top.

Rubble about the yard.
A cistern sunk in the yard's far corner, steps out at both ends.

A field of rubble heaped on the yard's floor, one to three lifts,
two cells between heaps so no pocket is left to fall into; boulders
against the walls, clear of the heaps too.

The winch on the tower's top opens the gates below; else they open
as a body nears.

Climbing the tower, guards appear on the walk.

## MoatTunnels

The channels under the moat: walkways along a flooded channel crossed
by bridges, a guard post over the far end.

## MoatTunnels.rise

The channel down the middle, steps up out of it at its near end;
bridges across it a lift over the water.

(The steps out of the channel climb its first fourteen cells.)

A cistern under the north walkway, flooded, opening off the
channel under the water.

A nook under the south walkway, open to the channel under the
water, behind a grate that breaks (a secret), or open.

The guard post over the far end, a slab over the floor, up a stair
along the south wall or a lift.

Crossing the far bridge, guards appear on the post.

## WardenOffice

The key room: a flooded hall, a causeway along its near wall to the
warden's block, his office on a balcony over it, the key on his desk; taking
it opens the cells along the causeway and switches on lasers across it.

## WardenOffice.rise

The water from the landing at the near end to the warden's block at
the far end, the causeway along its near side; steps up out of it
at the landing.

The office: a balcony across the block's far end, up a stair along
the far wall or a lift called down.

The desk at the balcony's back, the key before it; taking it opens
the cells along the near wall, switches on lasers across the
causeway and brings guards in.

## CellBlock

The end: a door, a cell block of two tiers, galleries along both walls
joined by a bridge, the way out at the far end.

## CellBlock.rise

The galleries along both walls, a slab over the aisle and the
ground cells; cell walls on both tiers.

A stair up to the south gallery at the near end, a bridge across
to the north one.

The way out at the far end: on the floor, or on the far gallery.

Reaching the bridge opens the upper cells: guards come out.

## JAIL1_STRETCHES

jail1's stretches: [name, role].

## make_jail1

One of jail1's stretches by its name.
