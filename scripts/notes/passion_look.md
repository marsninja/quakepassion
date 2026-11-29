# passion_look

Look at a level from given places, by eye:

    jac build scripts/passion_look.jac --native -o .jac/qp-look
    QP_LOOK_MAP=pfh-3 QP_LOOK_AT="x y z yaw pitch; ..." DYLD_LIBRARY_PATH=vendor .jac/qp-look

The real game loads the level (QP_LOOK_GAME, default passion; QP_LOOK_MAP) and
a view is saved from each place of QP_LOOK_AT (feet height, degrees), as
<prefix>_<n>.png in the working directory (QP_LOOK_PREFIX, default look).
QP_LOOK_REPORT=1 prints how the level's lightmaps spread, for Q1, Q2 and Passion
levels alike, and how far each pickup's model hangs over the floor.

## report_light

The light a level's faces hold: how it spreads over the level, how much it
changes across a face and between neighbouring samples, and its lamps.

## report_items

How far over the floor each pickup's model hangs: its lowest point in its
first frame, less the floor straight under it, by the model's game.
