# vec3

3D vector math. Pure objects, pure speed — no OSP here on purpose.

Method and function bodies live in impl/vec3.impl.jac; this file is the
declaration surface.

Implementations for the vec3 module: Vec3 methods and the yaw/pitch
basis-vector helpers. Declarations (and the `import math`) live in vec3.jac.

## forward_from

Forward vector from yaw/pitch in radians. Z-up, Quake-style: yaw 0 looks down +X.

## right_from

Right vector for a given yaw (z-up).
