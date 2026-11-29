# base2

Prefabs drawn from Quake II's base2, the Installation: the sewer tunnels
under it, halls of steel behind blast doors, a lobby under a gallery, a
pump room's catwalks over its machine floor, a reactor in a pit bridged
to, the key in a server room of racks, the airlock at the end of the unit.
Raised in base2's own palette.

- `SewerEntry`: the start. A flooded channel down a sewer tunnel,
  walkways along both sides, catwalks across it and a gallery high along
  one wall; the help computer says to use the tunnels to get into the
  installation. Charges go off along the channel as the player crosses,
  guards appear on the far walkway, a button by the far door opens the way
  on, a stash behind a panel breaks open when shot (a secret).
- `InstallationLobby`: a lobby, a gallery round two of its walls up a
  stair; guards appear on the gallery as the player climbs, and a button
  up there opens the lobby's doors below.
- `BlastCorridor`: a corridor shut across by two blast doors, a catwalk
  along its wall over them up a stair; the first opens by its button and
  sets charges off, the second by a button high over it, shot; guards
  appear on the catwalk and behind the second door.
- `PumpRoom`: a catwalk round the walls high over a machine floor and its
  channel, a lift down (or a stair); guards appear below as the player
  starts down; pipes broken open when shot hide a stash; ways on from the
  catwalk and the floor below.
- `ReactorRing`: a reactor column in a pit flooded to a lift under the
  floor, bridges from the floor round it out to the column's foot (one drawn out by a shot button in some
  seeds), a lift or a stair up out of the pit; guards appear in the pit
  as the player crosses and charges go off on the column (a hub).
- `ServerRacks`: the key room. Rows of racks across a room, a catwalk over
  them, the key at its far end; taking it opens the closets and brings
  guards in.
- `InstallationExit`: the end. A door (a key's, as a gate), an airlock
  whose inner door a button opens a moment later, charges going off in
  the bay beyond as it opens, guards appearing there, a gantry over the
  bay, and the way out ("This is the end of the unit").

## spark_timer

Sparks out of (x, y), `z` lifts up, the way `direction` goes, every
`seconds` or so.

## blast_chain

Charges at `points` ([x, y, z] each), going off one after another when
`cue` fires.

## spawn_in

Guards that appear at `spots` ([x, y] each) on lift `z` when `cue`
fires (Quake II's trigger-spawned foes), facing `angle`.

## guard_closet

A guard's closet in a block of solid: its door three cells wide, the
cells x..x+3 at y..y+1 facing +y (`face` 1) or x..x+1 at y..y+3 facing +x
(`face` 0), the closet two cells deep behind it, on lift `z`; the door
opens when `cue` fires and the guard appears in it then.

## panel_stash

A stash in a block against the prefab's -y wall at x..x+4 (lifts z..):
a closet behind a panel that breaks when shot, a secret, armor in it.

## SewerEntry

The start: a flooded channel down a sewer tunnel, walkways, catwalks
across, a gallery high along a wall.

## SewerEntry.rise

The channel, steps up out of it at its near end.

Two catwalks across it.

The gallery high along the +y wall, up a stair from the near floor.

The help computer, and its relays winding on.

Crossing the first catwalk sets charges off along the channel and
brings guards onto the far walkway.

The far door: the ways on along the floor open by the button by it.

## InstallationLobby

A lobby, a gallery round two walls up a stair; a button on the gallery
opens the doors below.

## InstallationLobby.rise

The button on the gallery opens the lobby's doors below.

Guards' closets in a block along the -y wall open with the button.

Coming in, the objective moves on; at the stair's top, guards
appear along the gallery.

## BlastCorridor

A corridor shut across by two blast doors, a catwalk along its wall
over them up a stair at its near end.

## BlastCorridor.rise

The catwalk along the +y wall, a stair up to it at the near end;
drops off it near its far end.

The blast doors across the corridor below the catwalk.

The first opens by its button and sets charges off beyond; the
second by the button high over it, shot.

Over the closets' roofs (six lifts), so none opens at the top.

## PumpRoom

A catwalk round the walls high over a machine floor and its channel, a
lift (or a stair) down; ways on from the catwalk and the floor below.

## PumpRoom.rise

The catwalk round the walls, four cells wide, a slab high over the
floor.

The machine floor's channel, and its machines.

Down: a lift from the catwalk's inner edge, or a stair along the -x
wall under the catwalk.

Starting down, guards appear on the machine floor.

A machine block under the catwalk's corner, a panel in its face
broken open when shot, a stash behind it.

## ReactorRing

A reactor column in a pit, bridges from the floor round it out to the
column's foot.

## ReactorRing.rise

The pit round the column, a stair up out of it in one corner and a
stair or a lift in the other.

Bridges from the west and east floors to the column's foot, the
east one drawn out by a shot button on the column in some seeds.

The reactor's coolant: the pit flooded to a lift under the floor.

Crossing to the column, guards appear on the floor round the pit and
charges go off up the column.

## ServerRacks

Rows of racks across a room, a catwalk over them, the key at its far
end; taking it opens the closets and brings guards in.

## ServerRacks.rise

The racks: rows across the room, a gap at alternate ends; one of
them breaks open when shot.

The catwalk along the -y wall over the racks' ends, up a stair.

Guards brought in as the key is taken.

## InstallationExit

The end: a door, an airlock whose inner door a button opens, the bay
beyond and the way out.

## InstallationExit.rise

The inner door, opened a moment after the airlock's button.

As it opens, charges go off in the bay and guards appear there.

The gantry along the bay's +y wall over its floor, up a stair.

## BASE2_STRETCHES

base2's stretches: [name, role].

## make_base2

One of base2's stretches by its name.
