# effects_gallery

Effects gallery: one still frame per game with every effect kind posed in
view at fixed ages, for comparing effect renderers by eye. Time does not
advance: the frame is drawn from the posed effects alone. Saves
effects_<game>.png in the working directory, and for Q3 its wall marks
(effects_q3_marks.png) and the rail with its spiral (effects_q3_spiral.png).

    jac build scripts/effects_gallery.jac --native -o .jac/effects-gallery
    DYLD_LIBRARY_PATH=vendor .jac/effects-gallery

## pose_effects

Pose effects `distance` units ahead of the player, spread across the view.

The longest sightline from the start among the four quarter turns.

Explosions: left of centre, half way through their animations.

Q3: each weapon's CG_MissileHitWall burst, facing the viewer.

Let the bursts fly a moment before the blood and dust sprays.

Trails from beside the view to the far wall.

Missiles in flight, crossing the view.

Q3 wall marks on the far wall.

## pose_marks

Q3 wall marks close up: face the nearest wall and mark it.

The bullet, plasma and rail hits' models under their shaders, a tenth
of a second in, where they struck the wall.

## with entry

Draw the posed frame twice (the first may still upload) and keep it.

The rail again with its spiral (cg_oldRail 0).
