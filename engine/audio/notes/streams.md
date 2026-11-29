# streams

Sound the engine decodes and feeds itself, sample block by sample block.

RawStream is the raw sample channel (snd_dma.c S_RawSamples): a cinematic
hands it each frame's samples as the frame is read, and Quake III's
background music streams into one (S_StartBackgroundTrack and
S_UpdateBackgroundTrack: an intro track, then a loop track played again and
again). The samples reach the device through a raylib audio stream, filled a
whole sub-buffer at a time.

## RawStream

S_RawSamples' channel. Samples wait in `queue` until raylib has a
processed sub-buffer to fill; a change of rate, width or channel count
starts a new device stream, as the original resamples every format into
one buffer.

## RawStream.samples

Queue sample frames in the file's own layout: 8-bit unsigned or
16-bit signed little-endian, mono or interleaved stereo.

50 ms sub-buffers: short enough to follow a cinematic's frames.

## RawStream.queued_frames

Sample frames waiting for the device.

## RawStream.pump

Hand the device every whole sub-buffer it has room for; `drain` also
sends a final partial one (raylib pads it with silence). The device
stream opens on the first samples of each format.

## RawStream.clear

Silence the channel and forget what was queued.

## music_path

A music name as S_StartBackgroundTrack opens it: the default .wav
extension, and either slash (the file system treats them alike).

## LevelMusic

A level's music: Quake III's streamed intro and loop tracks, or the CD
track Quake and Quake II play looping.

## level_music

Quake III CG_StartMusic: worldspawn's `music` holds the intro track and an
optional loop track (COM_Parse's two tokens). Quake and Quake II take the
CD track from worldspawn's `sounds` (svc_cdtrack, CS_CDTRACK).

## cd_track_names

The files that stand in for a CD track: music/trackNN, as the re-released
games ship their soundtracks.

## BackgroundTrack

Quake III's streamed music (s_backgroundFile): the track being read, how
far, and the track to go on with once it ends (s_backgroundLoop, empty to
stop).

## BackgroundTrack.start

S_StartBackgroundTrack: open `intro`, keeping `loop` (the intro
itself when empty) to follow it; `once` clears the loop as S_Music_f
does for a single track. What the channel already holds plays out, as
the original keeps s_rawend.

## BackgroundTrack.stop

S_StopBackgroundTrack.

## BackgroundTrack.update

S_UpdateBackgroundTrack: keep about `ahead` seconds of the track
queued in `channel`, going on to the loop track at the end.
