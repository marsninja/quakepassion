# finale

Q1's last encounter: the spiked teleport train, the telefrag into
Shub-Niggurath, the finale timeline, and intermission cameras and texts.

## LeftStanding

The player model oldone.qc finale_4 puts down by the pit once
Shub-Niggurath is gone; it stands hidden until then.

## SHUB_SPLASH_AT

oldone.qc: finale_1's timer runs finale_2 (the teleport splash inside her)
after a second, and finale_3 (the thrashing) two seconds after that.

## SHUB_THRASH_LIGHT

The brightness old_thrash1-19 give light style 0, a frame each; old_thrash20
runs finale_4, which sets it back to normal.

## shub_thrash

Which old_thrash function plays on the `frame`th tenth of a second of the
thrashing: old_thrash1-15 three times over (old_thrash15 counts the passes),
then old_thrash16-20.

## intermission_camera

An authored intermission camera; `pick` chooses among several (Q1
FindIntermission picks one at random). Q1 info_intermission uses `mangle`,
Q2 info_player_intermission `angles`; pitch is positive downward.

p_hud.c BeginIntermission: "the map creator forgot to put in an
intermission point", so the first player start serves.

A point entity's "angle" is its yaw (G_SetMovedir's ED_ParseField).

## load_finale

Point path corners exist for every named corner already; the train only needs
the first one and the shared next links.

func_train_find: a named train waits for its first use (train_use).

## inside_boss

Shub-Niggurath's authored bounds are 320 by 256 wide and 280 tall around
an origin 24 units above her base.

## TeleportTrainTick.advance

Coincident corners must not hang a tick on a zero-length cycle.

## shub_light

Set light style 0, the map's ordinary light, to one brightness letter.

## settle_finale

What a finished or unfinished finale leaves in the world, put right as the
finale ends and after a save is restored: once she is gone (finale_4) the
player model stands by the pit and the light is back to normal.

## FinaleTick

Phases: 0 idle, 1 telefragged (finale_1 and finale_2), 2 thrashing
(finale_3), 3 gone (finale_4). The boss only dies by telefrag; ordinary
damage is refused by the shared combat rules. Her think keeps its own 10 Hz
beat through finale_1-3; it is taken here to fall on finale_3's, so the
pulsing style finale_3 sets gives way to old_thrash1's at once.

## FinaleTick.idle

old_idle1-46, which she keeps playing until finale_3.

## FinaleTick.burst

finale_4: fifty gibs thrown from a 5 by 5 grid at two heights, a third
each of gib1, gib2 and gib3 as ThrowGib(-999) throws them, the closing
text, and the boss gone. She was never flagged FL_MONSTER, so Killed
does not count her among the kills.

## FinaleTick.boss

finale_2: a teleport splash inside her, 100 units along -y.

finale_3: she starts thrashing wildly.

## telefrag

Telefrag resolution shared by the traversal contact and tests.

combat.qc Killed: monster_death_use fires her targets.
