# flares_smoke

Original arenas: Q3 light flares. On each map the camera stands in front of
the first few flare surfaces with open space before them and captures the
view with r_flares off and on (flares_<map>_<n>_off.png, _on.png). With
r_flares on the flare in view must fade in fully and the two captures must
differ; with it off no flare may be lit. Then a cube is drawn between the
eye and the light, which no trace through the world would notice: the depth
buffer must hide the flare (_blocked.png). The cost of the depth readback
is printed: per read, and per frame with flares on and off.

    jac build scripts/flares_smoke.jac --native -o .jac/flares-smoke
    DYLD_LIBRARY_PATH=vendor .jac/flares-smoke

## flare_frames

The world and its flares from `eye`, `count` frames a twentieth of a second
apart (a flare takes a seventh of a second to fade in), ending at `now`.
With `block`, a cube of that size is drawn 60 units along the view first,
as a model would be: into the depth buffer, not the collision world.

## with entry

Stand off along the light's normal, a little to one side.

Something drawn in front of the light that the collision world
knows nothing of: RB_TestFlare's depth read hides the flare.

What the readback costs: one read, and a frame with and without flares.
