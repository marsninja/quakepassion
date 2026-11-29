# profile_campaign_maps

Campaign map frame and per-system timing on original assets.

Loads each map in `QP_PROFILE_MAPS` (default: the heavy Q1/Q2 maps plus
reference maps) through the real App, with god mode and the player idle at
the start. For each map it measures the real game loop (`App.step`, render
included, frame dt from the renderer so a slow frame owes more ticks, as in
play), the time to draw the view alone, and the per-tick cost of the main
simulation walkers spawned on their own at the 120 Hz physics step. It does this twice: with the level as
loaded ("idle") and after waking every monster within 1500 units, which
then hunts and fights the player ("awake").

    jac build scripts/profile_campaign_maps.jac --native -o .jac/profile-campaign
    QP_PROFILE_MAPS="q1:e4m7,q2:train" DYLD_LIBRARY_PATH=vendor .jac/profile-campaign

Nothing is saved. Run it with no other heavy work on the machine when
comparing numbers, and compare runs made back to back.

## profile_frames

Median and p90 of `frames` App.step frames, in milliseconds.

## profile_render

Median milliseconds of drawing the current view, with no simulation.

## profile_systems

Per-tick milliseconds of each simulation walker, spawned alone.

## with entry

A firefight: every monster in reach hunts the player.
