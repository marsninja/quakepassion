# q3arena

Stretches shared by Quake III's arenas, each made for one arena by what
it is given: the arena it is drawn from (its palette), its name, the foes
that hold it (Quake III's arenas have none of their own, so each arena
names Quake's or Quake II's that suit it), and its touches (open to the
sky, liquid in its pits). Each arena's own module adds the stretch that
is its signature and makes these for the rest.

- `ArenaEntry`: a start. A hall of pillars, item plinths along its walls,
  the ways on from its far end and sides.
- `PadTower`: a tall room, a jump pad throwing a body up to a ledge across
  its far end and the way on there (and one at its foot).
- `ArenaAtrium`: a hub. A tall hall, balconies on two walls each thrown up
  to by a jump pad, a teleporter from one back down, a pit in its floor;
  ways on from the floor and both balconies.
- `ArenaVault`: a key room. The key on a ledge a jump pad throws a body up
  to; taking it opens the closets.
- `ArenaPortal`: an end (or a gate). A door (a key's, as a gate), the way
  out on a dais between pillars.

## arena_foe

A foe for an arena: of its `light` kinds, the `heavy` ones growing with
the danger (and more of them where `strong`).

## ArenaEntry

A start: a hall of pillars, item plinths along its walls.

## PadTower

A tall room, a jump pad throwing a body up to a ledge across its far
end and the way on there.

## ArenaAtrium

A tall hall, balconies on two walls each thrown up to by a jump pad, a
teleporter from one back down, a pit in its floor.

## ArenaAtrium.rise

The pit in the floor's middle: liquid when the arena has it, else a
sunken floor with steps.

## ArenaVault

A key room: the key on a ledge a jump pad throws a body up to.

## ArenaPortal

An end (or a gate): a door, the way out on a dais between pillars.
