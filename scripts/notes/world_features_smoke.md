# world_features_smoke

Original maps: the world renderer's animated and special surfaces, each
looked at up close at a fixed moment: Q1 liquids, sky, animated textures and
flickering light styles, Q2 flowing and translucent surfaces and the sky box
(still on base1, turning on space and boss2), and Q3 shader stages (scrolling
and pulsing stages, deforms, autosprites, environment maps, and grates lit
through depthFunc equal). Saves
world_<map>_<feature>.png in the working directory, for comparing renderers
by eye or pixel by pixel. QP_FEATURE_GAMES (for example
"q3") limits the games.

    jac build scripts/world_features_smoke.jac --native -o .jac/world-features
    DYLD_LIBRARY_PATH=vendor .jac/world-features

## shows

Whether face `index` shows `feature`.

The six-image box shows through the map's sky surfaces (Q2
SURF_SKY, whatever the texture is called).

## vantage

An open point in front of `middle` along `facing` with a clear line to it.

A floor or ceiling is viewed at an angle: a camera pointing
straight up or down has no usable up vector.

## with entry

The first face showing the feature that can be seen from open space.
