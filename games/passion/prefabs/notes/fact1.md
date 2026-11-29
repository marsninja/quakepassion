# fact1

Prefabs drawn from Quake II's fact1, the Receiving Center: a factory's
docks over channels of slime with crates riding a conveyor, belts climbing
one over another under a crane, a processing floor of vats under a
catwalk ring, a hall whose door is opened elsewhere, a freight lift, the
key in a shipping office, the loading bay out to the processing plant.
Raised in fact1's own palette.

- `ReceivingDock`: the start. A dock, a channel of slime across it bridged
  once or twice, a gantry along the wall over it all, crates riding a
  conveyor along the other wall once its switch is thrown (fact1's three
  belts set going one after another); the help computer's objective;
  guards come as the player crosses; a crate breaks open on a stash (the
  secret), others break when shot.
- `SorterBelts`: two conveyors raised along a hall, the second over the
  first, up a ramp or a lift; a crane riding a crate along under the roof;
  guards on the upper belt come as the player climbs the first.
- `ProcessingFloor`: a floor of two long slime vats with presses pumping in
  them and a walk across each, a catwalk ring over it ridden up to by a lift or climbed by a stair, and a
  bridge across the ring (or not); ways on from the floor and the ring (a
  hub).
- `SlimeCanal`: a canal of slime across a hall's whole sub-floor, a pier out
  along its middle, a barge shuttling on to the far bank; a gantry along its
  wall the long way round.
- `RemoteDoor`: a hall whose way on is shut ("This door is opened
  elsewhere"); the switch is in a control room on stilts over the floor,
  up a stair or a lift; throwing it opens the way and brings guards.
- `FreightLift`: a shaft, a landing high along its wall, the freight
  platform between; entered at the foot or at the top, by the seed.
- `ShippingOffice`: the key in an office up a lift or a stair over a store
  of crates; taking it opens the closets.
- `LoadingBay`: the end. A door (a key's, as a gate), a loading bay, a
  shutter over the dock the way out is on, raised by a switch on the bay's
  wall or by shooting one high over it.

## FACT1_FOES

fact1's foes: soldiers and gunners, berserkers and hovers, a gladiator
deeper in.

## crate

A crate two cells square and two lifts high at (x, y) on lift `z` that
breaks apart when shot.

## ReceivingDock

The start: a dock, a channel of slime across it, a gantry over it all,
crates riding a conveyor along the other wall.

## ReceivingDock.rise

The channel of slime across the dock, bridged once or twice.

The conveyor along the south wall, its crates set going one after
another by the switch on its near end.

The gantry along the north wall over the floor and the channel, a
stair up to it on the far floor.

Its steps rise out of the floor as the conveyor starts.

A crate stack by the near wall, a stash in it behind a panel.

Crossing the channel brings the far floor's guards out.

## SorterBelts

Two conveyors raised along a hall, the second over the first; a crane
riding a crate along under the roof.

## SorterBelts.rise

The first belt down the middle, a ramp up its near end; the second
along the north wall over it, up a ramp from the first's far end
or a lift from the floor.

A slime drain along the north wall under the upper belt.

The crane riding a crate along under the roof.

Climbing the first belt brings the upper belt's guards out.

## ProcessingFloor

A floor of slime vats with presses pumping in them, a catwalk ring
over it, a bridge across the ring.

## ProcessingFloor.rise

The bays between and beyond the vats a step down.

Two long vats of slime down the floor, a walk across each.

Presses pumping in the vats.

Guards wake on the floor as the player walks in; on the ring as the
player comes up.

## SlimeCanal

A canal of slime across the whole sub-floor, a pier out along its
middle, a barge shuttling on from the pier's end to the far bank; a gantry along
its wall the long way round.

## SlimeCanal.rise

The pier along the middle, a step above the banks.

The barge between the pier's end and the far bank.

The gantry along the south wall, a stair up from the near bank, a
lift down to the far one.

Halfway along the pier guards come on the far bank.

## RemoteDoor

A hall whose way on is opened from a control room on stilts over its
floor.

## RemoteDoor.rise

The control room on stilts over the near end of the floor.

And under the control room.

The way on, shut until the switch in the control room is thrown.

## FreightLift

A shaft, a landing high along its wall, the freight platform between.

## FreightLift.rise

A slime sump under the landing.

Arriving at the other end brings its guards out.

## freight_guard

A guard for a high landing: a gunner, or a heavy one deeper in.

## ShippingOffice

The key in an office up a lift or a stair over a store of crates;
taking it opens the closets.

## LoadingBay

The end: a door, a loading bay, a shutter over the dock the way out is
on.

## LoadingBay.rise

The shutter across the bay before the dock, raised by a switch on
the bay's wall or by shooting one high over it.

## FACT1_STRETCHES

fact1's stretches: [name, role].

## make_fact1

One of fact1's stretches by its name.
