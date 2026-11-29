# gpu_smoke

GPU foundation smoke: an indexed triangle, a triangle whose positions come
from a float texture through texelFetch, and a row of instanced quads, drawn
with engine/render/gpu.jac inside the normal 3D view; saves gpu_smoke.png in
the working directory (raylib writes screenshots there).

    jac build scripts/gpu_smoke.jac --native -o .jac/gpu-smoke
    DYLD_LIBRARY_PATH=vendor .jac/gpu-smoke
