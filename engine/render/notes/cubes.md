# cubes

Instanced solid cubes: impact particles and plain projectile markers.

raylib's DrawCube sends 36 vertices through immediate mode for every cube;
here one static unit cube is drawn once per batch with a per-instance record
(centre, edge length, colour), so a spray of hundreds of particles costs one
buffer update and one draw. Colours and blending match DrawCube (raylib's
alpha blending, depth tested and written). QP_RENDER_LEGACY=1 keeps the
DrawCube calls for comparison.

## CUBE_BATCH_CAPACITY

Instance records per draw: centre and edge (4 floats) and RGBA bytes.

## unit_cube_corners

The unit cube's 36 corners (edge 1, centred), each face wound
counter-clockwise seen from outside, as DrawCube winds them.

Each face: its outward axis and sign, then two in-plane axes whose
cross product points outward.

## CubeBatch.immediate

True when cubes go through DrawCube (QP_RENDER_LEGACY=1).

## CubeBatch.add

Queue a cube of edge `size` centred on (x, y, z).

## CubeBatch.draw

Draw the queued cubes (inside the 3D view) and empty the queue.
