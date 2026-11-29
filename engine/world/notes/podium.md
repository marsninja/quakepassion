# podium

Q3 single-player podium (g_arenas.c). When an arena match ends, the view
moves to the intermission point (FindIntermissionPoint), the podium model rises
80 units ahead of it and 70 below, and copies of the top three finishers stand
on its pads facing the camera (SpawnModelsOnVictoryPads). Two seconds later the
winner plays its gesture and taunt (CelebrateStart), and stands again when the
gesture timer runs out (CelebrateStop).

## PODIUM_OFFSETS

g_arenas.c pad offsets along the podium's forward, right and up.

## Figure

A finisher's stand-in on the podium: its body (holding a weapon) and taunt.

## Poses

Every competitor's stand-in, by its name in the match.

## Portrays

A bot's stand-in copies the weapon the bot holds when the match ends.

## Wields

The human's stand-in can hold any weapon.

## podium_figure

A figure for one finisher, drawn with the given body.

## arena_intermission

FindIntermissionPoint: the info_player_intermission, aimed at its target
when it has one; otherwise the spawn spot furthest from the world origin.
Returns [origin, Vec3(pitch, yaw)] in Quake degrees.

## raise_podium

SpawnPodium and SpawnModelOnVictoryPad: place the podium before the view
and the top three finishers' figures on its pads, all turned toward the view.
`held` is the human's weapon.

SpawnModelOnVictoryPad: standing, facing the view.

## dress_figure

Give a figure the weapon its competitor holds (a machine gun when it has
none, as SpawnModelOnVictoryPad does).

## PodiumTick

CelebrateStart two seconds after the podium rises: the winner plays
TORSO_GESTURE and its taunt; CelebrateStop returns it to TORSO_STAND when the
gesture timer runs out. Every figure keeps breathing on LEGS_IDLE.
