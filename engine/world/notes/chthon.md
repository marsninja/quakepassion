# chthon

Q1's authored electrode encounter (boss.qc), driven by target and mover
graphs. Chthon plays its QuakeC frame functions at 10 Hz: it rises, throws
lava balls while turning to face the player at its yaw speed, reels from
each lightning strike and dies after the last.

## LightningEvent

event_lightning: `remaining` is lightning_end less the time now; the
event's own speaker plays misc/power.wav as each bolt starts.

## BOSS_DORMANT

boss_phase values: the frame function families of boss.qc.

## boss_frames

How many 0.1 s frames each family runs before it moves on.

shocka1-10, shockb1-10, shockc1-10, death1-9 and death10.

## boss_next

The family a finished one hands on to (each frame's `next` think).

## electrode_point

lightning_fire's terminal: the electrode's middle (its model bounds, which
do not move with it) at 16 below its current bottom.

## boss_pose

boss_shockb7-10 play shockb1-4 again.

## ChthonTick.lightning

lightning_use and lightning_fire.

Done here: the terminals go back up (door_go_down).

lightning_use: ignored only while a bolt has just begun
(lightning_end >= time + 1), and only with both electrodes at rest
at the same end.

## ChthonTick.bolt

lightning_fire: a TE_LIGHTNING3 bolt between the terminals every 0.1 s,
its far end drawn 100 units short for the length of the bolt model.

## ChthonTick.boss

boss_awake.

## ChthonTick.enter

Start a frame family at its first frame, running that frame's think.

## ChthonTick.frame

One QuakeC frame function of boss.qc.

boss_idle1: back to throwing at a living enemy.

boss_death10: counted, its targets used, removed.

## ChthonTick.face

boss_face (ai_face): turn toward the enemy by its yaw speed a frame.

## ChthonTick.missile

boss_missile: a lava ball from `offset` (forward, right, up) along
makevectors(vectoangles(enemy - self)), whose inverted pitch mirrors the
forward lift, aimed at the enemy or, above Normal skill, where its
ground speed will carry it by the time the ball arrives.

T_MissileTouch: 100 + random() * 20 on a direct hit, 120 splash.

boss_missile: with its enemy dead it idles.
