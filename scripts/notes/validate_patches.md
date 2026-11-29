# validate_patches

Every Q3 map's patches through R_SubdividePatchToGrid, R_StitchAllPatches
and R_FixSharedVertexLodError: each map must parse, every patch face must
index its own vertices and carry a normal for each and an error for each
column and row, and the triangle count is set beside what eight fixed steps
a quadratic piece gave and beside the fewest a distant view draws
(RB_SurfaceGrid with nothing allowed). QP_SUBDIVISIONS sets r_subdivisions
(default 4).

    jac build scripts/validate_patches.jac --native -o .jac/validate-patches
    DYLD_LIBRARY_PATH=vendor .jac/validate-patches

## with entry

MakeMeshNormals leaves a vertex with no two usable edges without one.
