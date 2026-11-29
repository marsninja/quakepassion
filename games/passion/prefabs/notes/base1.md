# base1

Prefabs drawn from Quake II's base1, the Outer Base: a canyon under the
sky outside the base, a bridge over the stream at its bottom, a yard
round a control tower with walkways out of it high up, the base's
elevator, its communication centre, a security room up a lift, the way
out on a landing pad. Its panels spark on timers everywhere (base1's
func_timers and relays), charges go off, guards appear (TRIGGER_SPAWN).
Raised in base1's own palette.

- `CanyonGate`: the start. A canyon, rock along its walls, the base's
  bunker across its far end and its door; ways on from the bunker and
  the canyon's sides. The help computer gives the first objective; broken
  panels spark by the bunker; guards appear in the bunker as the player
  climbs its steps; a panel in the canyon's wall breaks open on a stash
  when shot (a secret); by the dice a natural arch spans the canyon, a
  guard on it, a ramp up to it.
- `CanyonBridge`: a gorge, a deep stream (or a channel of slime) far down at
  its bottom, split by the bridge's pier with a culvert through it under the
  water, a metal bridge over it, now and then a spur off it to a lookout;
  steps out of the stream and a stair up the gorge's wall for whoever falls. Halfway over,
  charges go off along the bridge and guards appear on the far side.
- `ControlYard`: a yard round a control tower, a flooded sump in the corner
  its walkways make, a ramp up to the tower's top and walkways from it to ways
  on high in two walls; ways on below too (a hub). The tower may be hollow, a control room in its foot whose console
  establishes the communication link (base1's objective), charges and
  guards answering; a cargo lift may ride its side; panels spark, guards
  walk round it.
- `BaseElevator`: the base's elevator (base1's "Locate base installation
  elevator"): a landing over a shaft room, the elevator riding between
  them (running, or called by a button), a stair down the wall beside it;
  gone down or come up by the dice; guards appear as it arrives.
- `CommCenter`: a two-floor control room, a gallery round its walls up
  two stairs, consoles in the middle; the console on the gallery sends
  the message (the objective moves on), charges go off and guards appear
  on the floor below; ways on from both floors.
- `SecurityRoom`: the key on a control deck up a lift or a stair; taking
  it opens the closets and moves the objective on; the consoles spark; a
  vent panel breaks open on a stash.
- `LandingPad`: the end. A door (a key's, as a gate) out to a pad under
  the sky, the way out on it, low up a few steps or high on a tower up a
  lift; guards appear in the yard as the player comes out, and the pad's
  charges go off as the player climbs onto it.

## sparking

A broken panel at (x, y), `z` lifts up, sparking out the way `direction`
goes every `every` seconds (base1's func_timer), a relay a tenth of a
second on throwing a second burst (its paired relays). Answers the
timer's cue.

## charges

Charges going off one after another at `points` ([x, y, z] each), a
`gap` of seconds between them, when `cue` fires.

## base1_reward

What a secret of base1's holds.

## CanyonGate

The start: a canyon, rock along its walls, the bunker across its end.

## CanyonGate.rise

The natural arch across the canyon, and the ramp up to it along
the far wall.

The stash: a closet in an outcrop of the canyon's wall, behind a
panel that breaks when shot.

Broken panels by the bunker's mouth, sparking now and then.

Guards appear in the bunker as the player climbs its steps.

A guard walking the canyon's floor.

## CanyonBridge

A gorge, a stream far down at its bottom, a metal bridge over it (and a
spur off it to a lookout); a stair up the gorge's wall.

## CanyonBridge.rise

The stream (or slime) deep down the gorge's middle, split by the
bridge's pier, a culvert through the pier under the water, steps
up out of it either side of the pier; the bridge over it all, and
the stair up the near wall.

The spur off the bridge's middle to a lookout against the far wall.

Halfway over, charges go off along the bridge, one after another,
and guards appear on the far side.

## ControlYard

A yard round a control tower (hollow, a control room in its foot, or
solid), a ramp up to its top and walkways from it to ways on high in two
walls.

## ControlYard.rise

The ramp up the tower's south face, climbing east.

The walkways: north to the wall, east to the wall.

Pipes laid across the yard's aisles, stepped over.

The sump in the corner the two walkways make, deep, its steps along
the side by the east walkway.

The control room in the tower's foot, its door on the north face
under the walkway; its console establishes the link, and charges
and guards answer.

A cargo lift riding up and down the tower's west face.

The tower's panels spark; guards walk round it and along the
east walkway.

Coming in, the objective moves on; at the ramp's top, guards appear
on the walkways.

## BaseElevator

The base's elevator: a landing over a shaft room, the elevator riding
between them, a stair down the wall beside it.

## BaseElevator.rise

The landing, a deck over the shaft room's near end; the elevator's
car beside it, four cells square.

Called from the landing or from the floor below.

A pipe laid across the floor past the car, stepped over.

The stair down the side wall beside the car, a lift a cell.

Guards appear on the floor below as the car comes down to it.

Under the landing, its machinery sparking.

## CommCenter

A two-floor control room, a gallery round its walls up two stairs,
consoles in the middle; the console on the gallery sends the message.

## CommCenter.rise

The gallery round the walls, three cells deep.

The stairs up to it: one climbing along the south side, and (when
`twin`) one back along the north side.

A stretch of the gallery's inner edge unrailed on the east side, to
drop to the floor.

A wall across the floor past the first stair, under the gallery too,
a gate over a sill through it on the south side.

Consoles down the middle (on a low dais, or on the floor).

The console on the gallery's far side sends the message: the
objective moves on, charges go off and guards appear below.

The guards: one walking the gallery, others on the floor.

## SecurityRoom

The key on a control deck up a lift (or a stair); taking it opens the
closets.

## SecurityRoom.rise

The deck over the floor's far end, climbed by a stair along the
wall; cabinets stored under it.

Consoles along the deck's back wall.

The key: taking it opens the closets and moves the objective on.

A vent panel low in the near wall breaks open on a stash.

## LandingPad

The end: a door out to a pad under the sky, the way out on it, low or
high on a tower up a lift.

## LandingPad.rise

A tower: the pad high on it, the lift up its near face.

Out in the yard, guards appear; on the pad, its charges go off.

## BASE1_STRETCHES

base1's stretches: [name, role].

## make_base1

One of base1's stretches by its name.
