# waste2

Prefabs drawn from Quake II's waste2, Pumping Station One: terraces down
into the station under a gallery, the station's great pump hall whose two
pistons start when it is switched on, filter beds under a walkway, a
gallery of stairs winding up over themselves, the pump control room, the
lift up to the way out. Raised in waste2's own palette.

- `StationEntry`: the start. Terraces stepping down into the station, a
  gallery along one wall over them with a gap to drop through; guards
  appear on the lowest terrace as the player comes down; a stash behind a
  panel in a block on the lowest terrace.
- `PumpStation`: a hub. Two great pistons in a pit of water, a control
  platform up a lift, a catwalk across the hall over the pistons up a
  stair, joined to the platform. The switch on the control wall starts the
  station (waste2's "Pumping Station One activated"): the pistons drive,
  the water sprays, the ways on open and guards come. A switch shot high
  on the platform's face blows a panel off a stash (waste2's shot secret).
- `FilterBeds`: deep beds of water across a hall, swum under the planks over them, a
  walkway along the high wall over its walk, up a stair, or thrown up to
  by a pad in some seeds.
- `ValveGallery`: a narrow gallery of stairs winding up over a flooded well,
  two flights or three, landings stacked at its ends, sometimes a lift to
  the first.
- `PumpControl`: the key room. A control deck over the floor of a room, a
  sump of water under it, the key on the deck up a lift or a stair; taking
  it opens the closets.
- `StationExit`: the end. A door (a key's, as a gate), then a shaft, the
  way out on a platform high at its end, up a tall lift (waste2's) or a
  long stair.

## WASTE2_FOES

waste2's foes: gunners and soldiers, flyers and technicians, gladiators
and berserkers deeper in.

## StationEntry

The start: terraces down into the station under a gallery.

## StationEntry.rise

The terraces, three lifts apart, stairs down each.

The gallery along the high wall over the terraces, a gap in its
rail over the lowest to drop through.

A block on the lowest terrace, a stash behind a panel in it.

Coming down, guards appear on the lowest terrace.

## PumpStation

The pump hall: two pistons in a pit of water, a control platform, a
catwalk across over the pistons; the station's switch starts it all.

## PumpStation.rise

The pit of water and the pistons in it.

The control platform, its lift; the catwalk across, its stair,
and the walk joining them along the low wall.

A stash in the platform behind a panel a shot switch blows off.

A closet deep in the platform the station's guards teleport out of.

The station's switch: the pistons drive, the water sprays, the
ways on open, guards come.

## FilterBeds

Deep beds of water across a hall, planks over them, a walkway along
the high wall over its walk.

## FilterBeds.rise

The beds, shallow water across the hall short of the high walk,
a plank over each.

The walkway along the high wall, its stair at the near end.

A pad between the beds throws the player up onto the walkway.

A block in the far low corner, a stash behind a panel in it.

## ValveGallery

A narrow gallery of stairs winding up over themselves, landings stacked
at its ends.

## ValveGallery.rise

Up the low band from the near end, a walk on to the far.

Back up the high band from the far end, a walk on to the
near.

The well under the flights, deep, a stair up out of it.

A valve's stash behind a panel in the first flight's side.

## PumpControl

The key room: a control deck over the floor, a sump of water under it,
the key on the deck.

## PumpControl.rise

The sump under the deck, steps out of it.

## StationExit

The end: a door, a shaft, the way out on a platform high at its end up
a tall lift or a long stair.

## StationExit.rise

The platform high at the far end, the way out on it.

## WASTE2_STRETCHES

waste2's stretches: [name, role].

## make_waste2

One of waste2's stretches by its name.
