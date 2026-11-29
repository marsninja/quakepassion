# feedback

Archive-backed gameplay sound palette with explicit native audio ownership.

## Q2_DEFAULT_VOLUME

The original engines' default master volumes (s_volume): raw cinematic
samples (S_RawSamples) and Quake III's music bypass it, so each is scaled by
the player's volume against that default to keep the original balance.

## sound_falloff

How loud a positioned sound is heard `distance` units away, as each game
mixes it. Quake: SND_Spatialize, falling off by attenuation/1000 a unit
(static sounds are sent as attenuation*64 and read back the same).
Quake II: S_SpatializeOrigin, full volume within 80 units, then 0.0005 a
unit per attenuation (0.001 for ATTN_STATIC, 3) and 0.003 for looping
entity sounds. Quake III: full within 80, then 0.0008 a unit for all.
Attenuation 0 is heard everywhere at full volume.

## FlightAudio

A missile's flight sound, looping for as long as the missile flies.

## named_game

The game a sound path names before a colon (q2:sound/...), or "".

## unnamed

A sound path without the game it names.

## q2_client_sound

p_view.c G_SetClientSound: the Quake II player's own looping sound
(ent->s.sound) — frying in slime or lava, the railgun's and BFG's hum, or
the held weapon's (client->weapon_sound: the hyperblaster firing, the
chaingun spinning, a hand grenade cooking).

A Quake II gun's own hum, held in any level.

## q2_weapon_hum

Weapon_Grenade: from the pin's release (gunframe 11) to the throw.

## Feedback.volume

S_Init's volume (Q3 s_volume).

## Feedback.catalog

A Passion level's archives, one for each game; the library is
Quake's among them. Paths that name a game (q2:sound/...) are read
from that game's.

## Feedback.missiles

Missile effects' flight sounds, the missiles heard, and the
player's own looping sound and its path.

## Feedback.silenced

Missiles outside the listener's frame (hearing.jac): their loops
are silent.

## Feedback.cd

CDAudio_Play's track, played from a file standing in for the disc.

## Feedback.music_volume

s_musicvolume, and the streamed music and cinematic sound channels.

## Feedback.open

Opened now: opening an archive takes long enough to show as a
hitch when its first sound plays.

## Feedback.read

A sound file's bytes: from the game a path names (q2:sound/...), else
from the level's own archive.

## Feedback.archive_of

A path that names no game (a wall hit, a blast): Quake's, else
the first game that has it.

## Feedback.play_path

Archive sounds requested by path are decoded once and cached per game.

## Feedback.ambient

Q1 S_UpdateAmbientSounds: water and sky loops follow the listener's BSP
leaf levels, ramping at 100 volume units a second, silent below 8.

## Feedback.update

Distant looping emitters (hundreds of Q1 torches) hold no stream,
nor do ones outside the listener's frame (hearing.jac).

CG_Speaker's automatic plays sound over a Q3 speaker's loop.

## Feedback.loop_voice

A looping clip as a stream of its own, from the clip cache.

## Feedback.run_loop

Keep a looping voice going at `gain` and `pan`, or held while paused.

## Feedback.client_loop

The listener's own looping sound (the view entity's s.sound), heard
at full volume; an empty path silences it.

## Feedback.update_flights

Missiles' flight sounds (S_AddLoopSounds over entities with a sound),
each following its missile until it is gone.

## Feedback.play_cd_track

CDAudio_Play(track, looping): Quake and Quake II music came off the
CD. A music/trackNN file stands in for it when the game has one; without
it the level is silent, as without a disc. Track 0 stops the music.

A generated track is WAV data under the name the game looks
for first (games/procgen/bake.jac): its header says so.

## Feedback.start_music

S_StartBackgroundTrack (the `music` command with `once`).

## Feedback.cinematic_samples

S_RawSamples for a cinematic frame's sound.

## Feedback.end_cinematic

Silence a cinematic's sound (SCR_StopCinematic).

## Feedback.update_streams

Keep the streamed channels fed: S_UpdateBackgroundTrack reads on
while menus are up, and cinematic samples go out as they arrive.

snd_dma.c: the music's level settles at two thirds of s_musicvolume.

The CD plays at full volume beside the effects' default level.

## Feedback.close

Quake's library is the catalog's own.
