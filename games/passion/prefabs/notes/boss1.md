# boss1

Prefabs drawn from Quake II's boss1, the Inner Chamber: the way into the
Makron's lair, a hall of turning gears whose two levers raise the great
lift, lava crossed on plinths a jump apart under energy fields, the
chamber round its lava pit and its updraft, the reliquary, and the
Makron's arena whose doors open to two levers. Raised in boss1's own
palette.

- `ChamberApproach`: the start. A hall of tall columns, a stair up to a
  gallery across its far end, lasers burning across between the columns
  for a while as the player comes in; "Destroy the Makron".
- `GearHall`: a hall of turning gears (platforms riding the walls), a
  lever on each balcony; both thrown, the counter raises the great lift's
  steps to the way on high and the flyers come out.
- `LavaPlinths`: a hall over lava crossed on plinths a jump apart (or by
  the walk round the wall), energy fields across the walk shut off by a
  lever at each end.
- `InnerChamber`: a chamber round a pit of lava, walled into rooms under its
  tiers, a tier up stairs on two sides, an updraft from the pit's ledge to the tier, a teleporter from
  the far tier back to the floor. A hub.
- `Reliquary`: the key on an island in a moat of lava beyond a low
  antechamber, the bridge drawn by the lever at the far end of the gallery
  over the moat; taking the key opens the closets.
- `MakronArena`: the end. A door (a key's, as a gate), the arena round
  the Makron's dais; the levers on its two sides open the doors to the
  way out, the flyers come down, the Makron's laughter rings.

## BOSS1_FOES

boss1's foes: iron maidens and flyers, gladiators deeper in.

## energy_field

An energy field across a way: a box of the prefab's cells that hurts
whoever is in it (a trigger_hurt), switched off for good when `cue`
fires. Answers nothing; the field's cue is wired from `cue`.

## ChamberApproach

The start: a hall of tall columns, a stair up to a gallery across its
far end.

## ChamberApproach.rise

Lasers burn across between the columns for a while as the player
comes in; the gallery's guards come forward as the stair is climbed.

## GearHall

A hall of turning gears, a lever on each balcony; both thrown, the
great lift's steps rise to the way on high.

## GearHall.rise

The balconies along both side walls, a stair up to each.

The great lift's landing at the far end, high; its steps rise from
the floor once both levers are thrown.

The gears: platforms riding up and down the side walls.

Both levers thrown: the flyers come out, charges go off.

## LavaPlinths

A hall over lava crossed on plinths a jump apart, the walk round the
wall under energy fields shut off by a lever at each end.

## LavaPlinths.rise

The energy fields across the walk round the wall, each shut off by
the lever at its end of the hall.

Flyers come over the lava as the player reaches the plinths.

## InnerChamber

A chamber round a pit of lava, a tier up stairs on two sides, an updraft
from the pit's ledge to the tier.

## InnerChamber.rise

The pit of lava in the middle, a ledge round it.

The tiers along both side walls over the floor, stairs up at the
near end.

The updraft from the floor by the pit up to the near tier, and the
teleporter from the far end of the far tier back to the floor.

Walls under the tiers cut the floor in three: arches on sills on
either side of the pit, the far rooms beyond a wall of their own.

The chamber's guards come out on the tiers as the player comes in.

## Reliquary

The key on an island in a moat of lava in the reliquary, a low
antechamber before it; the bridge is drawn from the lever at the far end of
the gallery over the moat; taking the key opens the closets.

## Reliquary.rise

The moat round the island, three cells wide, a lane along each
side wall, the bridge drawn out from the near floor to the island.

The gallery along the high wall over the lane, up a lift from the
near floor, the bridge's lever at its far end.

## MakronArena

The end: a door into the arena round the Makron's dais; the levers on
its two sides open the doors to the way out.

## MakronArena.rise

The Makron's dais in the arena's middle, two steps up.

Balconies along both side walls, a lever at the far end of each.

The way out beyond the far wall's doors.

The Makron (late in a run; his gladiators else) on the dais, the
flyers coming down at each lever, his laughter.

## BOSS1_STRETCHES

boss1's stretches: [name, role].

## make_boss1

One of boss1's stretches by its name.
