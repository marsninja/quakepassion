# chthon_tests

## test Chthon requires activation and rejects weapon damage while throwing original missiles

T_MissileTouch: 100 + random() * 20.

## test Chthon plays boss.qc's sounds and skill sets its health

boss_rise1: out1 as it breaks the surface, boss_rise2: sight1.

boss_missile9 and 20 throw.

## test Chthon turns at its yaw speed and leads the player above Normal

The rise does not turn it; each boss_face turns 20 degrees.

On Hard the ball flies at where the player's ground speed will take it.

## test unaligned electrodes do no damage and three aligned strikes finish the boss once

Uses in the same tick as the bolt starts are one use.

lightning_fire: a bolt every tenth of a second, 100 units short.
