# power2

Prefabs drawn from Quake II's power2, the Reactor: a lobby under a
control balcony with a laser fence below it, coolant channels with walks
and a gantry along them, the core chamber whose two conduits must be shot
out to expose it, a vent shaft of floors stacked over each other climbed
on updrafts, the data vault, the meltdown run along a catwalk over slime.
Raised in power2's own palette.

- `ReactorLobby`: the start. A lobby, a coolant pit of slime across its
  middle with a walkway over it, the control balcony across its far end
  up one stair or two; a laser fence across the way out under the
  balcony, switched off by a button on it. The help computer gives the
  mission (power2's coolant objective); guards appear on the balcony as
  the player nears its stair; a panel by the door breaks on a stash.
- `CoolantChannel`: a deep channel of coolant (water, or slime in the hot
  runs) down a hall, walks along both sides, a gantry over one walk up a
  stair, a bridge across, and sometimes a second drawn out by a button.
  Charges go off along the channel as the player gets halfway; flyers
  come in over it.
- `CoreChamber`: a hub. The core standing in a moat of slime, bridges over
  the moat, a gallery along the walls up a stair, lasers over the moat's
  corners. The two conduits on the core's faces, shot out (power2's
  counter of two), set off a chain of blasts, shake the chamber, drop the
  lasers, bring the guards and open the ways on.
- `VentShaft`: three floors stacked in a shaft, each open where the next
  is not, climbed by updrafts (power2's trigger_push) and lifts, or
  dropped down through; entered at the top or the bottom.
- `DataVault`: the key room. Racks on a server floor under a mezzanine,
  the key on the mezzanine up a lift (or a stair); taking it opens the
  closets below; the mezzanine's touch sets off charges.
- `MeltdownRun`: the end. A door (a key's, as a gate), then a catwalk over
  slime far below to the way out; as the player crosses, the reactor's
  blasts follow and the floor shakes.

## POWER2_FOES

power2's foes: gunners and berserkers, iron maidens and flyers,
gladiators deeper in.

## ReactorLobby

The start: a lobby, a slime pit across it, the control balcony across
its far end, a laser fence under the balcony.

## ReactorLobby.rise

The control balcony across the far end, its stairs up the walls.

The floor along the low wall a step down.

The coolant pit across the middle, slime, a walkway over it.

A block by the way in, a stash in it behind a panel.

The laser fence under the balcony and its switch on the balcony.

Guards appear on the balcony as the player nears its stair.

Up on the balcony a panel blows and flyers come in over the lobby.

## CoolantChannel

A deep channel of coolant down a hall, walks along both sides, a gantry
over one walk.

## CoolantChannel.rise

Stretches of both walks a step down.

The channel down the middle, its steps up at the near end.

The bridge across, and the one a button draws out.

The gantry over the far walk, its stair at the near end.

Halfway along, charges go off down the channel; flyers come in.

## CoreChamber

The core in a moat of slime, bridges over the moat, a gallery up a
stair; its two conduits shot out expose it and open the ways on.

## CoreChamber.rise

The floor either side of the moat a step down; the core's platform
a step up.

The moat: four strips of slime round the core's platform.

Bridges over the moat (face 2 always, the way in's side).

The gallery along the far wall (and the high wall), its stair.

Lasers over the moat's corners.

The two conduits on the core's faces: shot out together, they
expose the core.

## VentShaft

Three floors stacked in a shaft, each open where the next is not,
climbed by updrafts and lifts.

## VentShaft.choose

Entered at the top, left at the foot.

## VentShaft.rise

The first floor over the near end, the second over the far.

Entered over the near end at the top: the second floor over
the near end, the first over the far, each edge walked off.

A block on the ground floor, a vent's stash in it.

## DataVault

The key room: racks on a server floor under a mezzanine, the key on the
mezzanine up a lift.

## DataVault.rise

The mezzanine over the far end of the floor.

Racks on the server floor, under the mezzanine too.

## MeltdownRun

The end: a door, then a catwalk over slime far below to the way out,
the reactor's blasts following the player across.

## MeltdownRun.rise

Slime far below; the landings at each end, the catwalk between.

A dog-leg: out along the low wall, across, along the high.

Across the catwalk the blasts follow; at the end the floor shakes.

## POWER2_STRETCHES

power2's stretches: [name, role].

## make_power2

One of power2's stretches by its name.
