# cinematic

Films and end pictures on the screen (Quake II client/cl_cin.c, Quake III
code/client/cl_cin.c).

One player runs every film. The decoder (engine/formats/film.jac `Film`)
supplies the pictures and sound and the rules its client ran it by:

- A Quake II .cin runs at 14 frames a second on the real clock. Like
  SCR_RunCinematic, each step reads at most one frame ahead: the frame just
  read waits as `pending` (its sound already queued, S_RawSamples) while the
  one before it is shown, so the picture trails the sound by a frame, and a
  slow step stretches the film rather than dropping frames. A key finishes
  it after its first second.
- A Quake III RoQ runs at 30. CIN_RunCinematic reads pictures until as many
  are decoded as the clock asks for and shows the newest, so a slow step is
  caught up at once. Any key press finishes it; one played with CIN_hold
  (end.RoQ) keeps its last picture up until then.

Menus pause a film. A .pcx picture (SCR_PlayCinematic's static image) stays
until a key is pressed. Pictures are stretched over the whole window
(DrawStretchRaw).

## HELD_FILMS

CL_PlayCinematic_f: these two are played with CIN_hold.

## open_film

The decoder for a film file, chosen by its extension: Quake II's .cin
or Quake III's .RoQ.

A generated film (games/procgen/film.jac) is its recipe, under the
film's own name.

## CinematicPlayer.pic

The picture on screen (cin.pic, cin.buf), the one read ahead of it
(cin.pic_pending) and the palette in force (cl.cinematicpalette;
empty when the pictures are RGBA).

## CinematicPlayer.frame

Pictures read so far (cl.cinematicframe, numQuads), -1 for a still.

## CinematicPlayer.elapsed

Real seconds since the film began (cls.realtime - cl.cinematictime).

## CinematicPlayer.idle

FMV_IDLE: a held film has run out and waits on its last picture.

## CinematicPlayer.armed

Keys already held when the picture came up must be let go first.

## CinematicPlayer.play

SCR_PlayCinematic and CL_PlayCinematic_f for a film: open its decoder
and show the first picture at once.

CL_PlayCinematic_f waits for the first picture, which
CIN_RunCinematic decodes once the clock asks for one.

## CinematicPlayer.show

SCR_PlayCinematic for a .pcx: a still picture with its palette.

cl.cinematictime = 1: a key may leave it at once.

## CinematicPlayer.read

SCR_ReadNextFrame and RoQInterrupt: decode a picture and queue its
sound.

## CinematicPlayer.advance

SCR_RunCinematic and CIN_RunCinematic: advance by `dt` real seconds.
True once the film has run out (SCR_FinishCinematic's moment, FMV_EOF).

The clock is held where the frames read so far put it.

A dropped frame: the film slows rather than skipping.

## CinematicPlayer.wants_skip

Whether a key ends what is showing. Quake II's cl_input.c CL_SendCmd:
any held key or button (BUTTON_ANY) finishes a film after its first
second, and a still picture at once. Quake III's CL_KeyEvent: any key
press. A key still held from before the picture came up counts once it
has been let go, so walking or firing into an exit does not skip the
film.

## CinematicPlayer.escape_skips

Whether Escape ends the film as any other key does (Quake III), where
Quake II's opens the menu over it.

## CinematicPlayer.draw

SCR_DrawCinematic: the current picture stretched over the window.

## CinematicPlayer.upload

Stills and RoQ pictures arrive as RGBA; .cin frames are palette
indices.

Linear filtering, as the GL renderer stretches cinematics.

## CinematicPlayer.stop

SCR_StopCinematic: drop the film and its queued sound.
