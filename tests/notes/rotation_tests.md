# rotation_tests

## test blocked movers crush what stops them and crushers keep pushing

The player below stands on a floor the door cannot push it through.

A targeted door closes on its own schedule even with someone underneath.

## test pendulums swing on their gravity period and mover clocks survive saves

SP_func_pendulum's length is fabs(r.mins[2]): the stored -128 spread
to -129 as CM_LoadSubmodels loads it, so 2 pi sqrt(3 * 129 / 800).
