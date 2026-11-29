# wavefront

Meshes written out and read in as Wavefront OBJ text, the form every
modelling program trades in: a `v` line a point, a `vt` line a place on the
skin, an `f` line a face. Quake's z is up and OBJ's y is, so points are
turned on the way out and back on the way in.

## plain

A number as a file has it: no more places than it needs.

## mesh_obj

OBJ counts up the skin; a skin's own rows run down it.

## obj_mesh

Read OBJ text. A face of more than three corners is cut into a fan of
triangles; a point used with more than one place on the skin is doubled, so
that each point has one.

A file that gives every point one place on the skin, or none, keeps
its points as they are numbered.

A number below zero counts back from the last point read.
