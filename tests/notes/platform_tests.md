# platform_tests

## test all three games share platform carrying up and down without drift

Q2 plats ramp up and down (Think_AccelMove) and take 1.2 s here.

## test named Q1 and Q2 platforms unlock downward while Q3 starts at the bottom

Q2's ramp sits still for a frame, then covers 5 and 3.2 units.

## test a plat's travel counts every brush of its model and the loading spread

Q2 SP_func_plat: pos2 is (maxs - mins) - lip below, from SetModel's
bounds: the stored model bounds spread a unit each way. base3's lift
cage has a faceless shaft 320 units deep under a 144-unit car, so with
lip 132 it travels 190, not the 12 its faces would give.

Q2's qbsp stores a 96-unit brush's bounds as they are; spread, they
are 98 high, less the default lip of 8.
