# model_gpu_tests

## two_surfaces

Two surfaces: a lit triangle over two frames and an unlit one over two.

## test keyframes lay surfaces' frames out one after another

Surface 0 frame 1 vertex 0, surface 1 frame 1 vertex 0.

Formats without normals are marked for the flat Q1/Q2 shade.

## test corners keep the reversed winding and point at frame 0

Surface 1's second triangle: file corners 1, 3, 2 drawn as 1, 2, 3.

## quad_at

The `quad` bytes of corner `index`: corner number, partner, code + 1, flag.

## sprite_surface

Two quads over two frames, drawn by a shader with `deforms`.

## test autosprite surfaces are stamped quad by quad and carry their corner numbers

RB_AddQuadStamp's triangles 0 1 3 and 3 1 2, drawn reversed.

Each corner knows which of its quad's four it is; the stride is 8.

## test autosprite2 surfaces keep their triangles and carry each vertex's short edge

File triangle 3 0 2 is drawn 3 2 0.

Vertex 3's short edge ends at vertex 0, vertex 2's at vertex 1.
