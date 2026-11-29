# trail

Q2's player trail (p_trail.c): the player leaves up to eight breadcrumbs,
one whenever the last has gone out of their sight, and a monster that has
lost sight of them follows the crumbs laid since it last saw them, oldest
first.

## PlayerTrail

The trail: its clock (level.time) and the time to the next 0.1 s
server frame.

## TrailMark

One crumb: where the player was, when, and the heading (degrees) they
came to it on from the crumb before (PlayerTrail_Add's vectoyaw), which a
monster taking the crumb turns to.

## TrailTick

ClientBeginServerFrame: once a 0.1 s server frame, a living player who
cannot see the last crumb (visible(): from the eye to the crumb's origin)
drops one where they stand (PlayerTrail_Add of s.old_origin, which
G_RunFrame has just copied from s.origin).

## TrailTick.follow

Spawned on the trail itself, the tick skips the search through the
world's edges.

## next_crumb

PlayerTrail_PickNext: the oldest crumb laid after `since`; with none
newer the ring comes round to its oldest crumb again.

## first_crumb

PlayerTrail_PickFirst: the crumb a monster that has just lost the player
starts on. The oldest laid after `since` if `eye` can see it; else the one
before it, if that is in sight; else the first all the same. A crumb is
seen at its origin, as visible() sees an entity with no view height.

The crumb before it in the ring: the newest older one, or, before the
oldest, the newest of all.
