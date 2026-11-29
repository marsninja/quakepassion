# q3open_parts

What the arenas open to the sky share (q3dm17 to q3dm19, q3tourney3 and
q3tourney6 above all): how high their sky stands, how far their void falls,
the low shelves a fall lands on and the small chambers behind their walls.

## OPEN_AIR

Lifts of air over a stretch's highest floor where the sky is open, as the
originals' skies stand a thousand units up; and lifts from a stretch's lowest
ledge down to its void's floor, further than a body is reckoned to fall, so
the void is a void and no place to walk (its hurt and its ways back are still
there for who falls).

## foot_shelf

A rock shelf low in the void, the cells x0..x1, y0..y1 with its top on lift
`z`, under the edge `lip` ([x0, y0, x1, y1] on lift `lip_z`), kept clear of
railings to step off: who lands on it, a pad at (px, py) throws back up to
(lx, ly) on lift `lz`, `land` that landing's edge kept clear (the foot of
q3dm19's void, the floor of q3tourney3's abyss).

## chambers

Chambers behind a wall, in a row along x: the cells x0..x1, y0..y1 on lift
`z`, the wall on the cell line `wall_y` (y0, or y1 - 1), a partition every
`every` cells and a way in three cells wide through the wall to each. Their
floors stand a lift over `z`, their ceilings `high` over it, rock from there
up to lift `top`. Answers each one's middle [x, y].

## chambers_across

The same in a row along y: the cells x0..x1, y0..y1, the wall on the cell
line `wall_x` (x0, or x1 - 1). Answers each one's middle [x, y].
