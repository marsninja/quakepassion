# q3dm0

Prefabs drawn from Quake III's q3dm0, Introduction: a small arena to
learn in, two floors and a sunken pit, a teleporter up to a ledge, its
voice speaking at each threshold (q3dm0's triggers, timers and delays).
Quake III's arenas hold no foes of their own; q3dm0's are army, knight,
ogre. Raised in q3dm0's own palette.

- `IntroHall`: the start. A vestibule behind sliding doors (q3dm0's pair
  at its gate), then a hall with a gallery over an arcade along one wall
  (or round three), climbed by a stair, a lift or a jump pad; a hint at
  the threshold and again a moment later; ways on from the floor and the
  gallery.
- `IntroLoop`: a hall, a platform across its far end over an undercroft,
  reached by a teleporter at the near end, a stair up its side or a jump
  pad; a drop back down; ways on from the platform and the undercroft.
- `IntroPit`: the hub. A sunken pit inside a ring of floor, stairs down on
  two to four sides, a teleporter (or a jump pad) up from the pit to a
  balcony over the ring and a drop back; a second balcony now and then; a
  guard walking the ring; ways on from the ring and the balconies.
- `IntroSwitchback`: a deck over half a hall, a stair floating up the far
  wall and a bridge across to the deck (or a lift), the floor running on
  under both; ways on from the deck (forward or back over the way in) and
  from the floor under it.
- `IntroVault`: the key room. A gallery round three walls, the key on its
  far side, climbed by a stair, a lift or a jump pad; taking it opens the
  closets under the gallery.
- `IntroPortal`: the end (or a gate). The exit on a platform over an
  undercroft, thrown up to by a jump pad, climbed by a stair or reached
  by a teleporter; climbing to it brings a foe in by teleporter below.

## Q3DM0_FOES

A foe for q3dm0's stretches.

## IntroHall

The start: a vestibule behind sliding doors, a hall with a gallery over
an arcade, climbed by a stair, a lift or a jump pad.

## IntroHall.rise

The vestibule's wall and the sliding pair in it.

The gallery along the -y wall over an arcade (and round the far
and +y walls).

A stair up beside the gallery, its top stepping across onto it.

A stretch of the gallery's edge to drop from.

The arena's voice at the threshold, and again a moment on.

The gallery's guards wake as the player comes to the hall's middle.

## IntroLoop

A hall, a platform across its far end over an undercroft, reached by a
teleporter, a stair or a jump pad; ways on from both.

## IntroLoop.rise

Pillars holding the platform's edge up, clear of the drop.

The drop back down, at the platform's far side from the stair.

The platform's guards wake as the player walks under it.

## IntroPit

The hub: a sunken pit in a ring of floor, stairs down into it, a
teleporter or a jump pad up from it to a balcony over the ring.

## IntroPit.rise

The ring, and the pit sunk inside it.

Columns at the ring's corners.

The balcony over the ring's +y side, and the way up to it from the
pit: a teleporter at its middle or a jump pad by its edge.

The drop back to the ring.

A guard walks the ring; the balcony's wake as the player reaches it.

## IntroSwitchback

A deck over half a hall, a stair floating up the far wall and a bridge
across to it (or a lift), the floor running on under both.

## IntroSwitchback.rise

The deck over the -y half.

Up the +y wall from the near end, a bridge across to the deck.

Up the +y wall from the far end, back toward the way in.

The deck's edge to drop from, by its far end.

The deck's guards wake a moment after the player sets foot on the
way up.

## IntroVault

The key room: a gallery round three walls, the key on its far side,
climbed by a stair, a lift or a jump pad; taking it opens the closets under
the gallery.

## IntroVault.rise

The gallery round the -y, far and +y walls.

An edge of the gallery to drop from.

## IntroPortal

The end (or a gate): the exit on a platform over an undercroft, thrown
up to by a jump pad, climbed by a stair, or reached by a teleporter.

## IntroPortal.rise

Reaching the platform brings a foe in below, by a teleporter sealed
under the floor.

## Q3DM0_STRETCHES

q3dm0's stretches: [name, role].

## make_q3dm0

One of q3dm0's stretches by its name.
