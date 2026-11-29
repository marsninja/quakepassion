# cast

The cast: everything a level made from an essence holds besides its
architecture, read from the essence's graph.

- **Gates**: each of the essence's doors stands where it stood, across the
  whole width of the new doorway, opening upward; one that wanted keys wants
  them still, one that something else opened is opened by it (its
  targetname), a secret one opens to a shot. Lifts stand in their shafts.
- **Openers**: a key lies where the essence's lay (or where a move put it);
  a plate to step on, a button to shoot or a monster to kill stands where
  the essence's opener was done from, and fires its gate.
- **The way out**: a gate of light where the essence's was; one fired by a
  chain is shut in a cage its openers lift. An arena has none of its own:
  it is cleared, and a counter of its foes' deaths opens a gate on its
  highest ground.
- **The population**, cast afresh: each stage of the essence's progression
  gets foes from the roster of all three games (weighted to its district's
  game) as strong in all as the essence's were there, and the health,
  armour, ammunition and weapons the essence had there, each in its
  district's game's own kind (`stage_budget`).

## Foe

A foe of the roster: its class, the game it is from, its role.

## CAST_ARMS

Weapons by game, each with how strong a pick-up it is (1 to 6).

## CAST_HEALTH

Supplies by game: health (classname, how much), armour (classname, how
much it absorbs), and each ammunition (classname, how much).

## Casting

What was cast: the entities (brush entities with their brushes), the way
out's box, where the start is, and tallies.

## Casting.solids

Solid the world keeps besides its shell: the rock a door opens
into (the shell is a cell thick, and outside it is nothing).

## origin_text

A point as a map's origin field.

## gate_name

The targetname a gate is fired by.

## key_item

The key item for a key token, and the game it is from.

## ground_game

The district game of the space a ground is in.

## ground_id

A key for a ground in a set of grounds taken.

## cast_level

Cast a level made from an essence.

## cast_start

The start, where the essence's was, facing as it faced.

## rock_over

Rock over a door that rises (from `low` to `high`): solid the height it
rises, over its box, so it opens into rock rather than out of the world.

No higher than the air of a space over it: rock there would stand
in that room.

## cast_gates

Doors and lifts. Answers the cells (x, y) they stand in, kept clear of
the population.

Doors of a double door fall on one box: one door each box.

A door stands in the doorway it bars; a mover the essence stood on
(a floor that lowered, a bridge) is floor here.

As tall as the doorway's lowest ceiling (six to nine lifts): above
that a body cannot reach, and a taller door would rise past the
rock over it.

The floor stands at the top, filling the shaft, lowers (all but
its lip) when it is touched, and rises again a few seconds
later: a lift both ways. Fired once and left down, it would
take away the ways over it, which the proof (tokens only
open) cannot see.

## areas_without

The areas of an essence a player reaches without `token` (nothing gives
it): where what gives it can be done before it is held.

## opener_ground

The ground an opener is done from in the level: of the grounds of the
places the essence's was done from (those a player reaches before its
token is held), the nearest its point that is firm floor (off any lift or
lowering floor, out of any doorway); else the nearest ground to its
point.

Only where it can be done before its own token is held: a button shot
from either side of the door it opens goes on the near side.

## cast_openers

Openers: each where the essence's was done from, firing its gate (a key
gives its key; the way out's openers lift the cage over the way out).

A floor that lowers works by itself (it is touched); nothing fires it.

A plate set in the floor, thrown by stepping onto it.

A button on a short column, fired by a shot.

An item whose pickup fires the gate.

## cast_teleporters

Teleporters where the essence's took a body: a trigger and a pad where
it stepped in, a destination where it came out.

## cast_jump_pads

Jump pads where the essence threw a body: a pad and a push where it was
thrown from, aimed (as Quake III aims its pads) to top out over where it
came down.

## standing_grounds

Grounds a thing may stand on: floor with a body's room over it, out of
liquid, off lifts, reached, away from doors and what is cast already.

## spread_pick

Of `pool`, the ground furthest from everything chosen so far (with a
little chance in it), taken.

## cast_population

The population, stage by stage to the essence's budget: foes as strong
in all as the essence's were in the stage (none much stronger than its
strongest), its health, armour and ammunition (as the damage it does) in
the district's game's own kinds, and a weapon for each it had, as strong a
pick-up in the district's game. Answers how many foes were cast (an
arena's gate counts them).

## cast_exit

The way out: a gate of light where the essence's was (the ground of its
way-out places furthest along the way), caged when the essence fired its
way out by a chain. An arena's stands on its highest ground, caged until
every foe is dead.
