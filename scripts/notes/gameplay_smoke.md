# gameplay_smoke

Exercise combat and terminal states through the real desktop input loop.

## still_lying

Whether `fallen` is still the death of the app's player (no restart yet).

## with entry

Skip the arena's prepare-to-fight countdown.

Freeze opponents while checking input and pause deterministically.

Starting loadouts differ; track the selected weapon's own ammunition.

The world runs on around the body in every game, and the body
touches nothing in it. (Frames here can be shorter than a tick.)

Q1 Host_Savegame_f and Q2 SV_Savegame_f refuse a dead player.

Firing 1.7 s after the death respawns the player in the arena.

Jump respawns as well as fire (g_client.c respawn on any button).

A win advances along the ladder: q3dm1 leads to q3dm2.

The buttons count only once the body has lain a while (Q1's
death frames, Q2's respawn_time); a press before then
restarts nothing in Q1 and is latched in Q2.

PlayerDeathThink: released, then pressed.

Enter restarts as well, whatever the body is doing.
