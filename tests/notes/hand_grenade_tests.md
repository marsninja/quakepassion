# hand_grenade_tests

## test empty weapons fall back to an owned usable weapon

The fallback waits out the swap (Q2 frames, Q3 drop and raise).

The gauntlet only fires on contact.

## test the pin is pulled at gunframe 5 and the grenade ticks while cooking

Half a second in: one pin sound, still pulling.

## test dying with the pin out lets the grenade burst in the hand

ChangeWeapon: weapon_grenade_fire with no time left, once.

A grenade still being primed (no grenade_time yet) stays put.
