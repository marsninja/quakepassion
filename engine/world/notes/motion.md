# motion

The tick boundary of render interpolation (engine/math/interpolation.jac):
before each physics tick, every body that moves remembers where it stands,
so frames drawn during the tick can place it between there and where the
tick leaves it.

## CaptureMotion

Walks the world's bodies as a physics tick begins: every entity in an
occupied area (actors, items, gibs, corpses; the ones GatherModels draws)
and every projectile in flight, capturing its pose for tick `tick`.
