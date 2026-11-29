# shadows

Q3 blob shadows (cg_players.c CG_PlayerShadow, cg_shadows 1).

Every frame each player drops a small box 128 units down through the world;
where it lands the markShadow shader is laid on the ground as a temporary
impact mark (CG_ImpactMark), 24 units in radius, turned with the legs and
fading with the height the player is at. `CastShadows` walks the world's
players, bots and bodies and collects those marks for the frame to draw;
no mark is kept on the world.

Two things are spared without changing what is drawn: a body whose mark
could not be in the view is passed over (`ShadowSight`), and one that has
not moved since the last frame takes the polygons its mark was cut into then
(`ShadowCut`) instead of cutting them out of the world again.

## SHADOW_DISTANCE

cg_players.c SHADOW_DISTANCE and the mark's radius; cg_main.c's shader.

## shadow_caster

A view of the level's collision that traces CG_PlayerShadow's box (mins
-15 -15 0, maxs 15 15 2) about a player's origin.

## shadow_strength

How dark a shadow is `fraction` of the way down its trace: it fades out
with height (CG_PlayerShadow's alpha).

## ShadowCut

A shadow's mark as it was cut: where the trace landed, the way the ground
faces there, the yaw the mark is turned to, and CG_ImpactMark's polygons.

## ShadowSight

The cone a view sees within: from `eye` along `forward`, the sine and
cosine of the angle from its axis to its corners.

## ShadowSight.misses

Whether a ball lies wholly outside the cone.

## CastShadows.sight

The view the marks are for (None: every body casts), last frame's
cuts, and this frame's.

## CastShadows.movers

Brush models (doors, plats): the original traces the world alone.

## CastShadows.legs_yaw

The yaw the mark turns with: a rig's legs (cent->pe.legs.yawAngle), in
radians.

## CastShadows.cast

CG_PlayerShadow for one body whose eyes are `height` above its origin.

No shadows when invisible.

The mark lies somewhere down the trace, SHADOW_RADIUS about it.

No shadow if too high.
