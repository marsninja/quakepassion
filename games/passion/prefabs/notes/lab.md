# lab

Prefabs drawn from Quake II's lab, the Research Lab: an airlock cycled
for decontamination under an observation deck, a corridor of specimen
tanks that burst one after another, the forcefield hall whose two
switches bring its fields down, a maintenance bridge over a chasm, a
stack of lab floors one over another, the operating theatre where the key
lies, and the way back to the hangar. Raised in lab's own palette.

- `Decontamination`: the start. A hall under an observation deck (its
  door on worked from a panel on it), holding tanks along the wall; the
  airlock's first door opens to a touch, the panel inside runs the cycle
  (steam and sparks) and the second door opens on its own, the tanks behind bursting as it runs. Beyond, a loading floor
  (sunk down a stair, or not), a tank there bursting as the door opens.
- `SpecimenRow`: a corridor of tanks along one wall, a gallery along the
  other up a stair at either end; the tanks shatter one after another
  (lab's chain of breaking glass), a laser burns across the gallery for a
  while as the player comes up, a pod rides a rail overhead; a ledge over
  the tanks bridged from the gallery, or not. A locker under the gallery
  opens to its button, or once every specimen is dead (lab's kill
  counter).
- `ForcefieldHall`: a hall cut by a forcefield wall; one switch on a deck
  up a lift (or a stair), the other down in a pit (or shot high on the
  wall); both thrown, the counter brings the field down ("Forcefields
  deactivated"), its emitters burst and the way on into the bay beyond
  opens; there a button grants access to the store, its parasites let
  out. A hub.
- `MaintenanceBridge`: a chasm, water or slime at its foot and a stair up
  out of it; the button in the booth on a deck (or shot on the far wall)
  extends the bridge ("Maintenance bridge activated"); a laser sweeps the
  bridge as the player crosses.
- `LabStack`: three lab floors one over another, a stair up the near wall
  to the second and one back along the far wall to the third (a floor,
  or galleries round an atrium a pod shuttles across), a lift up through
  the second floor's well and steps a button raises to its edge; foes
  appear (and one is beamed in) as each floor is reached.
- `OperatingTheatre`: the key on the table in a sunken theatre under an
  observation gallery; taking it opens the closets, bursts the tanks and
  brings the medics onto the gallery; a button on the gallery raises
  steps out of the theatre's far end.
- `LabExit`: the end. A door (a key's, as a gate) and the security door
  beyond it a button grants access through, then the way out on a dais
  up steps a button raises, or down
  a well whose floor a button sinks; "Return to the hangar".

## LAB_FOES

lab's foes: parasites and iron maidens, medics and brains deeper in.

## tanks_along

Tanks along a room's wall line y = `side`: alcoves three cells wide and
`deep` deep beyond it on lift `floor`, `high` lifts tall, one at each of
`xs`, glass across each in the wall's cells. Answers [panes, insides] for
`shatter_row`.

## Decontamination

The start: a hall under an observation deck, holding tanks along its
wall, the airlock cycled through, a loading floor beyond.

## Decontamination.rise

The observation deck over the way in, its stair down along the
wall; its way on through the wall behind.

The airlock: the near door opens to a touch, the cycle runs, the
far door opens on its own.

The holding tanks along the hall's wall burst as the cycle runs.

Beyond: a loading floor, sunk down a stair or not, a tank there
bursting as the far door opens.

## SpecimenRow

A corridor of tanks along one wall, a gallery along the other up a
stair; the tanks shatter one after another.

## SpecimenRow.rise

The gallery along the near wall, its stair at one end or the other.

A ledge over the tanks' fronts, a catwalk to it from the gallery,
and the way on through the wall behind it.

The tanks along the far wall, clear of the way through it.

A locker under the gallery, its shutter opened by the button
beside it.

A laser burns across the gallery for a while as the player comes up.

A pod riding a rail overhead.

## ForcefieldHall

A hall cut by a forcefield wall; a switch up on a deck, another down in
a pit (or shot high on the wall); both thrown, the field comes down.

## ForcefieldHall.rise

The deck along the near wall, up a lift or a stair; its switch on
the forcefield wall.

The other switch: down in a pit, or shot high on the wall.

The forcefield wall: its door down when both are thrown, windows
into the bay over it.

The bay's store: its shutter opened by the button by it ("Access
granted"), the parasites kept there let out.

A guard comes onto the deck as the player reaches it; foes in the
hall, one walking it.

## MaintenanceBridge

A chasm, water or slime at its foot, a stair up out of it; the button
extends the bridge across.

## MaintenanceBridge.rise

The stair up out of the chasm along its near wall.

The bridge, drawn out across the chasm when the button is pressed.

The booth on a deck over the near ledge, its stair down.

Foes come onto the far ledge as the bridge goes out; a laser sweeps
the bridge as the player crosses.

## LabStack

Three lab floors one over another, stairs between them, a lift up
through the second floor's well.

## LabStack.rise

The second floor over the far part, its well for the lift.

The third floor over the near part, up a stair back along the far
wall: a floor, or galleries round an atrium a pod shuttles across.

Foes appear as each floor is reached.

Steps a button raises from the floor to the second floor's edge.

## OperatingTheatre

The key on the table of a sunken theatre under an observation gallery;
taking it opens the closets, bursts the tanks, brings the medics in.

## OperatingTheatre.rise

The theatre sunk three lifts, its stair down, the table in it.

The observation gallery along the near wall over the theatre's
edge, up a stair or a lift.

Taking the key: the closets open, the tanks burst, the medics come
onto the gallery.

## LabExit

The end: a door, the security door beyond it, then the way out on a
dais up steps a button raises, or down a well whose floor a button sinks.

## LabExit.rise

The security door: the button beside it grants access.

Tanks along the hall's wall burst as the player comes to the door.

The well: its floor sinks with the player on it, the way out at
its foot.

The dais, its steps rising when the button on its face is
pressed.

## LAB_STRETCHES

lab's stretches: [name, role].

## make_lab

One of lab's stretches by its name.
