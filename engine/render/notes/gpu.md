# gpu

GPU-resident geometry through rlgl's vertex array API.

Static geometry is uploaded once into vertex buffers and drawn with one call
per batch; per frame only small data (index ranges, uniforms, instance
records) crosses to the GPU. rlgl draws indexed geometry with 16-bit
indices, so a mesh holds at most 65535 vertices: large geometry is split
into chunks of that size.

Every raylib call stays behind the render layer; this module is the shared
foundation the world, model and effect renderers build on.

Added to the staged raylib build (scripts/stage_raylib.sh): glDepthFunc,
and glReadPixels of one depth value at a point of the viewport.

## GL_FLOAT

rlgl data types (RL_FLOAT, RL_UNSIGNED_BYTE) for vertex attributes.

## GL_LEQUAL

Depth comparisons: rlgl's own, and Quake III's depthFunc equal.

## UNIFORM_FLOAT

rlgl uniform types (rlShaderUniformDataType).

## PIXEL_RGBA32F

rlPixelFormat: 32-bit float RGBA texels, for data read with texelFetch.

## MESH_VERTEX_LIMIT

The most vertices one 16-bit indexed mesh can address.

## VertexAttribute

One vertex attribute: `location` in the shader, `components` values of
`kind` (GL_FLOAT or GL_UNSIGNED_BYTE) at `offset` bytes into the vertex.

## GpuMesh

A vertex array: one interleaved vertex buffer described by `attributes`
with `stride` bytes per vertex, and an optional 16-bit index buffer.
`instances` is a second, per-instance vertex buffer for instanced draws.

## GpuMesh.upload

Upload `vertices` (interleaved, `stride` bytes each) and describe them
with `attributes`. `index_capacity` reserves a dynamic index buffer of
that many 16-bit indices (0 for none); `indices` fills a static one.

## GpuMesh.upload_instances

Add a per-instance vertex buffer of `capacity` records, `stride` bytes
each, described by `attributes` (their divisor is set to 1).

## GpuMesh.set_indices

Replace the first indices of the dynamic index buffer.

## GpuMesh.set_vertices

Replace vertex data from `offset` bytes.

## GpuMesh.set_instances

Replace the first instance records, or from byte `offset` on.

## GpuMesh.draw_indices

Draw `count` indices from index `first` (the mesh must be bound).

## GpuMesh.draw_vertices

Draw `count` vertices from vertex `first` as triangles (bound).

## GpuMesh.draw_instances

Draw `count` vertices `instances` times (bound).

## GpuProgram

A linked shader program and its uniform locations, looked up by name
once and cached. GL keeps each program's uniform values between draws, so
an upload identical to the last one sent to that location is skipped: most
draws repeat most of their uniforms.

## GpuProgram.load

Compile and link `vertex` and `fragment` GLSL.

## GpuProgram.begin

Make the program current; raylib's batch is flushed first so its
queued draws keep their order.

## GpuProgram.send

Upload `count` values of `kind` packed in `packed` to uniform `name`,
unless the program already holds exactly them.

## GpuProgram.set_vec4s

Set a vec4 array (or one vec4) from packed little-endian floats.

## GpuProgram.set_floats

Set a float array from packed little-endian floats.

## GpuProgram.set_texture

Bind `texture` to `slot` and point sampler `name` at that slot.

## depth_equal

tr_backend.c GL_State's depth function: pass only fragments at exactly the
depth already in the buffer (a stage's depthFunc equal), or rlgl's own
less-or-equal. raylib's batch is flushed first so its queued draws keep the
comparison they were queued under.

## read_depth

The depth buffer's value (0 near, 1 far) at a point of the current
viewport in normalized device coordinates, as tr_flares.c RB_TestFlare reads
it with qglReadPixels. raylib's batch is flushed first so what it holds is
in the buffer. Reading back waits for the GPU to finish what it was sent.

## view_matrix

rlgl's current modelview and projection matrices.

## view_projection

The current view-projection matrix (rlgl's modelview times projection),
for shaders that draw GPU meshes inside BeginMode3D.

## upload_float_texture

Upload `texels` (RGBA 32-bit floats, `width` x `height`) for texelFetch:
nearest sampling, no mipmaps.

## pack_floats

Pack floats as little-endian 32-bit values.

## pack_indices

Pack ints as little-endian unsigned 16-bit indices.

## shader_text

A shader's source as the graphics API in use reads it. The engine's shaders are
written in GLSL 3.30, desktop OpenGL's; under OpenGL ES 3.0, which is what a
page's WebGL 2 is, the same source is GLSL ES 3.00 once its header says so and
gives the precisions ES asks every shader to state.
