# impact_tests

Shots striking walls: each game's ricochet sounds and Q3's impact marks,
their pool and fading, their cut to the faces they lie on, and the sky taking
nothing.

## wall_map

A wall across the +x axis, its face at x = 100.

## test each game's shots ricochet with its own odds and sounds

Q1 TE_SPIKE: tink1 four times in five, else ric1, ric2 or ric3.

Q2 TE_GUNSHOT: three times in sixteen; TE_SHOTGUN never.

Q3: the machine gun always ricochets, the shotgun never.

## test Q3 shots mark the world, never movers or the sky, and other games leave none

A door (brush model 3) and SURF_NOMARKS take the burst but no mark;
the sky takes nothing at all.

## test Q3 hits burst as CG_MissileHitWall makes each weapon's

weapon: explosion, sprite (16 out from the wall), life, light, sound, mark.

CG_MakeExplosion skews its start back by up to 63 ms.

## test Q3 blood spurts from bodies, never the rail's or the viewer's own

A rocket striking someone bleeds and bursts; a plasma bolt only bleeds.

## test marks wear away after ten seconds and the oldest gives way to a new one

Without a level's surfaces each mark is one polygon, its own square.

## mark_world

A wall at x = 100 facing -x, standing on the floor z = 0, and the floor
itself, in one leaf; `nomarks` gives the wall SURF_NOMARKS.

## test a mark is cut to the faces it lies on, as R_MarkFragments cuts it

10 units above the floor a 16-unit mark would hang below the wall.

On the wall, and inside the mark's turned square.

Cut at the wall's foot; the floor, square to the shot, takes none.

Nothing behind the square: no mark is left.

A SURF_NOMARKS wall takes none.
