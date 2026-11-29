# studio_gltf_tests

## crate

A box 64 by 32 by 16 with a corner on the origin, its skin laid from above.

## test a model written as a glb is read back as it was, part for part

The part with no skin comes back with none; the empty one was not written.

## test a gltf that keeps its numbers inside itself is read, and y is up in it

One triangle standing in glTF's x-y plane (y up), its corners counted with two bytes each.

What is not glTF, or has no triangles this reads, is nothing.
