# patch_lod_smoke

Original arenas: Q3 patches thinned with distance (RB_SurfaceGrid). From
each map's first spawn point, looking the way it faces, the view is drawn
with r_lodCurveError at its default, with every row and column
(a huge allowance) and with the fewest (a negative one), and saved as
patch_lod_<map>_default.png, _full.png and _coarse.png. The patches in view
and their triangles are printed for each; the default must draw no more
than the full set and no fewer than the coarsest, and thinning must change
the picture.

    jac build scripts/patch_lod_smoke.jac --native -o .jac/patch-lod-smoke
    DYLD_LIBRARY_PATH=vendor .jac/patch-lod-smoke

## curve_triangles

The triangles the view's patches were last gathered with.
