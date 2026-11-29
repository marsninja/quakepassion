# q3tourney2

Prefabs drawn from Quake III's q3tourney2, The Proving Grounds: a
gothic keep in four floors, a pit at its foot whose jump pads throw a
body up to the high walks, galleries over arcades round its courts,
stairs that double back on themselves, teleporters from the top back
down, fires burning in troughs and braziers that flare now and then. Quake III's arenas hold no foes of
their own; q3tourney2's are knight, ogre, hell_knight. Raised in
q3tourney2's own palette.

- `ProvingGate`: the start. A hall, a gallery over the way in up a stair
  along one wall (the lightning gun up there), and by the seed a sunken
  way down steps at the far end. Climbing the stair wakes the gallery.
- `ProvingRing`: a sunken ring to fight in, a walk round it, stairs down
  at opposite corners; from the ring's floor pads (one or two) throw a
  body up to a balcony across the far end, over the walk, and from it a
  teleporter (or a drop) back down.
- `SwitchbackHall`: a stair hall: a flight up one wall to a landing across
  the far end, a flight flying back over the floor along the other wall to
  a gallery high over the way in (which wall first by the seed), a drop
  (or a teleporter) back down from it.
- `ProvingCourt`: the hub. A court, galleries on three sides over arcades
  of columns, a stair up to them, a sunken pit in its middle with a pad
  from it up to the far gallery, a balcony high over that one thrown up
  to from a side gallery, and a teleporter from the balcony to the court.
- `TrialShrine`: the key room. A ledge over a pit, a stair down into it,
  the key on a shrine high across the pit's far side thrown up to by a
  pad from the pit's floor; a fire in a trough along the pit; taking the
  key opens the closets on the ledge; a teleporter (or a drop) back.
- `ProvingEnd`: the end (or a gate, the door a key's). A hall, a chamber,
  the way out on a dais high across its far end, a pad up (and by the
  seed a stair), fire burning in front of the dais.

## PROVING_FOES

A foe for q3tourney2's stretches.

## flare

A brazier's fire flaring up now and then at (x, y), `z` lifts up: a
timer firing a harmless burst (the original's looping fires).

## ProvingGate

The start: a hall, a gallery over the way in up a stair, a sunken way
at the far end by the seed.

## ProvingGate.rise

The gallery over the way in, its stair up the side wall.

The sunken way: steps down along the other wall at the far end.

Halfway up the stair, the gallery's guards come to meet the climber.

## ProvingRing

A sunken ring, a walk round it, stairs down at opposite corners, pads
from its floor up to a balcony across the far end.

## ProvingRing.rise

The walk round the ring, and the stairs down at opposite corners.

The balcony across the far end over the walk, the pads up to it.

Down in the ring, the balcony's guards come to its rail.

And a while on, a second wave down the stairs into the ring.

## SwitchbackHall

A stair hall: a flight up one wall to a landing across the far end, a
flight flying back along the other to a gallery high over the way in.

## SwitchbackHall.rise

The first flight up one wall, the landing across the far end.

The second flight flying back over the floor along the other wall,
to the gallery high over the way in.

A drop off the gallery's edge beside the first flight's foot.

At the first flight's head, the landing's guards come on.

## ProvingCourt

The hub: a court, galleries on three sides over arcades, a pit in its
middle with a pad up, a high balcony and a teleporter back down.

## ProvingCourt.rise

The galleries on three sides over arcades of columns.

The stair up to the -y gallery.

The sunken pit, its stair out, its pad up to the far gallery.

The balcony high over the far gallery, a pad up to it from the -y
gallery, and a teleporter from it down to the court.

Into the pit, the far galleries' guards come on.

## TrialShrine

The key room: a ledge over a pit, the key on a shrine high across it
thrown up to by a pad from the pit's floor.

## TrialShrine.rise

The ledge, the stair down into the pit, the shrine across it.

The fire in a trough along the pit's far wall.

## ProvingEnd

The end (or a gate): a hall, a chamber, the way out on a dais high
across its far end, a pad up and a stair by the seed.

## ProvingEnd.rise

Fire burning in front of the dais, either side of the way up.

## Q3TOURNEY2_STRETCHES

q3tourney2's stretches: [name, role].

## make_q3tourney2

One of q3tourney2's stretches by its name.
