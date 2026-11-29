# shoot_button_tests

## test a Q3 shoot button is pressed by any damage while it rests

g_combat.c G_Damage: a mover has no health; it is used when it takes
damage at its first position, whatever `health` the map gave it.

Shot again while pressed, it does nothing.
