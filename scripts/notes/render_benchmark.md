# render_benchmark

Render benchmark: frame time and per-stage render cost on original maps.

Each map in QP_BENCH_MAPS is loaded as the menu loads it. The player stands
at the start in god mode while the view turns a full circle over QP_BENCH_FRAMES
frames (default 600), so every direction is drawn. For each map it prints the
median and 95th percentile frame time, the frame rate at the median, and the
median cost of each render stage (App.render_times), and how many model
draws a frame gathers and how many of them share their model with another
(what instancing could merge). Run it on a quiet machine and compare runs
made back to back. With QP_BENCH_SHOTS=1 it also
saves four views per map, a quarter turn apart, as bench_<map>_<n>.png in the
working directory, for comparing renderers by eye; QP_BENCH_DT fixes each
frame's time step (e.g. 0.01), so renderers of different speeds show the same
moment of every animation in each view. With QP_BENCH_COMBAT=1 the view fills
with combat effects while it turns (combat_effects): explosions, rail and
lightning trails, impact sprays, wall marks and missiles, so the effects stage
carries a fight's load.

    jac build scripts/render_benchmark.jac --native -o .jac/render-benchmark
    DYLD_LIBRARY_PATH=vendor .jac/render-benchmark

## median_of

The median of `values`.

## combat_effects

Frame `i` of a steady fight in view: where the view meets a wall, sprays
every frame, a mark every other (Q3), an explosion every sixth, a rail or
lightning trail every third to tenth and a missile every eighth, all capped
by the world's own effect budgets.

## with entry

Q3: no warmup, so the scoreboard does not cover the view.

Outside the timed step, eight times a turn: the frame's model
draws before the view culls them, and those whose model and
shader another draw has too.
