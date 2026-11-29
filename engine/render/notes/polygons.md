# polygons

Textured polygons added to the scene one at a time (Q3 RE_AddPolyToScene):
each a convex polygon of world points with texture coordinates and one
colour, fanned into triangles. A frame's polygons are packed into one
dynamic vertex buffer and drawn in runs of the same texture and blend, depth
tested without writing depth, both sides.

## POLYGON_STRIDE

One polygon vertex: position (3 floats), texture st (2), RGBA bytes.

## POLYGON_BLEND_ALPHA

How a run blends: by alpha, added, or darkening what is behind
(GL_ZERO GL_ONE_MINUS_SRC_COLOR), as the effect quads do.

## PolygonRun

Consecutive triangles sharing a texture and blend: one draw.

## ScenePolygons.add

Queue a convex polygon: `points` with texture coordinates `st` (two per
point), coloured `red` `green` `blue` `alpha`; `texture` 0 is white.

## ScenePolygons.flush

Draw the queued polygons and empty the queue.

A blend change flushes rlgl's batch, which unbinds our program.
