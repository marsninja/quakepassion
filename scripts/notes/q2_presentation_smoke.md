# q2_presentation_smoke

Quake II's 2D presentation through the real game loop, with screenshots in
.jac/screenshots/q2hud/: the help computer (help.pcx layout), the blinking
help icon, Tab's inventory screen, the power armor status bar with its damage
flash, the ch1 crosshair and the end of a unit.

## with entry

level.framenum & 8: the icon shows for frames 8-15 of every 16.

F1 opens the computer and reads the news.

Tab swaps the help for the inventory.

Power armor: the cells and i_powershield take turns with the worn
armor, and a hit flashes the field behind the number.

The end of a unit: the intermission view under the status bar, and the
help computer over it when asked for.
