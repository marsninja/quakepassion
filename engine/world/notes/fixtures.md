# fixtures

Decorative map models (torches, flames, lamps, bodies, banners) as graph
entities that animate on the world clock without any game logic.

## Hums

The looping sound of a fixture that is set down during play (the Makron's
torso and its makron/spine.wav), silent until then.

## Fixture

A decorative model. `effect` is an entity effect it shows (Q2
EF_TELEPORTER: "teleporter").

## FIXTURE_USES

Q2 fixtures with a use: misc_blackhole_use frees the black hole and
misc_satellite_dish_use plays the dish's 38 frames once. Their signals exist
before chains are resolved; populate_fixtures attaches them to the models.
