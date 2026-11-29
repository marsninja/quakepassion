# music

Music made by code: a small sequencer playing synthesized instruments,
with a style for each game. Quake's tracks are dark ambient industrial
(drones, metal struck far off, slow swells, sparse heavy beats); Quake
II's are industrial metal (power chords on a plucked string pushed into
distortion, a driving kit); Quake III's are electronic (pads, arpeggios and
a steady beat).

A track is seeded by its name: its key, its scale, its tempo, its chords
and every part follow from that seed, so a track sounds the same each time.
A track is made to loop: it is a whole number of bars, its last bar leads
back into its first, and its tail is faded into its head.

## SCALES

The notes of a scale above its root, in semitones.

## Mix

A mono buffer that notes are added into.

## Mix.add_wrapped

Add a wave wrapping round the end (so a note held over the loop's end
sounds again at its start).

## pluck

A plucked string (Karplus-Strong): a burst of noise passed round a delay
the length of one period, softened each time round.

## reverb

A room for a mix: four combs and an all-pass, as Schroeder's reverb.

## Score

What a track plays from: its seed, key, scale, tempo and chords.

## Score.note

The note `degree` steps up the scale from the chord's root, in
`octave`.

## score_for

Four chords, as degrees of the scale, round which the track turns.

## dark_ambient

Quake: drones under the chords, metal struck far off, swells, and a slow
heavy beat that comes and goes.

The ground: a sub drone on the chord's root, and a roar of noise
tuned by a resonant filter to it (Quake's tracks are mostly low
rumble, little of them a clear note).

Things happening in the dark, two or three a second: metal
scraped, struck far off, a breath of air, a creak.

## industrial_metal

Quake II: palm-muted power chords on a distorted plucked string, a bass
under them and a driving kit.

A wall under the riff: the chord held on a distorted saw, so the
mix never drops out between the chugs (the game's own keep a
steady roar).

## electronic

Quake III: pads holding the chords, an arpeggio running over them, a
bass line and a four-to-the-floor beat.

A noisy sixteenth: a shaker of filtered noise.

## make_track

A track called `name` for `game`, about `seconds` long (a whole number of
bars), looping.
