# brushwork

Brushwork: an arranged, dressed expedition as map items, the brushes and
entities a map file holds and the studio and the level compiler read.

The massing's shell becomes the world's structural brushes, each side
dressed by the kit of the space it faces: floor on top, ceiling beneath,
wall on the sides, sky over an open court. The dressing's boxes join them,
and its lamps become light entities.

## shell_brushes

The structural brushes: the shell's boxes with the materials of the
space each faces.

## shell_brush_steps

`shell_brushes` a step at a time, into `found`.

Open sky lights the court beneath it, as Quake II's does.

A side with no air across it faces only solid or the void outside:
never seen, so never drawn.

## side_sees_air

Whether any cell across one side of a box (0 +x, 1 -x, 2 +y, 3 -y, 4 +z,
5 -z) is air.

## lamp_item

A light entity for a lamp.

## map_items

The map items of an expedition: the world (structure and dressing),
then the lamps, then `extra` entities (the population).

## sky_kit

The kit whose sky a level shows: the one over most of its open floor.

## map_item_steps

`map_items` a step at a time, into `items`.

What the level's sky is (games/passion/sky.jac).

The liquid fills the room's lowest floor across its whole box;
inside the solid it is nothing.

Said outright in each side's contents (lava 8, slime 16, water 32),
not left to the material's name.

## start_item

Where to stand a player in a space: on its stage, facing the room's
middle (an `info_player_start`).
