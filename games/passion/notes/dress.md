# dress

Dressing: the detail that makes carved space read as architecture.

Read off the massing once everything is carved, so it fits whatever the
archetypes and corridors made:

- baseboards where floor meets wall, and a cornice where wall meets ceiling,
  each run merged along its wall;
- pilasters ribbing the walls at a steady rhythm, on plinths, where the
  wall stands whole from floor to ceiling, and on every other one a lamp;
- lamps in the ceiling of low wide rooms, and along corridors;
- railings along the edges of balconies, bridges and stairs over a drop;
- frames round the doorways corridors open in a space's walls.

Everything is boxes of brush sides with the kit's materials, and lamps as
points with a level and a colour (light entities, which the bake reads).

## DARK_FLOOR_SHINE

How much of a lamp's level must be left at a floor for it to count as lit
(light falls a level a unit from the lamp).

## Lamp3

A lamp: where it is, how bright (a light entity's `light`) and its colour.

## Dressing

What the dressing made.

## Dressing.lit

How many lamps each space was given.

## box_brush

A box brush with a material for each side (+x, -x, +y, -y, +z, -z),
mapped to the world at `scale`; sides in `glowing` give light.

## plain_box

A box all of one material.

## direction_step

The step of a horizontal direction (0 +x, 1 -x, 2 +y, 3 -y).

## wall_strip

A strip along the wall on side `direction` of a run of cells: from cell
`start` to `finish` (inclusive) along the wall, at heights `low`..`high`,
standing `depth` out from the wall. `line` is the cell coordinate across
the wall (x for walls facing x, y for walls facing y).

## run_cell

The cell at (`line`, `along`) for a wall facing `direction`: walls facing
x run along y, walls facing y along x.

## dress

Dress the massing.

## dress_steps

`dress` a step at a time, into `made`: the passes over the whole massing
pause after each of its layers.

## wall_stands

Whether a wall stands at a cell: solid there and for six lifts above (or,
for a cornice, below), so a stair's riser or a ledge is not taken for one.

## tall_room

Whether the space whose air a cell is (by owner number) is a room high
enough for a cornice.

## in_room

Whether the space whose air a cell is (by owner number) is a room, not a
corridor or a window.

## edge_trims

Baseboards and cornices: runs of cells along a wall, at a floor (solid
below) or under a ceiling (solid above).

## edge_trim_steps

A lower band of the wall in the kit's second
material, and a rail along its top.

## pilasters

Pilasters along the walls of rooms (not corridors) where the wall
stands whole from floor to ceiling, every few cells, with a lamp on every
other one.

The walls of this space facing `direction`: the cells along
the box's side, at each floor level.

A traced room's walls stand anywhere in its box, not only on
its sides: every line across it is looked along.

The wall must stand whole beside the cell, and the
cells either side be floor at this height too.

## pilaster_box

The box of a pilaster (or anything standing out from a wall) on side
`direction` of the cells at `line`, from `start` to `finish` along the
wall, `low` to `high` up, `depth` out from the wall.

## facing_side

The side of a box that faces into the room from a wall on `direction`.

## add_wall_lamp

A lamp on a wall (or on a pilaster standing `depth` out from it): a
small glowing fixture and a light in front of it.

## lamp_strength

How bright a space's lamps burn: the kit's level, dimmer where tension
runs high.

## ceiling_lamps

Lamps hung under the ceiling of rooms whose ceiling is in reach, in a
grid; and along corridors.

A ceiling cell: lamp it on the grid, when the floor
below is near enough to light.

## dark_rooms

A lamp hung over each floor level of a room nothing else lit (a shaft,
a vault): over its stage, and at the middle of each upper level.

## window_bars

Bars across the middle of each window: uprights a hand apart, too close
for a body to pass, so a window lets through sight and nothing else.

A window through walls that face along x has its bars across y.

## kept_cell

Whether a cell is one a space keeps clear (its stairs, its stage) or is
beside one, so a railing never pinches the way onto a stair.

## court_lamps

Lamps over the open middle of a court, a grid of four, at a man's height
and more, as though the day came in.

## dark_floor_lamps

Lamps over the floors nothing lights: walking the floors on a grid three
cells apart, one with no lamp shining on it from close enough (`sources`, more
lamps already placed, each [x, y, z, level], with the dressing's own) gets a
lamp of no fitting hung over it, so a room stays lit whatever its steps and
sunken floors and however far off its ceiling stands. Floors under liquid
(`wet`, by cell index) stay as dark as they are.

What shines, by the block of 16 cells it hangs in.

## clear_line

Whether nothing solid stands between a lamp and a point (a walk along the
line a half cell at a time).

## hanging_lamps

Lamps hung over the open floor of big rooms, at each of their levels, a
grid six cells apart: what lights a hall's middle, where wall lamps do not
reach.

## glowing_pits

A low warm light over a pit of lava or slime, so the liquid glows.

## railings

Railings along floor edges of rooms that drop three lifts or more.

## railing_steps

Not on stairs, and only where the walk stays two
cells wide behind the railing.
