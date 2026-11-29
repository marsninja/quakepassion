# portal_smoke

Original maps: Q3 mirrors and portals render the view through them, with
r_flares on: the view through each draws its own light flares
(RB_RenderFlares runs after every view), and the counts of those it added,
tested and drew are printed.

## with entry

A floor or ceiling mirror is viewed at an angle: a camera
pointing straight up or down has no usable up vector.
