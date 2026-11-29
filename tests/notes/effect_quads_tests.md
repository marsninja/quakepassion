# effect_quads_tests

The effect scene's instanced quads and its one walk over a world's effects.

## test effect quads pack one record per quad and split runs on texture or blend

A zero axis faces the camera; the second axis is carried as given.

## test a bot typing a chat line wears the talk balloon over its head

Without the balloon's art the players are not looked at.

CG_PlayerFloatSprite: 48 over the origin, 10 units in radius.

## test the rail is its core alone by default, lowered as CG_RailTrail lowers it

start[2] -= 4, then cg_oldRail nudges both ends down 8.

With the spiral the core is not nudged.

## test the rail's spiral leaves a ring every other step, turning 20 degrees, drifting outward

A 100-unit beam: steps 0, 5 ... 95 leave rings at 0, 10 ... 90.

The first sits 20 units along the lowered beam, 4 off its axis.

Two 10-degree steps between rings.

TR_LINEAR at 6 units a second along its perpendicular.

A ring lives 600 ms plus half its step in milliseconds: the ring of
step 90 goes at 645 ms, the first at 600.

## test an award floats its medal over a bot for two seconds, under a talk balloon

A gauntlet frag raises the gauntlet medal over the bot that made it.

A second frag inside three seconds is Excellent, which replaces it.

CG_PlayerFloatSprite: the medal 48 over the origin, 10 units in radius.

While it types, the balloon shows instead (CG_PlayerSprites' order).

The human's own medal shows only in third person: an Impressive is
kept on its score for the sprite's two seconds, then taken down.
