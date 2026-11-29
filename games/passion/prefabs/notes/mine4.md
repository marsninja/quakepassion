# mine4

Prefabs drawn from Quake II's mine4, the Lower Mines: the deepest
workings, unstable and caving in. A landing high over a flooded cavern; a
gallery half under water with a timber walk over its planks; a drift whose
floor has fallen into the drift under it; an ore crusher's hall of
slamming presses over a conveyor; a cavern of lava with an ore cart over
it and a gallery round it; the key in an ore vault; the cage up to the way
out. Raised in mine4's own palette.

- `LowerLanding`: the start. A landing high over a cavern's flooded floor,
  a stair down the wall and a lift cage beside it; the help computer's
  warning ("Unstable conditions ahead"); floaters come as the player gets
  down, a guard walks the floor; a panel in a rock pillar under the
  landing breaks open on a stash (the secret); fallen rocks break when
  shot.
- `FloodedGallery`: a gallery flooded along its length, a walk of planks
  on piers over the water broken twice where it is swum; rocks come down
  as the player wades in and something swims at the gaps.
- `CaveIn`: a drift whose floor has fallen through into the drift under
  it: walking in shakes the ground and brings the roof down in blasts;
  down the rubble into the lower drift and back up through the hole on an
  updraft (or a cage); the lower drift goes on under it all; floaters come
  up out of it.
- `OreCrusher`: a hall of presses slamming down into a conveyor pit, ore
  carts riding along it, a catwalk along the wall over it all; guards come
  as the player walks in, a gunner walks the catwalk.
- `LavaCavern`: a cavern over lava, a conveyor's causeway raised across it,
  an ore cart riding across beside it, a gallery along the wall over the
  floor; floaters come over the lava as the player crosses, one is sent
  onto the gallery (a hub).
- `OreVault`: the key in an ore vault behind a door a button opens up a
  stair; taking it opens the closets.
- `LiftCage`: the end. A door (a key's, as a gate), a shaft, a lift cage up
  to the way out on a ledge high over a sump; rocks come down as the cage
  rises.

## MINE4_FOES

mine4's foes: gunners and floaters, a tank deeper in.

## rock_fall

Fallen rocks: a lump of rock `size` cells square and two lifts high at
(x, y) on lift `z` that breaks apart when shot.

## LowerLanding

The start: a landing high over a flooded cavern, a stair down the wall
and a lift cage beside it.

## LowerLanding.rise

The landing over the cavern's floor; a stair down the south wall, a
lift cage by the north wall.

The flooded floor beyond, steps out of it on both sides.

The floor under the landing a step down; a rock pillar on it, a
stash behind a panel in it.

Floaters come as the player gets down; a guard walks the floor.

## FloodedGallery

A gallery flooded along its length, a walk of planks over the water on
piers, broken twice where it is swum.

## FloodedGallery.rise

Wading in brings rocks down from the roof; something swims.

## CaveIn

A drift whose floor has fallen through into the drift under it.

## CaveIn.choose

A ceiling nine lifts and more over the floor the updraft lands on.

## CaveIn.rise

The ground at the near end; the floor beyond it over the lower
drift; the hole where it fell through, the rubble down it.

What is left of the floor beside the hole heaved up a step.

The lower drift flooded beyond the hole.

Back up on the far side: an updraft three cells back from the
floor's edge, or a cage.

A stash in the ground's face, under the near end.

Walking in shakes the ground and brings the roof down in blasts;
floaters come up out of the lower drift.

## OreCrusher

A hall of presses slamming down into a conveyor pit, ore carts along
it, a catwalk along the wall over it all.

## OreCrusher.rise

The conveyor pit down the middle, a step out at each end, an ore
cart riding along it.

The presses slamming down into it.

A channel flooded along the north wall under the catwalk.

The catwalk along the north wall, a stair up at each end.

## LavaCavern

A cavern over lava, a conveyor's causeway raised across it, an ore cart
riding across beside it, a gallery along the wall over the floor.

## LavaCavern.rise

An ore cart riding across the lava south of the causeway.

The gallery along the north wall over the floor's margin, a stair
up to it at its west end.

Floaters come over the lava as the player crosses; one is sent
onto the gallery when the player reaches it.

## OreVault

The key in an ore vault behind a door a button opens up a stair; taking
it opens the closets.

## LiftCage

The end: a door, a shaft, a lift cage up to the way out on a ledge high
over a sump.

## LiftCage.rise

A sump of slime under the ledge.

Rocks come down as the cage rises; guards wake on the floor.

## MINE4_STRETCHES

mine4's stretches: [name, role].

## make_mine4

One of mine4's stretches by its name.
