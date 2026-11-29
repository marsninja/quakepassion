# model_gpu_smoke

GPU model animation against the immediate path: original Q1, Q2 and Q3
models drawn mid-blend, lit, faded, and the Q3 torso again with its quad
damage shell (scrolled, pushed out along the normals) and inside a fog
volume, and a spray of impact particles, first through the GPU
keyframe shader (model_gpu_smoke_gpu.png) and then through the legacy CPU
pose (model_gpu_smoke_cpu.png), from the same view. The two pictures should
match.

    jac build scripts/model_gpu_smoke.jac --native -o .jac/model-gpu-smoke
    DYLD_LIBRARY_PATH=vendor .jac/model-gpu-smoke

## with entry

A fog volume whose surface crosses the Q3 torso on the right.

A spray of blood, dust and fire particles (instanced cubes).

The quad shell over a lit Q3 torso.
