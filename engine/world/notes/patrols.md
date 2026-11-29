# patrols

Idle patrols and combat points. A monster whose `target` names a path_corner
walks the corner chain while idle (Q1 ai_walk/t_movetarget, Q2 ai_walk and
path_corner_touch); a Q2 monster with a `combattarget` runs to that
point_combat chain once it has an enemy, holding fire until it arrives. The
current goal is a Patrols or Holds edge, rewired at each corner.

## touches_corner

Whether a monster's box (-24..40 about its origin) touches a corner's
-8..8 box, the original touch test.

## pass_corner

Advance past a reached corner: fire its pathtarget (Q2), pause for its wait
(Q2) and aim for the next one. Returns the next corner, if any.

## PatrolTick.walk

Q2 AI_COMBAT_POINT: an alerted monster runs its combat point chain first.
