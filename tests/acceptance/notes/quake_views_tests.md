# quake_views_tests

Graphical checks of the built game against the installed games' maps, a test
a game:

    neojac build qp -o qp
    QP_ACCEPTANCE=1 neojac test tests/acceptance/quake_views_tests.jac -k q1

`QP_VIEW_MAPS="e1m1 e1m2"` names the maps, in place of a game's own few;
`QP_BINARY` the game (support.jac). Captures and each run's log are kept in
`.jac/screenshots/<game>/<map>/`, where the game is run, so nothing is
written beside the sources.

## VIEW_MAPS

The maps looked at for each game where none are named.

## check_views

Run the game with `QP_SMOKE=1` on each map: five captures (visibility on and
off where the player starts, a turn, visibility on and off after moving). A
pair may differ by 16 pixels of the 1280 x 720 window, at the capture's display
scale; the turn and the move must change the view.
