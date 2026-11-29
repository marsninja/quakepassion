# camproutes

The ways bots take between the spots they camp at and roam through,
walked over the level's navigation (baked in the studio, or a shipped
arena's own) and drawn in the views. A tool of the studio in a module of
its own (see editor/tools/host.jac).

## CampRoutes.legs

What is drawn of the ways, how many were found and not, and what
the scene was when they were walked.

## CampRoutes.commands

`ed_camps` is the studio's own; this answers its `routes`.

## CampRoutes.pairs

From the one thing picked to every spot; or each spot to the next, in
the order they were made.

## CampRoutes.walk

Walk the ways again. Answers a line for each, for the console.

What is drawn: the run to each leg, and the leg, and the run from the last.

## CampRoutes.draw_through

The navigation went (the level was built again): nothing to draw until it is baked.
