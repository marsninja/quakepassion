# map_sweep

Acceptance sweep: every map of every installed content pack loads through
the game, runs two seconds of simulation with its monsters, movers and
effects, and renders. Failures are reported per map rather than stopping the
sweep. QP_SWEEP_GAMES limits it to some games (q1,q2,q3) and QP_SWEEP_PACKS to
some packs (by id: q1,hipnotic,xatrix,...).
