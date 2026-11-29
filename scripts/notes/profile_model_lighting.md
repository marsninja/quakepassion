# profile_model_lighting

Native Q1/Q2 model lighting cost: render frames of one map's fixed view
with models lit from the lightmaps and unlit (no light point source), in
alternating blocks, and print each stage's mean render time. No settings or
save writes.

QP_GAME / QP_MAP pick the map (default q1 e1m1); QP_PROFILE_BLOCKS the number
of lit/unlit block pairs (default 4) of QP_PROFILE_FRAMES frames each
(default 240); QP_PROFILE_HOLD=lit|unlit renders that mode for
QP_PROFILE_SECONDS (default 20) first, for a sampling profiler to attach.

## StageTotals

Summed stage times over a block of frames.
