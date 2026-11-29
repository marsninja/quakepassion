# brushes

Q1/Q2 walls and Q2 destructible brushes using shared geometry and damage.

## load_brushes

Q2 func_explosive and func_wall, and Q1 func_wall. A plain wall (Q2 without
TRIGGER_SPAWN, TOGGLE or START_ON; every Q1 wall) keeps a graph identity so a
killtarget can remove it; Q1 func_wall_use swaps to the alternate textures.

A Passion level's walls are each of the game it casts them from.

Named or killtargeted plain walls only; the rest stay world geometry.

## destroy_brush

World traces exclude the removed brush before blast visibility is tested.

## BrushTick.use

killtarget removes the brush without any explosion.

## BlastBrush

Projectile splash reaches brushes only when there is a clear path to them.
