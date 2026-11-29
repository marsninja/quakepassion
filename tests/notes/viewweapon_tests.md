# viewweapon_tests

The frames shown at each tenth of a second from `start`, with the trigger
held for `held` steps and a shot on each of `shots`.

## test Q1 weapons play their own player.qc frames

player_axe/axec swing 1-4, player_axeb/axed 5-8.

The nailguns cycle 1-8 while they fire, and are back at 0 once let go.

Q1 shows frames as they are.

## test Q2 continuous weapons loop while the trigger holds

Machinegun_Fire alternates 5 and 4, then steps on to idle frame 6.

Chaingun_Fire spins up 6-21, cycles 15-21, winds down through 31.

Let go during the spin-up, it runs to 14 then jumps to idle 32.

The hyperblaster turns its barrels 6-11, then winds down to 21.

## test Q2 fire frames start past the frame fired on and blend frame to frame

Weapon_Blaster: FRAME_FIRE_FIRST 5 fires; 6-8 show, then idle from 9.

## test Q2 idles through its frames with random fidget pauses

It never skips a frame, holds on its pause frames 19 and 32 (fifteen
times in sixteen each step), and wraps from 52 back to 9.

## test switching lowers the old weapon and raises the new one per game

Q2 blaster: deactivate frames 53-55, activate 0-4, ten a second.

The hand grenade changes at once.

Q3: the hand's TORSO_DROP frames 6-10 and TORSO_RAISE 11-14 at 20 fps.

Q1 has none.
