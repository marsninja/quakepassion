# anorms

The 162 vertex normals Q1 MDL and Q2 MD2 frames index by each vertex's
lightnormalindex byte (anorms.h, shared by both engines).

## quake_vertex_normal

The unit normal a lightnormalindex names; indices past the table (corrupt
files) have none and read as the zero vector.
