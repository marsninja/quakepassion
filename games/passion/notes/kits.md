# kits

Kits: the materials of each district, taken from the original levels.

Each kit is one level's own palette, read off how that level uses its
textures (scripts/passion_corpus.jac lists, for every texture of every
level, the area it covers on floors, walls and ceilings and on narrow trim):
the floor it is walked on most, the wall it shows most, its ceiling, the
narrow texture its edges are trimmed with, the supports its walls are
ribbed with, the panels that set off a wall, the texture its lights are
made of, its doors, sky and liquid. Materials are named as the studio names
them (`q1:e1m1/tech08_1`, `q2:e1u1/metal2_1`, `q3:textures/...`).

## Kit

One district's materials, how big its textures are drawn (`scale`, world
units a texel; Quake III's large images are drawn at half), the colour and
strength of its lamps, how bright its darkest corners stay (`ambient`), and
the source level it was read from.

## Kit.walls

Other walls, floors and ceilings the level uses, for rooms that
take a variant of the district's look.

## kit_surfaces

A room's wall, floor and ceiling: the kit's own, or for a room taking a
variant (`variant` above 0) one of the others the level uses.

## kit_water

A water a kit's game has, for a pit that must stay wadeable when the
kit's own liquid would kill.

## kit_from_row

A kit from a row of `LEVEL_KITS` (one original's own palette): what it
lacks (a sky, a liquid) taken from the first kit of its game.

## ALL_KITS

The hand-picked kits, then every original's own (`level_kits.jac`), in
the order `LEVEL_KITS` lists them.

## level_district

The district of an original's own kit (`game:map`), or the first kit of
its game when it has none.

## kit_of

The kit of a district (districts past the last kit wrap round).
