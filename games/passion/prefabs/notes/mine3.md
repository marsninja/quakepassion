# mine3

Prefabs drawn from Quake II's mine3, the Drilling Area: a drilling
cavern, a pier out over its pit to the drill's platform; an access bridge
lowered from a balcony off a service tunnel; a chamber sealed until two charges are
shot; a hall round a great drill rig; a shaft climbed by service
elevators; the key among core samples; and the drill that cuts a new
passage to the lower mines. Raised in mine3's own palette.

- `DrillPlatform`: the start. A cavern, its floor ending at a pit, a pier
  out over the pit to the drill's platform, the drill head riding up and
  down through it; a stair down into the pit; the sealed door ("Drilling
  area. Access denied") and the objective ("Lower the access bridge");
  guards walk the floor and the pit, more come out of the pit as the
  player steps onto the pier; a panel in the pit's wall breaks open on a
  stash (the secret). Ways on from the platform, the floor and the pit.
- `AccessBridge`: a chasm over lava, a service tunnel behind its wall from
  the near ledge, up a stair or a service elevator at the tunnel's far end to
  a balcony over the chasm, the switch on it lowering the access bridge
  ("Access bridge lowered"); guards appear on the far ledge as it comes down.
- `ChargeChamber`: a hall with galleries along both sides and a bridge
  between them, drill pistons pumping in its floor; its ways on are sealed
  ("Access denied") until the two charges high on its end walls are shot
  (mine3's counter of two charges), which blow, open the ways and bring
  a heavy one in (a hub).
- `DrillRig`: a hall round a great drill rig, a stair or an elevator up
  its side to a walk round its top and bridges out to the walls; guards
  walk round it and come out as the player reaches the top, a panel in it
  breaks open on a stash (a hub).
- `ServiceShaft`: a shaft climbed ledge over ledge by service elevators (or
  an elevator and a stair); each ledge's guards come as the player reaches
  the one below.
- `CoreSamples`: the sample store: racks from wall to roof across it, each
  with its gap at the other end from the last, walked back and forth to the
  key in a cage up steps at the far end; taking it opens the closets.
- `DrillBreak`: the end. A door (a key's, as a gate), a hall with the drill
  on its bed against a rock face; the drill's control on a pulpit sets it
  going: charges go off along the face, it opens on the way out ("New
  passage to lower mines created").

## MINE3_FOES

mine3's foes: soldiers and gunners, gladiators, a tank or a mutant
deeper in.

## DrillPlatform

The start: a cavern, a pier out over its pit to the drill's platform.

## DrillPlatform.rise

The floor ends at the pit; the pier out over it to the platform.

The drill head riding up and down through a hole in the platform.

The stash in the pit's wall under the floor.

Stepping onto the pier brings guards up out of the pit.

## AccessBridge

A chasm over lava, the access bridge lowered from a balcony over it; the
balcony reached along a service tunnel behind the chasm's wall, up a stair or
a service elevator at the tunnel's end.

## AccessBridge.rise

The service tunnel behind the chasm's north wall, in from the near
ledge; its far end tall, up to the balcony over the chasm.

The balcony, out from the tunnel's head through the wall.

The service switch on the balcony lowers the access bridge.

A switch on the far ledge's wall lowers it too, for a body come
round to the far side.

## ChargeChamber

A hall with galleries along both sides and a bridge between, sealed
until the two charges high on its end walls are shot.

## ChargeChamber.rise

The floor between the galleries a step down, the pistons' pits in it.

The galleries along both long walls, the bridge across between
them, a stair up to each.

Drill pistons pumping in holes in the floor.

The two charges high on the end walls: shot, each blows; both open
the ways on and bring a heavy one in.

Guards on the floor come as the player walks in; each gallery's as
the player reaches it.

## DrillRig

A hall round a great drill rig, a stair or an elevator up its side to
a walk round its top and bridges out to the walls.

## DrillRig.rise

The floor round the rig falls a step to its east and north.

The rig: a block, its drill column up through the roof, the walk
round its top; bridges north and east to the walls.

Steps that rise out of the floor when the switch on the rig's
foot is pressed.

Sample cases on the floor, that break when shot.

A stash in the rig's west face, behind a panel.

Guards walk round the rig; at its top more come and one is sent in.

## ServiceShaft

A shaft climbed ledge over ledge by service elevators.

## ServiceShaft.rise

The first ledge along the north wall, the second along the east
wall, each a slab over the floor.

Steps that rise out of the first ledge when the switch on its
wall is pressed, rock under them to sink into.

Each ledge's guards come as the player reaches the one below.

## CoreSamples

The key at the far end of the sample store, racks of core samples across
it from wall to roof, each with its gap at the other end from the last, so
the store is walked back and forth.

## CoreSamples.rise

The racks across the store, each gap at the other end from the
last.

The cage at the far end, its sample posts, up its steps.

## DrillBreak

The end: a door, a hall with the drill on its bed against a rock face
that its control sets cutting through to the way out.

## DrillBreak.rise

The rock face across the hall, the passage through it the drill
cuts; the way out beyond, down a few steps.

The drill on its bed along the south wall, riding back and forth.

The control on a pulpit by the north wall.

## MINE3_STRETCHES

mine3's stretches: [name, role].

## make_mine3

One of mine3's stretches by its name.
